import Foundation
import Observation
import TipKit

enum SkillMatchEngine {
    static func match(myProfile: StudentProfile, peer: StudentProfile) -> SwapMatch {
        let myWantedNames = myProfile.learningGoals.map { normalizedTokens($0.skillName) }
        let myWantedCategories = Set(myProfile.learningGoals.map(\.category))

        let myTaughtNames = myProfile.teachingSkills.map { normalizedTokens($0.name) }

        let theyTeachYouWant = peer.teachingSkills.filter { offering in
            let tokens = normalizedTokens(offering.name)
            let directOverlap = myWantedNames.contains { goalTokens in
                !tokens.isDisjoint(with: goalTokens)
            }
            return directOverlap || myWantedCategories.contains(offering.category)
        }

        let youTeachTheyWant = myProfile.teachingSkills.filter { offering in
            let tokens = normalizedTokens(offering.name)
            let peerGoals = peer.learningGoals.map { normalizedTokens($0.skillName) }
            let directOverlap = peerGoals.contains { goalTokens in
                !tokens.isDisjoint(with: goalTokens)
            }
            let peerWantedCategories = Set(peer.learningGoals.map(\.category))
            return directOverlap || peerWantedCategories.contains(offering.category)
        }

        let isMutual = !theyTeachYouWant.isEmpty && !youTeachTheyWant.isEmpty

        var score = 48
        if isMutual {
            score += 36
        } else if !theyTeachYouWant.isEmpty {
            score += 20
        } else if !youTeachTheyWant.isEmpty {
            score += 12
        }

        let exactLearnBonus = peer.teachingSkills.contains { offering in
            let tokens = normalizedTokens(offering.name)
            return myWantedNames.contains { !tokens.isDisjoint(with: $0) }
        }
        if exactLearnBonus { score += 7 }

        let exactTeachBonus = peer.learningGoals.contains { goal in
            let tokens = normalizedTokens(goal.skillName)
            return myTaughtNames.contains { !tokens.isDisjoint(with: $0) }
        }
        if exactTeachBonus { score += 5 }

        let sharedSlots = Set(myProfile.availability).intersection(Set(peer.availability))
        if !sharedSlots.isEmpty { score += 3 }

        if !Set(myProfile.preferredFormats).isDisjoint(with: Set(peer.preferredFormats)) {
            score += 1
        }

        let clampedScore = min(max(score, 40), 99)

        let headline: String
        if let learn = theyTeachYouWant.first, let teach = youTeachTheyWant.first {
            headline = "Mutual Swap: \(teach.name) ↔ \(learn.name)"
        } else if let learn = theyTeachYouWant.first {
            headline = "Learn \(learn.name) for 1 Swap Credit"
        } else if let teach = youTeachTheyWant.first {
            headline = "Needs \(teach.name) • Earn +1 Credit"
        } else {
            let fallback = peer.teachingSkills.first?.name ?? "Peer Skill"
            headline = "Explore \(fallback) (1 Credit)"
        }

        return SwapMatch(
            student: peer,
            theyTeachYouWant: theyTeachYouWant,
            youTeachTheyWant: youTeachTheyWant,
            isMutualSwap: isMutual,
            matchScore: clampedScore,
            matchHeadline: headline
        )
    }

    private static func normalizedTokens(_ text: String) -> Set<String> {
        let stopWords: Set<String> = ["and", "for", "the", "in", "with", "basics", "intro", "101", "ii"]
        let cleaned = text.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count > 1 && !stopWords.contains($0) }
        return Set(cleaned)
    }
}

enum AppTab: Int, Hashable {
    case home = 0
    case discover = 1
    case swaps = 2
    case circles = 3
    case profile = 4
}

@MainActor
@Observable
final class SkillSwapStore {
    var isAuthenticated: Bool = false
    var hasCompletedOnboarding: Bool = false
    var selectedTab: AppTab = .home
    var discoverDefaultToGraph: Bool = false
    var studentEmail: String = "alex.rivera@university.edu"
    var myProfile: StudentProfile = SampleData.starterProfile
    var peers: [StudentProfile] = SampleData.peers
    var swaps: [SkillSwapSession] = SampleData.initialSwaps
    var helpBoard: [HelpRequestPost] = SampleData.initialHelpBoard
    var skillJams: [SkillJamCircle] = SampleData.initialSkillJams
    var rippleChain: [RippleLink] = SampleData.initialRippleChain
    var swapCredits: Int = 3
    var escrowedCredits: Int = 0
    var creditHistory: [CreditTransaction] = SampleData.initialTransactions

