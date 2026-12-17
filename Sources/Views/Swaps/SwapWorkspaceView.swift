import SwiftUI
import TipKit

struct SwapWorkspaceView: View {
    @Environment(SkillSwapStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let swapId: UUID

    @State private var draftMessage = ""
    @State private var showingCompleteSheet = false
    @State private var showingStudio = false
    @State private var showingSkillProof = false
    @State private var endorsementText = ""
    @State private var selectedTags: Set<String> = ["Patient Mentor"]

    private let studioTip = SwapStudioTip()

    private var swap: SkillSwapSession? {
        store.swaps.first { $0.id == swapId }
    }

    var body: some View {
        Group {
            if let swap {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        sessionHeader(swap)
                        milestonesCard(swap)
                        chatCard(swap)
                    }
                    .padding()
                    .padding(.bottom, 80)
                }
                .background(AppSurface.groupedBackground)
                .navigationTitle("Swap Workspace")
                .inlineNavigationTitle()
                .toolbar {
                    if swap.status == .active {
                        ToolbarItem(placement: .adaptiveTrailing) {
                            Menu {
                                Button(role: .destructive) {
                                    store.declineSwap(swap)
                                    dismiss()
                                } label: {
                                    Label(
                                        swap.isEscrowLocked ? "Cancel Swap & Refund Escrow" : "Cancel Active Swap",
                                        systemImage: "xmark.circle"
                                    )
                                }
                            } label: {
                                Image(systemName: "ellipsis.circle")
                            }
                            .accessibilityLabel("Swap options")
                        }
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    if swap.status == .active {
                        VStack(spacing: 0) {
                            Divider()
                            Button {
                                showingCompleteSheet = true
                            } label: {
                                Label("Mark Session Complete", systemImage: "checkmark.seal.fill")
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)
                            .controlSize(.large)
                            .padding(.horizontal)
                            .padding(.vertical, 12)
                            .background(.ultraThinMaterial)
                        }
                    }
                }
                .sheet(isPresented: $showingCompleteSheet) {
                    completeSessionSheet(swap)
                }
                .adaptiveFullScreenCover(isPresented: $showingStudio) {
                    SwapStudioView(swapId: swap.id)
                }
                .sheet(isPresented: $showingSkillProof) {
                    SkillProofView(learnerName: store.myProfile.name, swap: swap)
                }
            } else {
                ContentUnavailableView("Swap Not Found", systemImage: "questionmark.circle")
            }
        }
    }

    @ViewBuilder
    private func sessionHeader(_ swap: SkillSwapSession) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                AvatarCircle(initials: swap.peerInitials, color: swap.peerAvatarColor, size: 52)
                VStack(alignment: .leading, spacing: 3) {
                    Text(swap.peerName)
                        .font(.title3.bold())
                    Text("\(swap.peerMajor) • \(swap.scheduledSlot)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Label(swap.format.rawValue, systemImage: swap.format.symbolName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.indigo)
                }
                Spacer()
                Text(swap.status == .completed ? "Completed" : "Active")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background((swap.status == .completed ? Color.green : Color.indigo).opacity(0.14), in: Capsule())
                    .foregroundStyle(swap.status == .completed ? .green : .indigo)
            }

