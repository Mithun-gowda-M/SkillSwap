import SwiftUI

struct SkillProofView: View {
    @Environment(\.dismiss) private var dismiss
    let learnerName: String
    let swap: SkillSwapSession

    private var shareSummary: String {
        """
        SkillSwap Verified Peer Micro-Credential
        Learner: \(learnerName)
        Skill Practiced: \(swap.skillToLearn)
        Peer Mentor: \(swap.peerName) (\(swap.peerMajor))
        Format: \(swap.format.rawValue) • \(swap.scheduledSlot)
        Milestones Completed: \(swap.milestones.filter(\.isDone).count)/\(swap.milestones.count)
        Endorsement Tags: \(swap.behavioralTags.isEmpty ? "Peer Verified" : swap.behavioralTags.joined(separator: ", "))
        """
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    credentialCard

                    ShareLink(item: shareSummary) {
                        Label("Share Verified Skill Proof", systemImage: "square.and.arrow.up")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding()
            }
            .background(AppSurface.groupedBackground)
            .navigationTitle("Skill Proof")
            .inlineNavigationTitle()
            .macSheetFrame()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var credentialCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("SKILLSWAP VERIFIED")
                            .font(.caption.bold())
                            .foregroundStyle(.white.opacity(0.9))
                        Text("Peer Micro-Credential")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.75))
                    }
                }
                Spacer()
                Text(swap.swapType.rawValue)
                    .font(.caption2.bold())
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(.white.opacity(0.2), in: Capsule())
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(swap.skillToLearn)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Awarded to \(learnerName)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))
            }

            Divider()
                .overlay(.white.opacity(0.25))

            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("PEER MENTOR")
                        .font(.caption2.bold())
                        .foregroundStyle(.white.opacity(0.7))
                    Text(swap.peerName)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text("SESSION METRICS")
                        .font(.caption2.bold())
                        .foregroundStyle(.white.opacity(0.7))
                    Text("\(swap.milestones.filter(\.isDone).count) Milestones • \(swap.flashcards.filter(\.isMastered).count) Cards")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                }
            }

            if !swap.behavioralTags.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("PEER FEEDBACK TAGS")
                        .font(.caption2.bold())
                        .foregroundStyle(.white.opacity(0.7))
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(swap.behavioralTags, id: \.self) { tag in
                                Text(tag)
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(.white.opacity(0.22), in: Capsule())
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                }
            }

            if let note = swap.endorsementLeft {
                Text("\"\(note)\"")
                    .font(.caption)
                    .italic()
                    .foregroundStyle(.white.opacity(0.9))
            }

            HStack {
                Text("ID: \(swap.id.uuidString.prefix(8))")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text("\(swap.format.rawValue) • \(swap.scheduledSlot)")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .padding(22)
        .background(
            LinearGradient(
                colors: [swap.skillToLearnCategory.accentColor, .indigo],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .shadow(color: .indigo.opacity(0.28), radius: 14, y: 8)
    }
}
