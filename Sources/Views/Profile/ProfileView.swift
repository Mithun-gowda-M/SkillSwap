import SwiftUI

struct ProfileView: View {
    @Environment(SkillSwapStore.self) private var store
    @State private var showingAddTeachSheet = false
    @State private var showingAddLearnSheet = false
    @State private var showingEditProfileSheet = false

    var body: some View {
        NavigationStack {
            List {
                profileHeaderSection
                impactStatsSection
                teachingSkillsSection
                learningGoalsSection
                creditLedgerSection
                demoControlsSection
            }
            .navigationTitle("My Profile")
            .toolbar {
                ToolbarItem(placement: .adaptiveTrailing) {
                    Button("Edit") {
                        showingEditProfileSheet = true
                    }
                }
            }
            .sheet(isPresented: $showingAddTeachSheet) {
                AddTeachingSkillSheet()
            }
            .sheet(isPresented: $showingAddLearnSheet) {
                AddLearningGoalSheet()
            }
            .sheet(isPresented: $showingEditProfileSheet) {
                EditProfileSheet()
            }
        }
    }

    private var profileHeaderSection: some View {
        Section {
            HStack(spacing: 14) {
                AvatarCircle(
                    initials: store.myProfile.initials,
                    color: store.myProfile.avatarColor,
                    size: 62
                )
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.myProfile.name)
                        .font(.title3.bold())
                    Text("\(store.myProfile.major) • \(store.myProfile.year)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(store.myProfile.university)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)

            Text(store.myProfile.bio)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var impactStatsSection: some View {
        Section("My Zero-Cost Impact") {
            HStack(spacing: 12) {
                statTile(value: "\(store.swapCredits)", label: "Credits", color: .orange, icon: "sparkles")
                statTile(value: "\(store.hoursExchanged)h", label: "Exchanged", color: .indigo, icon: "clock.fill")
                statTile(value: "$\(store.estimatedMoneySaved)", label: "Saved", color: .green, icon: "dollarsign.circle.fill")
            }
            .listRowInsets(EdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 12))

            if store.escrowedCredits > 0 {
                Label("\(store.escrowedCredits) Credit currently protected in Escrow", systemImage: "lock.shield.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.orange)
            }

            NavigationLink {
                ImpactDashboardView()
            } label: {
                Label("View Charts, Badges & Ripple Chain", systemImage: "chart.bar.xaxis")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.indigo)
            }
        }
    }

    private var teachingSkillsSection: some View {
        Section {
            ForEach(store.myProfile.teachingSkills) { skill in
                HStack {
                    Image(systemName: skill.category.symbolName)
                        .foregroundStyle(skill.category.accentColor)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(skill.name)
                            .font(.subheadline.bold())
                        Text("\(skill.proficiency.rawValue) • \(skill.category.rawValue)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .contextMenu {
                    Button(role: .destructive) {
                        store.removeTeachingSkill(skill)
                    } label: {
                        Label("Remove Skill", systemImage: "trash")
                    }
                }
            }
            .onDelete { offsets in
                for index in offsets {
                    let skill = store.myProfile.teachingSkills[index]
                    store.removeTeachingSkill(skill)
                }
            }

            Button {
                showingAddTeachSheet = true
            } label: {
                Label("Add Skill I Can Teach", systemImage: "plus.circle.fill")
            }
        } header: {
            Text("Skills I Can Teach")
        } footer: {
            Text("Updating your skills immediately updates your Mutual Matches in Discover.")
        }
    }

    private var learningGoalsSection: some View {
        Section("Skills I Want to Learn") {
            ForEach(store.myProfile.learningGoals) { goal in
                HStack {
                    Image(systemName: goal.category.symbolName)
                        .foregroundStyle(goal.category.accentColor)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(goal.skillName)
                            .font(.subheadline.bold())
                        Text(goal.whyLearning)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .contextMenu {
                    Button(role: .destructive) {
                        store.removeLearningGoal(goal)
                    } label: {
                        Label("Remove Goal", systemImage: "trash")
                    }
                }
            }
            .onDelete { offsets in
                for index in offsets {
                    let goal = store.myProfile.learningGoals[index]
                    store.removeLearningGoal(goal)
                }
            }

            Button {
                showingAddLearnSheet = true
            } label: {
                Label("Add Learning Goal", systemImage: "plus.circle.fill")
            }
        }
    }

    private var creditLedgerSection: some View {
        Section("Swap Credit Ledger") {
            ForEach(store.creditHistory) { item in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.subheadline.weight(.medium))
                        Text("\(item.subtitle) • \(item.dateLabel)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(item.delta > 0 ? "+\(item.delta)" : "\(item.delta)")
                        .font(.subheadline.bold())
                        .monospacedDigit()
                        .foregroundStyle(item.delta > 0 ? .green : .orange)
                }
            }
        }
    }

    private var demoControlsSection: some View {
        Section("Swift Student Challenge Demo") {
            Button {
                withAnimation {
                    store.hasCompletedOnboarding = false
                }
            } label: {
                Label("Replay Skill Picker", systemImage: "play.circle")
            }

            Button {
                withAnimation {
                    store.signOut()
                }
            } label: {
                Label("Back to Login Screen", systemImage: "rectangle.portrait.and.arrow.right")
            }

            Button(role: .destructive) {
                withAnimation {
                    store.resetDemoData()
                }
            } label: {
                Label("Reset Demo Data", systemImage: "arrow.counterclockwise")
            }
        }
    }

    private func statTile(value: String, label: String, color: Color, icon: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .foregroundStyle(color)
            Text(value)
                .font(.title3.bold())
                .monospacedDigit()
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct EditProfileSheet: View {
    @Environment(SkillSwapStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var major = ""
    @State private var year = ""
    @State private var university = ""
    @State private var bio = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Student Details") {
                    TextField("Full Name", text: $name)
                    TextField("Major", text: $major)
                    TextField("Year (e.g., Sophomore)", text: $year)
                    TextField("University", text: $university)
                }
                Section("Bio") {
                    TextField("Tell peers what you're excited to learn or teach", text: $bio, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .navigationTitle("Edit Profile")
            .inlineNavigationTitle()
            .macSheetFrame()
            .onAppear {
                name = store.myProfile.name
                major = store.myProfile.major
                year = store.myProfile.year
                university = store.myProfile.university
                bio = store.myProfile.bio
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.updateProfile(
                            name: name,
                            major: major,
                            year: year,
                            university: university,
                            bio: bio
                        )
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct AddTeachingSkillSheet: View {
    @Environment(SkillSwapStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var category: SkillCategory = .coding
    @State private var proficiency: SkillProficiency = .intermediate
    @State private var overview = ""

    private var extractedKeywords: [String] {
        LessonPlanner.extractFocusKeywords(from: "\(name) \(overview)")
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Skill name (e.g., React, Piano)", text: $name)
                    .onChange(of: name) { _, newValue in
                        if !newValue.isEmpty {
                            category = LessonPlanner.suggestCategory(for: newValue)
                        }
                    }
                Picker("Category", selection: $category) {
                    ForEach(SkillCategory.allCases) { cat in
                        Text(cat.rawValue).tag(cat)
                    }
                }
                Picker("Level", selection: $proficiency) {
                    ForEach(SkillProficiency.allCases) { level in
                        Text(level.rawValue).tag(level)
                    }
                }
                TextField("What will a 45-min session cover?", text: $overview, axis: .vertical)
                    .lineLimit(2...4)

                if !extractedKeywords.isEmpty {
                    Section("On-Device NLP Lesson Tags") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(extractedKeywords, id: \.self) { word in
                                    SkillPill(title: word, symbolName: "sparkles", color: category.accentColor)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Teaching Skill")
            .inlineNavigationTitle()
            .macSheetFrame()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        store.addTeachingSkill(
                            name: name,
                            category: category,
                            proficiency: proficiency,
                            overview: overview
                        )
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

private struct AddLearningGoalSheet: View {
    @Environment(SkillSwapStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var category: SkillCategory = .design
    @State private var reason = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Skill you want to learn", text: $name)
                Picker("Category", selection: $category) {
                    ForEach(SkillCategory.allCases) { cat in
                        Text(cat.rawValue).tag(cat)
                    }
                }
                TextField("Why do you want to learn it?", text: $reason, axis: .vertical)
                    .lineLimit(2...4)
            }
            .navigationTitle("Add Learning Goal")
            .inlineNavigationTitle()
            .macSheetFrame()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        store.addLearningGoal(name: name, category: category, reason: reason)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