            Divider()

            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("YOU LEARN")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                    Text(swap.skillToLearn)
                        .font(.subheadline.bold())
                        .foregroundStyle(swap.skillToLearnCategory.accentColor)
                }
                Spacer()
                Image(systemName: "arrow.left.arrow.right")
                    .foregroundStyle(.secondary)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("YOU GIVE")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                    Text(swap.skillToTeach ?? "1 Swap Credit")
                        .font(.subheadline.bold())
                        .foregroundStyle(swap.skillToTeach != nil ? .indigo : .orange)
                }
            }
        }
        .padding(16)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

        if swap.status == .active {
            if swap.isEscrowLocked {
                HStack(spacing: 10) {
                    Image(systemName: "lock.shield.fill")
                        .foregroundStyle(.orange)
                    Text("1 Swap Credit is safely held in Escrow until you both finish.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(12)
                .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }

            HStack(spacing: 12) {
                Image(systemName: swap.isCampusCheckedIn ? "checkmark.shield.fill" : "shield.lefthalf.filled")
                    .font(.title3)
                    .foregroundStyle(swap.isCampusCheckedIn ? .green : .blue)
                VStack(alignment: .leading, spacing: 2) {
                    Text(swap.isCampusCheckedIn ? "Safety Check-In Active" : "Campus Meetup Safety")
                        .font(.subheadline.bold())
                    Text("Zone: \(swap.format.rawValue) • Public peer meetup")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(swap.isCampusCheckedIn ? "Checked In" : "Check In") {
                    withAnimation(.spring) {
                        store.toggleCampusCheckIn(swapId: swap.id)
                    }
                }
                .buttonStyle(.bordered)
                .tint(swap.isCampusCheckedIn ? .green : .blue)
            }
            .padding(14)
            .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            Button {
                showingStudio = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "wand.and.stars")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(.white.opacity(0.2), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Launch Live Swap Studio")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("Split Timer • Sketch Canvas • Voice Flashcards")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.88))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(14)
                .background(
                    LinearGradient(
                        colors: [.indigo, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
            }
            .buttonStyle(.plain)
            .popoverTip(studioTip)
        } else if swap.status == .completed {
            Button {
                showingSkillProof = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("View Verified Skill Proof")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text("Open & share your peer micro-credential")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.88))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(14)
                .background(
                    LinearGradient(
                        colors: [.teal, .indigo],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func milestonesCard(_ swap: SkillSwapSession) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Session Milestones")
                .font(.headline)

            ForEach(swap.milestones) { milestone in
                Button {
                    if swap.status == .active {
                        withAnimation(.snappy) {
                            store.toggleMilestone(swapId: swap.id, milestoneId: milestone.id)
                        }
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: milestone.isDone ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundStyle(milestone.isDone ? .green : .secondary)
                        Text(milestone.title)
                            .font(.subheadline)
                            .strikethrough(milestone.isDone)
                            .foregroundStyle(milestone.isDone ? .secondary : .primary)
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func chatCard(_ swap: SkillSwapSession) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Session Notes & Chat")
                .font(.headline)

            VStack(spacing: 10) {
                ForEach(swap.messages) { message in
                    HStack {
                        if message.senderIsMe { Spacer(minLength: 40) }
                        VStack(alignment: message.senderIsMe ? .trailing : .leading, spacing: 3) {
                            Text(message.text)
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    message.senderIsMe ? Color.indigo : AppSurface.subtleBackground,
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                )
                                .foregroundStyle(message.senderIsMe ? .white : .primary)
                            Text(message.timestampLabel)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        if !message.senderIsMe { Spacer(minLength: 40) }
                    }
                }
            }

            if swap.status == .active {
                HStack(spacing: 8) {
                    TextField("Message \(swap.peerName)...", text: $draftMessage)
                        .textFieldStyle(.roundedBorder)

                    Button {
                        store.sendMessage(swapId: swap.id, text: draftMessage)
                        draftMessage = ""
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                    }
                    .disabled(draftMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func completeSessionSheet(_ swap: SkillSwapSession) -> some View {
        NavigationStack {
            VStack(spacing: 18) {
                Image(systemName: "sparkles")
                    .font(.system(size: 52))
                    .foregroundStyle(.orange)
                    .padding(.top, 16)

                Text("Wrap Up Your Swap")
                    .font(.title2.bold())

                Text(
                    swap.swapType == .mutual
                    ? "Completing this mutual swap earns you +1 Swap Credit for teaching \(swap.skillToTeach ?? "your skill")!"
                    : "Mark your \(swap.skillToLearn) session complete and leave a kind peer note."
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

                TextField("Leave a quick endorsement for \(swap.peerName)...", text: $endorsementText, axis: .vertical)
                    .lineLimit(2...4)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Highlight Peer Strengths")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 135), spacing: 8)], spacing: 8) {
                        ForEach(BehaviorTagPresets.all, id: \.self) { tag in
                            let isSelected = selectedTags.contains(tag)
                            Button {
                                if isSelected {
                                    selectedTags.remove(tag)
                                } else {
                                    selectedTags.insert(tag)
                                }
                            } label: {
                                Text(tag)
                                    .font(.caption.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(
                                        isSelected ? Color.indigo : AppSurface.subtleBackground,
                                        in: Capsule()
                                    )
                                    .foregroundStyle(isSelected ? .white : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal)

                Spacer()

                Button {
                    let fallback = "Great session learning \(swap.skillToLearn)!"
                    store.completeSwap(
                        swap,
                        endorsement: endorsementText.isEmpty ? fallback : endorsementText,
                        behavioralTags: Array(selectedTags).sorted()
                    )
                    showingCompleteSheet = false
                    dismiss()
                } label: {
                    Text("Complete & Earn Credit")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .controlSize(.large)
                .padding()
            }
            .navigationTitle("Complete Swap")
            .inlineNavigationTitle()
            .macSheetFrame()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") { showingCompleteSheet = false }
                }
            }
        }
        .presentationDetents([.large])
    }
}
