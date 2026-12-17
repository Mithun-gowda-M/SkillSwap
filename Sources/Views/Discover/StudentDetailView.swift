import SwiftUI

struct StudentDetailView: View {
    @Environment(SkillSwapStore.self) private var store
    let peer: StudentProfile

    @State private var showingProposeSheet = false
    @State private var preselectedSkill: SkillOffering? = nil

    private var match: SwapMatch {
        SkillMatchEngine.match(myProfile: store.myProfile, peer: peer)
    }

    private var existingSwap: SkillSwapSession? {
        store.activeOrPendingSwap(with: peer.id)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerCard

                if let existingSwap {
                    existingSwapBanner(existingSwap)
                }

                matchExplanationBanner

                teachingSection

                learningSection

                logisticsSection

                if !peer.endorsements.isEmpty {
                    endorsementsSection
                }
            }
            .padding()
            .padding(.bottom, 80)
        }
        .background(AppSurface.groupedBackground)
        .navigationTitle(peer.name)
        .inlineNavigationTitle()
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                Divider()
                Button {
                    preselectedSkill = match.theyTeachYouWant.first ?? peer.teachingSkills.first
                    showingProposeSheet = true
                } label: {
                    HStack {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("Propose Skill Swap")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial)
            }
        }
        .sheet(isPresented: $showingProposeSheet) {
            ProposeSwapSheet(peer: peer, initialSkillToLearn: preselectedSkill ?? peer.teachingSkills[0])
        }
    }

    private func existingSwapBanner(_ swap: SkillSwapSession) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(
                    swap.status == .active ? "Active Swap Scheduled" : "Swap Request Pending",
                    systemImage: "arrow.triangle.2.circlepath.circle.fill"
                )
                .font(.subheadline.bold())
                .foregroundStyle(.indigo)
                Spacer()
                Text(swap.scheduledSlot)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Text("Learning \(swap.skillToLearn) • \(swap.format.rawValue)")
                .font(.caption)
                .foregroundStyle(.secondary)

            if swap.status == .active {
                NavigationLink(destination: SwapWorkspaceView(swapId: swap.id)) {
                    Label("Open Swap Workspace & Studio", systemImage: "wand.and.stars")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
        }
        .padding(14)
        .background(Color.indigo.opacity(0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                AvatarCircle(initials: peer.initials, color: peer.avatarColor, size: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text(peer.name)
                        .font(.title2.bold())
                    Text("\(peer.major) • \(peer.year)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 10) {
                        Label(String(format: "%.1f", peer.rating), systemImage: "star.fill")
                            .font(.caption.bold())
                            .foregroundStyle(.orange)
                        Label("\(peer.completedSwapsCount) swaps", systemImage: "checkmark.seal.fill")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.indigo)
                    }
                    Label(peer.verificationTier.rawValue, systemImage: peer.verificationTier.symbolName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(peer.verificationTier.badgeColor)
                }
                Spacer()
                MatchRingBadge(score: match.matchScore, isMutual: match.isMutualSwap)
            }

            Text(peer.bio)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var matchExplanationBanner: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: match.isMutualSwap ? "arrow.triangle.swap" : "sparkles")
                .font(.title3)
                .foregroundStyle(match.isMutualSwap ? .green : .orange)
            VStack(alignment: .leading, spacing: 3) {
                Text(match.isMutualSwap ? "Mutual 1-for-1 Swap Available" : "Credit Swap Available")
                    .font(.subheadline.bold())
                Text(
                    match.isMutualSwap
                    ? "You both want what the other teaches! Swap directly with 0 credits spent."
                    : "Use 1 Swap Credit to book a 45-min session, even without a direct skill trade."
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            (match.isMutualSwap ? Color.green : Color.orange).opacity(0.12),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
    }

    private var teachingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Skills \(peer.name.split(separator: " ").first ?? "They") Can Teach")
                .font(.headline)

            ForEach(peer.teachingSkills) { offering in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        SkillPill(
                            title: offering.category.rawValue,
                            symbolName: offering.category.symbolName,
                            color: offering.category.accentColor
                        )
                        Spacer()
                        Text(offering.proficiency.rawValue)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    Text(offering.name)
                        .font(.title3.bold())

                    Text(offering.sessionOverview)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(offering.sampleTopics, id: \.self) { topic in
                            Label(topic, systemImage: "checkmark.circle")
                                .font(.caption)
                                .foregroundStyle(.primary)
                        }
                    }

                    Button {
                        preselectedSkill = offering
                        showingProposeSheet = true
                    } label: {
                        Text("Request \(offering.name)")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(offering.category.accentColor)
                }
                .padding(16)
                .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
    }

    private var learningSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Wants to Learn")
                .font(.headline)

            ForEach(peer.learningGoals) { goal in
                let iCanTeachIt = match.youTeachTheyWant.contains {
                    $0.category == goal.category || $0.name.localizedCaseInsensitiveContains(goal.skillName)
                }
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: iCanTeachIt ? "checkmark.circle.fill" : goal.category.symbolName)
                        .foregroundStyle(iCanTeachIt ? .green : goal.category.accentColor)
                        .frame(width: 24)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(goal.skillName)
                                .font(.subheadline.bold())
                            if iCanTeachIt {
                                Text("You teach this!")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(Color.green.opacity(0.15), in: Capsule())
                                    .foregroundStyle(.green)
                            }
                        }
                        Text(goal.whyLearning)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(14)
                .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }

    private var logisticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Availability & Meetups")
                .font(.headline)

            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    ForEach(peer.availability, id: \.self) { slot in
                        Text(slot)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(AppSurface.subtleBackground, in: Capsule())
                    }
                }

                Divider()

                HStack(spacing: 12) {
                    ForEach(peer.preferredFormats) { format in
                        Label(format.rawValue, systemImage: format.symbolName)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var endorsementsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Peer Endorsements")
                .font(.headline)

            ForEach(peer.endorsements, id: \.self) { quote in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "quote.opening")
                        .foregroundStyle(.indigo)
                    Text(quote)
                        .font(.subheadline)
                        .italic()
                    Spacer()
                }
                .padding(14)
                .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }
}
