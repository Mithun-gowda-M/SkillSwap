import Foundation
import Observation

enum SkillMatchEngine {
    static func match(myProfile: StudentProfile, peer: StudentProfile) -> SwapMatch {
        let myWantedNames = myProfile.learningGoals.map { normalizedTokens($0.skillName) }
        let myWantedCategories = Set(myProfile.learningGoals.map(\.category))

        let myTaughtNames = myProfile.teachingSkills.map { normalizedTokens($0.name) }
        let myTaughtCategories = Set(myProfile.teachingSkills.map(\.category))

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

        // Exact keyword overlap bonus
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

        // Availability overlap bonus
        let sharedSlots = Set(myProfile.availability).intersection(Set(peer.availability))
        if !sharedSlots.isEmpty { score += 3 }

        // Format overlap bonus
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

        // unused silence check for myTaughtCategories
        _ = myTaughtCategories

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

@MainActor
@Observable
final class SkillSwapStore {
    var hasCompletedOnboarding: Bool = false
    var myProfile: StudentProfile = SampleData.starterProfile
    var peers: [StudentProfile] = SampleData.peers
    var swaps: [SkillSwapSession] = SampleData.initialSwaps
    var helpBoard: [HelpRequestPost] = SampleData.initialHelpBoard
    var swapCredits: Int = 3
    var creditHistory: [CreditTransaction] = SampleData.initialTransactions

    // Computed Impact Stats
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
        // Avg private course/tutoring session ~$45 saved per peer exchange
        hoursExchanged * 45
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
            creditHistory.insert(
                CreditTransaction(
                    title: "Requested \(skillToLearn.name)",
                    subtitle: "Reserved 1 credit with \(peer.name)",
                    delta: -1,
                    dateLabel: "Today"
                ),
                at: 0
            )
        }

        let milestones: [SwapMilestone] = isMutual
            ? [
                SwapMilestone(title: "Share starter notes or files", isDone: false),
                SwapMilestone(title: "25-min learn \(skillToLearn.name)", isDone: false),
                SwapMilestone(title: "25-min teach \(skillToTeach?.name ?? "your skill")", isDone: false)
            ]
            : [
                SwapMilestone(title: "Share goals before meeting", isDone: false),
                SwapMilestone(title: "45-min \(skillToLearn.name) session", isDone: false),
                SwapMilestone(title: "Practice takeaway exercise", isDone: false)
            ]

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
            ]
        )

        swaps.insert(newSession, at: 0)
    }

    func acceptSwap(_ swap: SkillSwapSession) {
        guard let idx = swaps.firstIndex(where: { $0.id == swap.id }) else { return }
        swaps[idx].status = .active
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
                text: "Sounds great! I've confirmed our \(swaps[idx].scheduledSlot) session. Looking forward to it!",
                timestampLabel: "Just now"
            )
        )
    }

    func declineSwap(_ swap: SkillSwapSession) {
        guard let idx = swaps.firstIndex(where: { $0.id == swap.id }) else { return }
        if swaps[idx].status == .pendingOutgoing && swaps[idx].swapType == .creditBased {
            swapCredits += 1
            creditHistory.insert(
                CreditTransaction(
                    title: "Cancelled \(swaps[idx].skillToLearn)",
                    subtitle: "Refunded 1 Swap Credit",
                    delta: 1,
                    dateLabel: "Today"
                ),
                at: 0
            )
        }
        swaps[idx].status = .declined
    }

    func toggleMilestone(swapId: UUID, milestoneId: UUID) {
        guard let sIdx = swaps.firstIndex(where: { $0.id == swapId }),
              let mIdx = swaps[sIdx].milestones.firstIndex(where: { $0.id == milestoneId }) else { return }
        swaps[sIdx].milestones[mIdx].isDone.toggle()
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

    func completeSwap(_ swap: SkillSwapSession, endorsement: String) {
        guard let idx = swaps.firstIndex(where: { $0.id == swap.id }) else { return }
        swaps[idx].status = .completed
        let trimmed = endorsement.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            swaps[idx].endorsementLeft = trimmed
        }

        for mIdx in swaps[idx].milestones.indices {
            swaps[idx].milestones[mIdx].isDone = true
        }

        myProfile.completedSwapsCount += 1

        // Teaching in a mutual swap earns +1 Swap Credit so students can learn even more skills!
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
        }
    }

    func addTeachingSkill(name: String, category: SkillCategory, proficiency: SkillProficiency, overview: String) {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return }
        let offering = SkillOffering(
            name: cleanName,
            category: category,
            proficiency: proficiency,
            sessionOverview: overview.isEmpty ? "Peer-led 45-minute practical walkthrough." : overview,
            sampleTopics: ["Core Foundations", "Hands-On Practice", "Q&A"]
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

    func resetDemoData() {
        myProfile = SampleData.starterProfile
        peers = SampleData.peers
        swaps = SampleData.initialSwaps
        helpBoard = SampleData.initialHelpBoard
        swapCredits = 3
        creditHistory = SampleData.initialTransactions
        hasCompletedOnboarding = false
    }
}
