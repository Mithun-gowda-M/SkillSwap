import SwiftUI

struct HomeView: View {
    @Environment(SkillSwapStore.self) private var store
    @State private var showingTeachSheet = false

    private var firstName: String {
        store.myProfile.name.split(separator: " ").first.map(String.init) ?? "Student"
    }

    private var nextActiveSwap: SkillSwapSession? {
        store.activeSwaps.first
    }

    private var topMutualMatch: SwapMatch? {
        store.rankedMatches(mutualOnly: true).first
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    greetingBanner

                    actionGrid

                    if let active = nextActiveSwap {
                        nextSessionCard(active)
                    }

                    if let match = topMutualMatch {
                        quickMatchHighlight(match)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    CreditPillButton(credits: store.swapCredits)
                }
            }
            .sheet(isPresented: $showingTeachSheet) {
                AddTeachingSkillSheet()
            }
        }
    }

    private var greetingBanner: some View {
        HStack(spacing: 14) {
            AvatarCircle(
                initials: store.myProfile.initials,
                color: store.myProfile.avatarColor,
                size: 52
            )
            VStack(alignment: .leading, spacing: 3) {
                Text("Hi, \(firstName)!")
                    .font(.title3.bold())
                Text("Saved ~$\(store.estimatedMoneySaved) in courses • \(store.hoursExchanged)h exchanged")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if store.escrowedCredits > 0 {
                    Text("\(store.escrowedCredits) credit protected in Escrow")
                        .font(.caption2.bold())
                        .foregroundStyle(.orange)
                }
            }
            Spacer()
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [.indigo.opacity(0.14), .teal.opacity(0.10)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    private var actionGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick Actions")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                homeTile(
                    title: "Learn",
                    subtitle: "Find a Skill",
                    symbol: "book.fill",
                    color: .teal
                ) {
                    store.discoverDefaultToGraph = false
                    store.selectedTab = .discover
                }

                homeTile(
                    title: "Teach",
                    subtitle: "Add Skill (+NLP)",
                    symbol: "graduationcap.fill",
                    color: .indigo
                ) {
                    showingTeachSheet = true
                }

                homeTile(
                    title: "Swap",
                    subtitle: "Skill Graph",
                    symbol: "arrow.left.arrow.right",
                    color: .green
                ) {
                    store.discoverDefaultToGraph = true
                    store.selectedTab = .discover
                }

                homeTile(
                    title: "Session",
                    subtitle: "\(store.activeSwaps.count) Active • Studio",
                    symbol: "calendar.badge.clock",
                    color: .orange
                ) {
                    store.selectedTab = .swaps
                }
            }
        }
    }

    private func homeTile(
        title: String,
        subtitle: String,
        symbol: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(color.gradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func nextSessionCard(_ swap: SkillSwapSession) -> some View {
        NavigationLink(destination: SwapWorkspaceView(swapId: swap.id)) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("Next Active Session", systemImage: "wand.and.stars")
                        .font(.caption.bold())
                        .foregroundStyle(.indigo)
                    Spacer()
                    Text(swap.scheduledSlot)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    AvatarCircle(initials: swap.peerInitials, color: swap.peerAvatarColor, size: 42)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(swap.peerName) • \(swap.format.rawValue)")
                            .font(.subheadline.bold())
                            .foregroundStyle(.primary)
                        Text("Learn \(swap.skillToLearn) ↔ Give \(swap.skillToTeach ?? "1 Credit")")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func quickMatchHighlight(_ match: SwapMatch) -> some View {
        NavigationLink(destination: StudentDetailView(peer: match.student)) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("Top Mutual Match", systemImage: "sparkles")
                        .font(.caption.bold())
                        .foregroundStyle(.green)
                    Spacer()
                    Text("\(match.matchScore)% Match")
                        .font(.caption.bold())
                        .foregroundStyle(.green)
                }
                HStack(spacing: 12) {
                    AvatarCircle(initials: match.student.initials, color: match.student.avatarColor, size: 42)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(match.student.name)
                            .font(.subheadline.bold())
                            .foregroundStyle(.primary)
                        Text(match.matchHeadline)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.green.opacity(0.35), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
