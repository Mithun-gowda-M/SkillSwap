import SwiftUI
import TipKit

struct ProposeSwapSheet: View {
    @Environment(SkillSwapStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let peer: StudentProfile
    let initialSkillToLearn: SkillOffering

    @State private var selectedSkillToLearn: SkillOffering
    @State private var useMutualSwap: Bool
    @State private var selectedSkillToTeachId: UUID?
    @State private var selectedSlot: String
    @State private var selectedFormat: SessionFormat
    @State private var introNote: String = ""
    @State private var didSubmit = false

    private let escrowTip = EscrowTrustTip()

    init(peer: StudentProfile, initialSkillToLearn: SkillOffering) {
        self.peer = peer
        self.initialSkillToLearn = initialSkillToLearn
        _selectedSkillToLearn = State(initialValue: initialSkillToLearn)
        _selectedSlot = State(initialValue: peer.availability.first ?? "Thu 4–5 PM")
        _selectedFormat = State(initialValue: peer.preferredFormats.first ?? .campusLibrary)
        _useMutualSwap = State(initialValue: true)
    }

    private var myTeachingSkills: [SkillOffering] {
        store.myProfile.teachingSkills
    }

    private var selectedTeachSkill: SkillOffering? {
        guard useMutualSwap else { return nil }
        return myTeachingSkills.first { $0.id == selectedSkillToTeachId } ?? myTeachingSkills.first
    }

    private var canSubmit: Bool {
        if useMutualSwap {
            return selectedTeachSkill != nil
        } else {
            return store.canProposeCreditSwap()
        }
    }

    var body: some View {
        NavigationStack {
            if didSubmit {
                confirmationView
            } else {
                formView
            }
        }
        .onAppear {
            if selectedSkillToTeachId == nil {
                selectedSkillToTeachId = myTeachingSkills.first?.id
            }
            if myTeachingSkills.isEmpty {
                useMutualSwap = false
            }
        }
    }

    private var formView: some View {
        Form {
            Section("1. Skill You Want to Learn") {
                Picker("Skill", selection: $selectedSkillToLearn) {
                    ForEach(peer.teachingSkills) { skill in
                        Text(skill.name).tag(skill)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }

            Section("2. How Will You Exchange?") {
                Picker("Exchange Method", selection: $useMutualSwap) {
                    Text("1-for-1 Mutual Swap (Free)").tag(true)
                    Text("Use 1 Swap Credit (\(store.swapCredits) left)").tag(false)
                }
                .pickerStyle(.segmented)

                if useMutualSwap {
                    if myTeachingSkills.isEmpty {
                        Text("Add a teaching skill in your Profile to offer a 1-for-1 swap.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Skill You'll Teach", selection: $selectedSkillToTeachId) {
                            ForEach(myTeachingSkills) { skill in
                                Text(skill.name).tag(Optional(skill.id))
                            }
                        }
                    }
                } else {
                    HStack {
                        Image(systemName: "lock.shield.fill")
                            .foregroundStyle(.orange)
                        Text(
                            store.canProposeCreditSwap()
                            ? "1 Credit is held safely in Escrow until both confirm completion."
                            : "You have 0 credits left—offer a 1-for-1 swap or help someone on the Board!"
                        )
                        .font(.caption)
                        .foregroundStyle(store.canProposeCreditSwap() ? AnyShapeStyle(.secondary) : AnyShapeStyle(.red))
                    }
                    .popoverTip(escrowTip)
                }
            }

            Section("3. Meetup Time & Format") {
                Picker("Time Slot", selection: $selectedSlot) {
                    ForEach(peer.availability, id: \.self) { slot in
                        Text(slot).tag(slot)
                    }
                    Text("Flexible / Coordinate in Chat").tag("Flexible")
                }

                Picker("Format", selection: $selectedFormat) {
                    ForEach(SessionFormat.allCases) { format in
                        Label(format.rawValue, systemImage: format.symbolName).tag(format)
                    }
                }
            }

            Section("4. Intro Message") {
                TextField("Say hi and share what you'd like to cover...", text: $introNote, axis: .vertical)
                    .lineLimit(3...5)
            }
        }
        .navigationTitle("Propose Swap")
        .inlineNavigationTitle()
        .macSheetFrame()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Send") {
                    store.proposeSwap(
                        to: peer,
                        skillToLearn: selectedSkillToLearn,
                        skillToTeach: selectedTeachSkill,
                        slot: selectedSlot,
                        format: selectedFormat,
                        note: introNote
                    )
                    withAnimation(.spring) {
                        didSubmit = true
                    }
                }
                .disabled(!canSubmit)
            }
        }
    }

    private var confirmationView: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "paperplane.circle.fill")
                .font(.system(size: 68))
                .foregroundStyle(.green)
                .symbolEffect(.bounce, value: didSubmit)

            Text("Swap Proposal Sent!")
                .font(.title2.bold())

            Text("Your request to learn \(selectedSkillToLearn.name) with \(peer.name) is now in the Swaps tab.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            Button("Done") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.top, 8)
            Spacer()
        }
    }
}
