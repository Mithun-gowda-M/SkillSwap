import SwiftUI
import Combine

struct SwapStudioView: View {
    @Environment(SkillSwapStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let swapId: UUID

    @State private var selectedTool: StudioTool = .timer

    enum StudioTool: String, CaseIterable, Identifiable {
        case timer = "Split Timer"
        case whiteboard = "Whiteboard"
        case flashcards = "Flashcards"
        var id: String { rawValue }
    }

    private var swap: SkillSwapSession? {
        store.swaps.first { $0.id == swapId }
    }

    var body: some View {
        NavigationStack {
            if let swap {
                VStack(spacing: 14) {
                    Picker("Studio Tool", selection: $selectedTool) {
                        ForEach(StudioTool.allCases) { tool in
                            Text(tool.rawValue).tag(tool)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    switch selectedTool {
                    case .timer:
                        SplitTimerPane(swap: swap)
                    case .whiteboard:
                        WhiteboardPane(swapId: swap.id, skillName: swap.skillToLearn)
                    case .flashcards:
                        FlashcardsPane(swap: swap)
                    }
                }
                .padding(.top, 8)
                .background(Color(.systemGroupedBackground))
                .navigationTitle("Swap Studio")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
            } else {
                ContentUnavailableView("Session Unavailable", systemImage: "exclamationmark.triangle")
            }
        }
    }
}

private struct SplitTimerPane: View {
    let swap: SkillSwapSession

    @State private var isLearningHalf = true
    @State private var totalSeconds: Int = 20 * 60
    @State private var remainingSeconds: Int = 20 * 60
    @State private var isRunning = false
    @State private var phaseFlipCounter = 0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var activeSkillTitle: String {
        if isLearningHalf {
            return "Learning \(swap.skillToLearn)"
        } else if let teach = swap.skillToTeach {
            return "Teaching \(teach)"
        } else {
            return "Practice & Q&A"
        }
    }

    private var phaseColor: Color {
        isLearningHalf ? swap.skillToLearnCategory.accentColor : .indigo
    }

    private var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return Double(remainingSeconds) / Double(totalSeconds)
    }

    private var formattedTime: String {
        let mins = remainingSeconds / 60
        let secs = remainingSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                VStack(spacing: 6) {
                    Text(isLearningHalf ? "PHASE 1 OF 2" : "PHASE 2 OF 2")
                        .font(.caption.bold())
                        .foregroundStyle(phaseColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(phaseColor.opacity(0.14), in: Capsule())

                    Text(activeSkillTitle)
                        .font(.title2.bold())
                        .multilineTextAlignment(.center)

                    Text("With \(swap.peerName) • \(swap.format.rawValue)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 8)

                ZStack {
                    Circle()
                        .stroke(Color.secondary.opacity(0.15), lineWidth: 16)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            phaseColor.gradient,
                            style: StrokeStyle(lineWidth: 16, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.4), value: progress)

                    VStack(spacing: 6) {
                        Text(formattedTime)
                            .font(.system(size: 46, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text(isRunning ? "Session Live" : "Paused")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 220, height: 220)
                .padding(.vertical, 8)

                HStack(spacing: 14) {
                    Button {
                        withAnimation(.snappy) {
                            isRunning.toggle()
                        }
                    } label: {
                        Label(isRunning ? "Pause" : "Start Timer", systemImage: isRunning ? "pause.fill" : "play.fill")
                            .fontWeight(.semibold)
                            .frame(minWidth: 140)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(phaseColor)
                    .controlSize(.large)

                    Button {
                        switchPhase()
                    } label: {
                        Label("Switch Half", systemImage: "arrow.left.arrow.right")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }

                HStack(spacing: 12) {
                    Button("-5 min") {
                        adjustTime(by: -300)
                    }
                    .buttonStyle(.bordered)

                    Button("+5 min") {
                        adjustTime(by: 300)
                    }
                    .buttonStyle(.bordered)

                    Button("Reset") {
                        isRunning = false
                        totalSeconds = 20 * 60
                        remainingSeconds = totalSeconds
                    }
                    .buttonStyle(.bordered)
                }
                .font(.subheadline.weight(.medium))

                VStack(alignment: .leading, spacing: 6) {
                    Label("Why Split-Timer?", systemImage: "scale.3d")
                        .font(.subheadline.bold())
                    Text("A structured two-half timer guarantees both students get equal teaching and learning time—keeping every peer swap fair.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal)
            }
            .padding(.bottom, 24)
        }
        .sensoryFeedback(.success, trigger: phaseFlipCounter)
        .onReceive(timer) { _ in
            guard isRunning else { return }
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else {
                switchPhase()
            }
        }
    }

    private func switchPhase() {
        isLearningHalf.toggle()
        totalSeconds = 20 * 60
        remainingSeconds = totalSeconds
        phaseFlipCounter += 1
    }

    private func adjustTime(by delta: Int) {
        let updated = max(60, remainingSeconds + delta)
        remainingSeconds = updated
        if updated > totalSeconds {
            totalSeconds = updated
        }
    }
}

private struct StrokeSegment: Identifiable {
    let id = UUID()
    var points: [CGPoint]
    var color: Color
    var lineWidth: CGFloat
}

private struct WhiteboardPane: View {
    @Environment(SkillSwapStore.self) private var store
    let swapId: UUID
    let skillName: String

    @State private var strokes: [StrokeSegment] = []
    @State private var activeStroke: StrokeSegment? = nil
    @State private var selectedColor: Color = .indigo
    @State private var snapshotSavedFeedback = false

    private let palette: [(String, Color)] = [
        ("Indigo", .indigo),
        ("Pink", .pink),
        ("Teal", .teal),
        ("Orange", .orange),
        ("Ink", .primary)
    ]

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Draw diagrams, chord boxes, or UI wireframes together")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal)

            Canvas { context, _ in
                for stroke in strokes {
                    draw(stroke: stroke, in: &context)
                }
                if let activeStroke {
                    draw(stroke: activeStroke, in: &context)
                }
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.secondary.opacity(0.2), lineWidth: 1)
            )
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if activeStroke == nil {
                            activeStroke = StrokeSegment(
                                points: [value.location],
                                color: selectedColor,
                                lineWidth: 3.5
                            )
                        } else {
                            activeStroke?.points.append(value.location)
                        }
                    }
                    .onEnded { _ in
                        if let activeStroke {
                            strokes.append(activeStroke)
                        }
                        activeStroke = nil
                    }
            )
            .padding(.horizontal)

            HStack(spacing: 12) {
                ForEach(palette, id: \.0) { item in
                    Button {
                        selectedColor = item.1
                    } label: {
                        Circle()
                            .fill(item.1)
                            .frame(width: 26, height: 26)
                            .overlay(
                                Circle()
                                    .strokeBorder(.white, lineWidth: selectedColor == item.1 ? 2.5 : 0)
                            )
                            .shadow(radius: selectedColor == item.1 ? 3 : 0)
                    }
                }

                Spacer()

                Button {
                    if !strokes.isEmpty { strokes.removeLast() }
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
                .buttonStyle(.bordered)
                .disabled(strokes.isEmpty)

                Button {
                    strokes.removeAll()
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.bordered)
                .disabled(strokes.isEmpty)
            }
            .padding(.horizontal)

            Button {
                store.saveSketchSnapshot(
                    swapId: swapId,
                    summary: "Saved \(strokes.count)-stroke sketch for \(skillName)."
                )
                withAnimation(.spring) {
                    snapshotSavedFeedback = true
                }
            } label: {
                Label(
                    snapshotSavedFeedback ? "Snapshot Logged in Chat!" : "Save Sketch Snapshot to Notes",
                    systemImage: snapshotSavedFeedback ? "checkmark.circle.fill" : "square.and.arrow.down"
                )
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(snapshotSavedFeedback ? .green : .indigo)
            .disabled(strokes.isEmpty)
            .padding(.horizontal)
            .padding(.bottom, 16)
        }
    }

    private func draw(stroke: StrokeSegment, in context: inout GraphicsContext) {
        guard stroke.points.count > 1 else {
            if let pt = stroke.points.first {
                let dot = Path(ellipseIn: CGRect(x: pt.x - 2, y: pt.y - 2, width: 4, height: 4))
                context.fill(dot, with: .color(stroke.color))
            }
            return
        }
        var path = Path()
        path.move(to: stroke.points[0])
        for point in stroke.points.dropFirst() {
            path.addLine(to: point)
        }
        context.stroke(
            path,
            with: .color(stroke.color),
            style: StrokeStyle(lineWidth: stroke.lineWidth, lineCap: .round, lineJoin: .round)
        )
    }
}

private struct FlashcardsPane: View {
    @Environment(SkillSwapStore.self) private var store
    let swap: SkillSwapSession

    @State private var flippedCardIds: Set<UUID> = []
    @State private var speechCoach = SpeechCoach()

    private var masteredCount: Int {
        swap.flashcards.filter(\.isMastered).count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Label("On-Device NLP Recall Deck", systemImage: "brain.head.profile")
                            .font(.subheadline.bold())
                            .foregroundStyle(.indigo)
                        Spacer()
                        Text("\(masteredCount)/\(swap.flashcards.count) Mastered")
                            .font(.caption.bold())
                            .foregroundStyle(.green)
                    }
                    ProgressView(
                        value: Double(masteredCount),
                        total: Double(max(1, swap.flashcards.count))
                    )
                    .tint(.green)
                }
                .padding(14)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                ForEach(swap.flashcards) { card in
                    let isFlipped = flippedCardIds.contains(card.id)
                    VStack(alignment: .leading, spacing: 12) {
                        Button {
                            withAnimation(.spring(duration: 0.35)) {
                                if isFlipped {
                                    flippedCardIds.remove(card.id)
                                } else {
                                    flippedCardIds.insert(card.id)
                                }
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(isFlipped ? "TAKEAWAY ANSWER" : "TAP TO REVEAL")
                                        .font(.caption2.bold())
                                        .foregroundStyle(isFlipped ? .teal : .indigo)
                                    Spacer()
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Text(isFlipped ? card.answer : card.prompt)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                    .multilineTextAlignment(.leading)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.plain)

                        Divider()

                        HStack {
                            Button {
                                withAnimation(.snappy) {
                                    store.toggleFlashcardMastered(swapId: swap.id, cardId: card.id)
                                }
                            } label: {
                                Label(
                                    card.isMastered ? "Mastered!" : "Mark as Understood",
                                    systemImage: card.isMastered ? "checkmark.circle.fill" : "circle"
                                )
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(card.isMastered ? .green : .indigo)
                            }
                            .buttonStyle(.plain)

                            Spacer()

                            let isSpeaking = speechCoach.activeCardId == card.id
                            Button {
                                let spokenText = isFlipped ? card.answer : card.prompt
                                speechCoach.toggleSpeak(
                                    text: spokenText,
                                    skillName: swap.skillToLearn,
                                    cardId: card.id
                                )
                            } label: {
                                Label(
                                    isSpeaking ? "Stop Audio" : "Listen",
                                    systemImage: isSpeaking ? "speaker.wave.2.fill" : "speaker.wave.2"
                                )
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(
                                    (isSpeaking ? Color.teal : Color.indigo).opacity(0.14),
                                    in: Capsule()
                                )
                                .foregroundStyle(isSpeaking ? .teal : .indigo)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Listen to flashcard aloud")
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(card.isMastered ? Color.green.opacity(0.45) : Color.clear, lineWidth: 1.5)
                    )
                }
            }
            .padding()
        }
        .onDisappear {
            speechCoach.stop()
        }
    }
}
