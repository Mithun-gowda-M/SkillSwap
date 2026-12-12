import SwiftUI

struct SwapsView: View {
    @Environment(SkillSwapStore.self) private var store
    @State private var selectedSegment: SwapFilter = .active

    enum SwapFilter: String, CaseIterable, Identifiable {
        case active = "Active"
        case requests = "Requests"
        case completed = "Completed"

        var id: String { rawValue }
    }

    private var filteredSwaps: [SkillSwapSession] {
        switch selectedSegment {
        case .active:
            return store.swaps.filter { $0.status == .active }
        case .requests:
            return store.swaps.filter { $0.status == .pendingIncoming || $0.status == .pendingOutgoing }
        case .completed:
            return store.swaps.filter { $0.status == .completed }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Swap Status", selection: $selectedSegment) {
                    ForEach(SwapFilter.allCases) { segment in
                        Text(label(for: segment)).tag(segment)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                ScrollView {
                    LazyVStack(spacing: 12) {
                        if filteredSwaps.isEmpty {
                            EmptyStateCard(
                                symbolName: emptyIcon,
                                title: emptyTitle,
                                message: emptyMessage
                            )
                            .padding(.top, 20)
                        } else {
                            ForEach(filteredSwaps) { swap in
                                if swap.status == .active || swap.status == .completed {
                                    NavigationLink(value: swap) {
                                        SwapSessionCard(swap: swap)
                                    }
                                    .buttonStyle(.plain)
                                } else {
                                    SwapRequestCard(swap: swap)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("My Swaps")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    CreditPillButton(credits: store.swapCredits)
                }
            }
            .navigationDestination(for: SkillSwapSession.self) { swap in
                SwapWorkspaceView(swapId: swap.id)
            }
        }
    }

    private func label(for segment: SwapFilter) -> String {
        switch segment {
        case .active:
            let count = store.swaps.filter { $0.status == .active }.count
            return count > 0 ? "Active (\(count))" : "Active"
        case .requests:
            let count = store.swaps.filter { $0.status == .pendingIncoming || $0.status == .pendingOutgoing }.count
            return count > 0 ? "Requests (\(count))" : "Requests"
        case .completed:
            return "Completed"
        }
    }

    private var emptyIcon: String {
        switch selectedSegment {
        case .active: return "arrow.triangle.2.circlepath"
        case .requests: return "tray"
        case .completed: return "checkmark.seal"
        }
    }

    private var emptyTitle: String {
        switch selectedSegment {
        case .active: return "No Active Swaps"
        case .requests: return "No Pending Requests"
        case .completed: return "No Completed Swaps Yet"
        }
    }

    private var emptyMessage: String {
        switch selectedSegment {
        case .active: return "Accept an incoming request or propose a swap in Discover."
        case .requests: return "Propose a skill exchange with a student in Discover."
        case .completed: return "Complete an active session to earn Swap Credits and endorsements."
        }
    }
}

private struct SwapSessionCard: View {
    let swap: SkillSwapSession

    private var completedCount: Int {
        swap.milestones.filter(\.isDone).count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                AvatarCircle(initials: swap.peerInitials, color: swap.peerAvatarColor, size: 46)
                VStack(alignment: .leading, spacing: 3) {
                    Text(swap.peerName)
                        .font(.headline)
                    Text("\(swap.scheduledSlot) • \(swap.format.rawValue)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }

            HStack(spacing: 8) {
                SkillPill(
                    title: "Learn: \(swap.skillToLearn)",
                    symbolName: "arrow.down.circle.fill",
                    color: swap.skillToLearnCategory.accentColor
                )
                if let teach = swap.skillToTeach {
                    SkillPill(
                        title: "Teach: \(teach)",
                        symbolName: "arrow.up.circle.fill",
                        color: .indigo
                    )
                } else {
                    SkillPill(
                        title: "1 Credit",
                        symbolName: "sparkles",
                        color: .orange
                    )
                }
            }

            if swap.status == .active && !swap.milestones.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ProgressView(value: Double(completedCount), total: Double(swap.milestones.count))
                        .tint(.indigo)
                    Text("\(completedCount) of \(swap.milestones.count) session milestones complete")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            if swap.status == .completed, let endorsement = swap.endorsementLeft {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                    Text("\"\(endorsement)\"")
                        .font(.caption)
                        .italic()
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct SwapRequestCard: View {
    @Environment(SkillSwapStore.self) private var store
    let swap: SkillSwapSession

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                AvatarCircle(initials: swap.peerInitials, color: swap.peerAvatarColor, size: 46)
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(swap.peerName)
                            .font(.headline)
                        Spacer()
                        Text(swap.status == .pendingIncoming ? "Incoming" : "Sent")
                            .font(.caption2.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                (swap.status == .pendingIncoming ? Color.indigo : Color.orange).opacity(0.14),
                                in: Capsule()
                            )
                            .foregroundStyle(swap.status == .pendingIncoming ? .indigo : .orange)
                    }
                    Text("\(swap.scheduledSlot) • \(swap.format.rawValue)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 8) {
                SkillPill(
                    title: "Learn: \(swap.skillToLearn)",
                    symbolName: "arrow.down.circle.fill",
                    color: swap.skillToLearnCategory.accentColor
                )
                if let teach = swap.skillToTeach {
                    SkillPill(
                        title: "Teach: \(teach)",
                        symbolName: "arrow.up.circle.fill",
                        color: .indigo
                    )
                }
            }

            Text(swap.introNote)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                if swap.status == .pendingIncoming {
                    Button {
                        withAnimation(.spring) {
                            store.acceptSwap(swap)
                        }
                    } label: {
                        Label("Accept Swap", systemImage: "checkmark")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Button(role: .destructive) {
                        withAnimation {
                            store.declineSwap(swap)
                        }
                    } label: {
                        Text("Decline")
                    }
                    .buttonStyle(.bordered)
                } else {
                    Button {
                        withAnimation(.spring) {
                            store.simulatePeerAccept(swap)
                        }
                    } label: {
                        Label("Simulate Peer Accept", systemImage: "sparkles")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.indigo)

                    Button(role: .destructive) {
                        withAnimation {
                            store.declineSwap(swap)
                        }
                    } label: {
                        Text("Cancel")
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