    var completedSwaps: [SkillSwapSession] {
        swaps.filter { $0.status == .completed }
    }

    var activeSwaps: [SkillSwapSession] {
        swaps.filter { $0.status == .active }
    }

    var incomingRequestsCount: Int {
        swaps.filter { $0.status == .pendingIncoming }.count
    }

    var hoursExchanged: Int {
        completedSwaps.count + myProfile.completedSwapsCount
    }

    var estimatedMoneySaved: Int {
        hoursExchanged * 45
    }

    var categoryImpactStats: [CategoryImpactStat] {
        var counts: [SkillCategory: Int] = [
            .coding: 2,
            .design: 1,
            .career: 1,
            .media: 1
        ]
        for swap in swaps where swap.status == .completed || swap.status == .active {
            counts[swap.skillToLearnCategory, default: 0] += 1
        }
        return SkillCategory.allCases.compactMap { cat in
            let hrs = counts[cat, default: 0]
            guard hrs > 0 else { return nil }
            return CategoryImpactStat(category: cat, hours: hrs, estimatedSavings: hrs * 45)
        }
        .sorted { $0.hours > $1.hours }
    }

    var achievementBadges: [AchievementBadge] {
        let totalCompleted = completedSwaps.count + myProfile.completedSwapsCount
        let joinedJams = skillJams.filter(\.isJoined).count
        let boardHelps = helpBoard.filter(\.isRespondedByMe).count
        let masteredCards = swaps.flatMap(\.flashcards).filter(\.isMastered).count

        return [
            AchievementBadge(
                id: "first_swap",
                title: "Skill Sharer",
                subtitle: "Complete 5 peer exchanges",
                symbolName: "arrow.triangle.2.circlepath.circle.fill",
                color: .indigo,
                progress: totalCompleted,
                target: 5
            ),
            AchievementBadge(
                id: "ripple_maker",
                title: "Ripple Maker",
                subtitle: "Start a 4+ student pay-it-forward chain",
                symbolName: "waveform.path.ecg.rectangle.fill",
                color: .teal,
                progress: rippleChain.count,
                target: 4
            ),
            AchievementBadge(
                id: "jam_host",
                title: "Circle Connector",
                subtitle: "Join or host 2 Skill Jams",
                symbolName: "person.3.fill",
                color: .orange,
                progress: joinedJams,
                target: 2
            ),
            AchievementBadge(
                id: "studio_learner",
                title: "Studio Scholar",
                subtitle: "Master 3 Swap Studio flashcards",
                symbolName: "rectangle.stack.badge.checkmark",
                color: .green,
                progress: masteredCards + boardHelps,
                target: 3
            )
        ]
    }

