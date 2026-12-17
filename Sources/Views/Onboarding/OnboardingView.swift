import SwiftUI

struct OnboardingView: View {
    @Environment(SkillSwapStore.self) private var store
    @State private var currentPage = 0
    @State private var selectedLearnSkills: Set<String> = ["Figma UI Design", "Acoustic Guitar", "Spanish Conversation"]
    @State private var selectedTeachSkills: Set<String> = ["SwiftUI Basics", "Python Debugging"]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.indigo)
                    Text("SkillSwap")
                        .font(.headline.bold())
                }
                Spacer()
                Button("Skip") {
                    finishOnboarding(applyCustomSelections: false)
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            #if os(iOS)
            TabView(selection: $currentPage) {
                welcomePage
                    .tag(0)
                economyPage
                    .tag(1)
                customizeSkillsPage
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            #else
            Group {
                switch currentPage {
                case 0: welcomePage
                case 1: economyPage
                default: customizeSkillsPage
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    Button {
                        withAnimation(.snappy) { currentPage = index }
                    } label: {
                        Capsule()
                            .fill(currentPage == index ? Color.indigo : Color.secondary.opacity(0.3))
                            .frame(width: currentPage == index ? 22 : 8, height: 8)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Page \(index + 1) of 3")
                }
            }
            .padding(.bottom, 10)
            #endif

            bottomControls
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
        .background(AppSurface.groupedBackground)
    }

    private var welcomePage: some View {
        VStack(spacing: 22) {
            Spacer()
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.indigo.opacity(0.22), .teal.opacity(0.18)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 150, height: 150)

                Image(systemName: "person.2.wave.2.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.indigo)
                    .symbolEffect(.pulse)
            }

            VStack(spacing: 10) {
                Text("Learn Anything.\nSpend Zero Dollars.")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)

                Text("Paid courses shouldn't block curious students. Trade skills you already know—from SwiftUI to Guitar—with peers on campus.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            HStack(spacing: 12) {
                featureChip(icon: "dollarsign.circle.fill", text: "$0 Tuition", color: .green)
                featureChip(icon: "arrow.left.arrow.right", text: "1-for-1 Swaps", color: .indigo)
                featureChip(icon: "sparkles", text: "Swap Credits", color: .orange)
            }
            Spacer()
        }
    }

    private var economyPage: some View {
        VStack(spacing: 22) {
            Spacer()
            Text("Two Fair Ways to Swap")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)

            VStack(spacing: 14) {
                howItWorksCard(
                    icon: "arrow.triangle.swap",
                    color: .green,
                    title: "1-for-1 Mutual Swaps",
                    detail: "You teach Maya SwiftUI Basics, and Maya teaches you Figma UI Design. Zero credits needed!"
                )
                howItWorksCard(
                    icon: "sparkles",
                    color: .orange,
                    title: "Time-Credit Economy",
                    detail: "Start with 3 free Swap Credits. Spend 1 credit to learn any skill, and earn +1 whenever you teach a peer."
                )
                howItWorksCard(
                    icon: "checkmark.seal.fill",
                    color: .indigo,
                    title: "Structured 45-Min Sessions",
                    detail: "Built-in milestones, campus or video meetups, and peer endorsements keep learning focused and fun."
                )
            }
            .padding(.horizontal, 24)
            Spacer()
        }
    }

    private var customizeSkillsPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Personalize Your Matches")
                        .font(.title2.bold())
                    Text("Tap skills you can share and skills you want to learn. Your Discover feed updates live!")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Label("I Can Teach", systemImage: "graduationcap.fill")
                        .font(.headline)
                        .foregroundStyle(.indigo)

                    FlowChipGrid(
                        items: SampleData.suggestedSkillChips,
                        selected: $selectedTeachSkills,
                        accentColor: .indigo
                    )
                }
                .padding(16)
                .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Label("I Want to Learn", systemImage: "lightbulb.fill")
                        .font(.headline)
                        .foregroundStyle(.teal)

                    FlowChipGrid(
                        items: SampleData.suggestedSkillChips,
                        selected: $selectedLearnSkills,
                        accentColor: .teal
                    )
                }
                .padding(16)
                .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 40)
        }
    }

    private var bottomControls: some View {
        HStack {
            if currentPage > 0 {
                Button("Back") {
                    withAnimation { currentPage -= 1 }
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }

            Spacer()

            if currentPage < 2 {
                Button {
                    withAnimation { currentPage += 1 }
                } label: {
                    HStack {
                        Text("Next")
                        Image(systemName: "arrow.right")
                    }
                    .frame(minWidth: 110)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            } else {
                Button {
                    finishOnboarding(applyCustomSelections: true)
                } label: {
                    HStack {
                        Text("Find Skill Matches")
                        Image(systemName: "sparkles")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
    }

    private func featureChip(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(text)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(AppSurface.cardBackground, in: Capsule())
    }

    private func howItWorksCard(icon: String, color: Color, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 42, height: 42)
                .background(color.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func finishOnboarding(applyCustomSelections: Bool) {
        if applyCustomSelections {
            let categoryMap = Dictionary(uniqueKeysWithValues: SampleData.suggestedSkillChips)
            if !selectedTeachSkills.isEmpty {
                store.myProfile.teachingSkills = selectedTeachSkills.sorted().map { name in
                    SkillOffering(
                        name: name,
                        category: categoryMap[name] ?? .coding,
                        proficiency: .intermediate,
                        sessionOverview: "Hands-on 45-minute student peer session.",
                        sampleTopics: ["Foundations", "Live Practice", "Q&A"]
                    )
                }
            }
            if !selectedLearnSkills.isEmpty {
                store.myProfile.learningGoals = selectedLearnSkills.sorted().map { name in
                    LearningGoal(
                        skillName: name,
                        category: categoryMap[name] ?? .design,
                        whyLearning: "Excited to learn from a peer without course fees."
                    )
                }
            }
        }
        withAnimation(.spring(duration: 0.4)) {
            store.hasCompletedOnboarding = true
        }
        store.saveState()
    }
}

private struct FlowChipGrid: View {
    let items: [(String, SkillCategory)]
    @Binding var selected: Set<String>
    let accentColor: Color

    private let columns = [GridItem(.adaptive(minimum: 135), spacing: 8)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(items, id: \.0) { item in
                let isSelected = selected.contains(item.0)
                Button {
                    if isSelected {
                        selected.remove(item.0)
                    } else {
                        selected.insert(item.0)
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isSelected ? "checkmark.circle.fill" : item.1.symbolName)
                            .font(.caption)
                        Text(item.0)
                            .font(.caption.weight(.medium))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(
                        isSelected ? accentColor : AppSurface.subtleBackground,
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .foregroundStyle(isSelected ? .white : .primary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