    func rankedMatches(category: SkillCategory? = nil, searchText: String = "", mutualOnly: Bool = false) -> [SwapMatch] {
        peers
            .map { SkillMatchEngine.match(myProfile: myProfile, peer: $0) }
            .filter { match in
                if mutualOnly && !match.isMutualSwap {
                    return false
                }
                if let category {
                    let hasCategory = match.student.teachingSkills.contains { $0.category == category }
                    if !hasCategory { return false }
                }
                let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    let query = trimmed.lowercased()
                    let matchesName = match.student.name.lowercased().contains(query)
                    let matchesMajor = match.student.major.lowercased().contains(query)
                    let matchesSkill = match.student.teachingSkills.contains {
                        $0.name.lowercased().contains(query) || $0.sessionOverview.lowercased().contains(query)
                    }
                    if !matchesName && !matchesMajor && !matchesSkill {
                        return false
                    }
                }
                return true
            }
            .sorted { lhs, rhs in
                if lhs.isMutualSwap != rhs.isMutualSwap {
                    return lhs.isMutualSwap && !rhs.isMutualSwap
                }
                return lhs.matchScore > rhs.matchScore
            }
    }

    func canProposeCreditSwap() -> Bool {
        swapCredits > 0
    }

    func proposeSwap(
        to peer: StudentProfile,
        skillToLearn: SkillOffering,
        skillToTeach: SkillOffering?,
        slot: String,
        format: SessionFormat,
        note: String
    ) {
        let isMutual = skillToTeach != nil
        let swapType: SwapType = isMutual ? .mutual : .creditBased

        if !isMutual {
            guard swapCredits > 0 else { return }
            swapCredits -= 1
            escrowedCredits += 1
            creditHistory.insert(
                CreditTransaction(
                    title: "Escrow: \(skillToLearn.name)",
                    subtitle: "1 credit held safely until \(peer.name) completes",
                    delta: -1,
                    dateLabel: "Today"
                ),
                at: 0
            )
        }

        let milestones = LessonPlanner.generateMilestones(
            learnSkill: skillToLearn.name,
            teachSkill: skillToTeach?.name
        )

        let cards = skillToLearn.flashcards.isEmpty
            ? LessonPlanner.buildFlashcards(
                skillName: skillToLearn.name,
                overview: skillToLearn.sessionOverview,
                category: skillToLearn.category
            )
            : skillToLearn.flashcards

        let cleanNote = note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Hi \(peer.name)! Would love to swap skills for \(skillToLearn.name)."
            : note

        let newSession = SkillSwapSession(
            peerId: peer.id,
            peerName: peer.name,
            peerMajor: peer.major,
            peerAvatarColorName: peer.avatarColorName,
            skillToLearn: skillToLearn.name,
            skillToLearnCategory: skillToLearn.category,
            skillToTeach: skillToTeach?.name,
            swapType: swapType,
            status: .pendingOutgoing,
            scheduledSlot: slot,
            format: format,
            introNote: cleanNote,
            milestones: milestones,
            messages: [
                SwapMessage(
                    senderIsMe: true,
                    senderName: myProfile.name,
                    text: cleanNote,
                    timestampLabel: "Just now"
                )
            ],
            flashcards: cards,
            isEscrowLocked: !isMutual
        )

        swaps.insert(newSession, at: 0)
    }

    func acceptSwap(_ swap: SkillSwapSession) {
        guard let idx = swaps.firstIndex(where: { $0.id == swap.id }) else { return }
        swaps[idx].status = .active
        if swaps[idx].flashcards.isEmpty {
            swaps[idx].flashcards = LessonPlanner.buildFlashcards(
                skillName: swaps[idx].skillToLearn,
                overview: swaps[idx].introNote,
                category: swaps[idx].skillToLearnCategory
            )
        }
        swaps[idx].messages.append(
            SwapMessage(
                senderIsMe: true,
                senderName: myProfile.name,
                text: "Accepted! See you on \(swaps[idx].scheduledSlot) (\(swaps[idx].format.rawValue)).",
                timestampLabel: "Just now"
            )
        )
    }

    func simulatePeerAccept(_ swap: SkillSwapSession) {
        guard let idx = swaps.firstIndex(where: { $0.id == swap.id }) else { return }
        swaps[idx].status = .active
        swaps[idx].messages.append(
            SwapMessage(
                senderIsMe: false,
                senderName: swaps[idx].peerName,
                text: "Confirmed our \(swaps[idx].scheduledSlot) session! Ready to launch Swap Studio whenever you are.",
                timestampLabel: "Just now"
            )
        )
    }

    func declineSwap(_ swap: SkillSwapSession) {
        guard let idx = swaps.firstIndex(where: { $0.id == swap.id }) else { return }
        if swaps[idx].isEscrowLocked {
            swaps[idx].isEscrowLocked = false
            escrowedCredits = max(0, escrowedCredits - 1)
            swapCredits += 1
            creditHistory.insert(
                CreditTransaction(
                    title: "Escrow Refunded: \(swaps[idx].skillToLearn)",
                    subtitle: "Returned 1 Swap Credit automatically",
                    delta: 1,
                    dateLabel: "Today"
                ),
                at: 0
            )
        }
        swaps[idx].status = .declined
    }

    func toggleCampusCheckIn(swapId: UUID) {
        guard let idx = swaps.firstIndex(where: { $0.id == swapId }) else { return }
        swaps[idx].isCampusCheckedIn.toggle()
    }

    func toggleMilestone(swapId: UUID, milestoneId: UUID) {
        guard let sIdx = swaps.firstIndex(where: { $0.id == swapId }),
              let mIdx = swaps[sIdx].milestones.firstIndex(where: { $0.id == milestoneId }) else { return }
        swaps[sIdx].milestones[mIdx].isDone.toggle()
    }

    func toggleFlashcardMastered(swapId: UUID, cardId: UUID) {
        guard let sIdx = swaps.firstIndex(where: { $0.id == swapId }),
              let cIdx = swaps[sIdx].flashcards.firstIndex(where: { $0.id == cardId }) else { return }
        swaps[sIdx].flashcards[cIdx].isMastered.toggle()
    }

    func saveSketchSnapshot(swapId: UUID, summary: String) {
        guard let sIdx = swaps.firstIndex(where: { $0.id == swapId }) else { return }
        swaps[sIdx].sketchCount += 1
        swaps[sIdx].messages.append(
            SwapMessage(
                senderIsMe: true,
                senderName: myProfile.name,
                text: "[Whiteboard Snapshot #\(swaps[sIdx].sketchCount)] \(summary)",
                timestampLabel: "Now"
            )
        )
    }

    func sendMessage(swapId: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let idx = swaps.firstIndex(where: { $0.id == swapId }) else { return }
        swaps[idx].messages.append(
            SwapMessage(
                senderIsMe: true,
                senderName: myProfile.name,
                text: trimmed,
                timestampLabel: "Now"
            )
        )
    }

    func completeSwap(_ swap: SkillSwapSession, endorsement: String, behavioralTags: [String] = []) {
        guard let idx = swaps.firstIndex(where: { $0.id == swap.id }) else { return }
        swaps[idx].status = .completed
        let trimmed = endorsement.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            swaps[idx].endorsementLeft = trimmed
        }
        swaps[idx].behavioralTags = behavioralTags

        if swaps[idx].isEscrowLocked {
            swaps[idx].isEscrowLocked = false
            escrowedCredits = max(0, escrowedCredits - 1)
            creditHistory.insert(
                CreditTransaction(
                    title: "Escrow Released: \(swaps[idx].skillToLearn)",
                    subtitle: "Verified completion with \(swaps[idx].peerName)",
                    delta: 0,
                    dateLabel: "Today"
                ),
                at: 0
            )
        }

        for mIdx in swaps[idx].milestones.indices {
            swaps[idx].milestones[mIdx].isDone = true
        }

        myProfile.completedSwapsCount += 1

        if swaps[idx].swapType == .mutual {
            swapCredits += 1
            creditHistory.insert(
                CreditTransaction(
                    title: "Taught \(swaps[idx].skillToTeach ?? "Peer Skill")",
                    subtitle: "Completed swap with \(swaps[idx].peerName)",
                    delta: 1,
                    dateLabel: "Today"
                ),
                at: 0
            )
            rippleChain.append(
                RippleLink(
                    fromName: myProfile.name,
                    toName: swaps[idx].peerName,
                    skillName: swaps[idx].skillToTeach ?? swaps[idx].skillToLearn,
                    category: swaps[idx].skillToLearnCategory,
                    stepLabel: "Step \(rippleChain.count + 1)"
                )
            )
        }
    }

    func addTeachingSkill(name: String, category: SkillCategory, proficiency: SkillProficiency, overview: String) {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return }
        let keywords = LessonPlanner.extractFocusKeywords(from: "\(cleanName) \(overview)")
        let topics = keywords.isEmpty ? ["Core Foundations", "Hands-On Practice", "Q&A"] : Array(keywords.prefix(3))
        let offering = SkillOffering(
            name: cleanName,
            category: category,
            proficiency: proficiency,
            sessionOverview: overview.isEmpty ? "Peer-led 45-minute practical walkthrough." : overview,
            sampleTopics: topics,
            flashcards: LessonPlanner.buildFlashcards(skillName: cleanName, overview: overview, category: category)
        )
        myProfile.teachingSkills.append(offering)
    }

    func removeTeachingSkill(_ skill: SkillOffering) {
        myProfile.teachingSkills.removeAll { $0.id == skill.id }
    }

    func addLearningGoal(name: String, category: SkillCategory, reason: String) {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return }
        let goal = LearningGoal(
            skillName: cleanName,
            category: category,
            whyLearning: reason.isEmpty ? "Curious to build this skill with a peer mentor." : reason
        )
        myProfile.learningGoals.append(goal)
    }

    func removeLearningGoal(_ goal: LearningGoal) {
        myProfile.learningGoals.removeAll { $0.id == goal.id }
    }

    func respondToHelpPost(_ post: HelpRequestPost) {
        guard let idx = helpBoard.firstIndex(where: { $0.id == post.id }) else { return }
        guard !helpBoard[idx].isRespondedByMe else { return }
        helpBoard[idx].isRespondedByMe = true
        swapCredits += 1
        creditHistory.insert(
            CreditTransaction(
                title: "Offered Help: \(post.neededSkill)",
                subtitle: "Community bonus for helping \(post.authorName)",
                delta: 1,
                dateLabel: "Today"
            ),
            at: 0
        )
    }

    func createHelpPost(neededSkill: String, category: SkillCategory, offeredSkill: String, urgency: String, details: String) {
        let cleanNeeded = neededSkill.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanNeeded.isEmpty else { return }
        let post = HelpRequestPost(
            authorName: myProfile.name,
            authorMajor: myProfile.major,
            authorColorName: myProfile.avatarColorName,
            neededSkill: cleanNeeded,
            category: category,
            offeredSkill: offeredSkill.isEmpty ? "1 Swap Credit" : offeredSkill,
            urgencyLabel: urgency.isEmpty ? "Flexible" : urgency,
            details: details.isEmpty ? "Looking for a quick peer session—happy to return the favor!" : details,
            isRespondedByMe: false,
            isPostedByMe: true
        )
        helpBoard.insert(post, at: 0)
    }

    func toggleJoinJam(_ jam: SkillJamCircle) {
        guard let idx = skillJams.firstIndex(where: { $0.id == jam.id }) else { return }
        if skillJams[idx].isJoined {
            skillJams[idx].isJoined = false
            skillJams[idx].takenSeats = max(0, skillJams[idx].takenSeats - 1)
        } else {
            guard skillJams[idx].seatsRemaining > 0 else { return }
            skillJams[idx].isJoined = true
            skillJams[idx].takenSeats += 1
        }
    }

    func createSkillJam(title: String, category: SkillCategory, format: SessionFormat, timeLabel: String, summary: String) {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else { return }
        let keywords = LessonPlanner.extractFocusKeywords(from: "\(cleanTitle) \(summary)")
        let agenda = keywords.isEmpty
            ? ["10m: Intros & goals", "25m: Hands-on practice", "10m: Peer feedback"]
            : ["10m: \(keywords[0]) intro", "25m: Live group practice", "10m: Q&A & next steps"]

        let jam = SkillJamCircle(
            title: cleanTitle,
            hostName: myProfile.name,
            hostMajor: myProfile.major,
            hostColorName: myProfile.avatarColorName,
            category: category,
            format: format,
            timeLabel: timeLabel.isEmpty ? "This Weekend" : timeLabel,
            maxSeats: 6,
            takenSeats: 1,
            isJoined: true,
            summary: summary.isEmpty ? "Open peer circle—bring your curiosity!" : summary,
            agenda: agenda
        )
        skillJams.insert(jam, at: 0)
        swapCredits += 1
        creditHistory.insert(
            CreditTransaction(
                title: "Hosted Jam: \(cleanTitle)",
                subtitle: "Bonus for leading a free campus workshop",
                delta: 1,
                dateLabel: "Today"
            ),
            at: 0
        )
    }

    func login(email: String, password: String) {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedEmail.isEmpty {
            studentEmail = trimmedEmail
            let usernamePart = trimmedEmail.split(separator: "@").first.map(String.init) ?? "Student"
            if trimmedEmail.lowercased() != "alex.rivera@university.edu" && myProfile.name == SampleData.starterProfile.name {
                let cleanName = usernamePart
                    .replacingOccurrences(of: ".", with: " ")
                    .replacingOccurrences(of: "_", with: " ")
                    .capitalized
                if !cleanName.isEmpty {
                    myProfile.name = cleanName
                }
            }
        }
        isAuthenticated = true
        hasCompletedOnboarding = true
        selectedTab = .home
    }

    func signUp(name: String, email: String, major: String) {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanMajor = major.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanName.isEmpty { myProfile.name = cleanName }
        if !cleanEmail.isEmpty { studentEmail = cleanEmail }
        if !cleanMajor.isEmpty { myProfile.major = cleanMajor }
        isAuthenticated = true
        hasCompletedOnboarding = false
        selectedTab = .home
    }

    func signInAsDemoStudent() {
        studentEmail = "alex.rivera@university.edu"
        myProfile = SampleData.starterProfile
        isAuthenticated = true
        hasCompletedOnboarding = true
        selectedTab = .home
    }

    func signOut() {
        isAuthenticated = false
        selectedTab = .home
    }

    func resetDemoData() {
        myProfile = SampleData.starterProfile
        peers = SampleData.peers
        swaps = SampleData.initialSwaps
        helpBoard = SampleData.initialHelpBoard
        skillJams = SampleData.initialSkillJams
        rippleChain = SampleData.initialRippleChain
        swapCredits = 3
        escrowedCredits = 0
        creditHistory = SampleData.initialTransactions
        isAuthenticated = false
        hasCompletedOnboarding = false
        selectedTab = .home
        try? Tips.resetDatastore()
    }
}
