import SwiftUI

struct BoardView: View {
    @Environment(SkillSwapStore.self) private var store
    @State private var boardMode: BoardTab = .skillJams
    @State private var showingNewPost = false
    @State private var showingNewJam = false
    @State private var selectedCategory: SkillCategory? = nil

    enum BoardTab: String, CaseIterable, Identifiable {
        case skillJams = "Skill Jams"
        case helpRequests = "Help Board"
        var id: String { rawValue }
    }

    private var filteredPosts: [HelpRequestPost] {
        store.helpBoard.filter { post in
            selectedCategory == nil || post.category == selectedCategory
        }
    }

    private var filteredJams: [SkillJamCircle] {
        store.skillJams.filter { jam in
            selectedCategory == nil || jam.category == selectedCategory
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                Picker("Board Mode", selection: $boardMode.animation(.snappy)) {
                    ForEach(BoardTab.allCases) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 14) {
                        headerBanner

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                filterChip(title: "All", category: nil)
                                ForEach(SkillCategory.allCases) { category in
                                    filterChip(title: category.rawValue, category: category)
                                }
                            }
                            .padding(.horizontal)
                        }

                        if boardMode == .skillJams {
                            ForEach(filteredJams) { jam in
                                SkillJamCard(jam: jam)
                                    .padding(.horizontal)
                            }
                        } else {
                            ForEach(filteredPosts) { post in
                                HelpPostCard(post: post)
                                    .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Campus Circles")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if boardMode == .skillJams {
                            showingNewJam = true
                        } else {
                            showingNewPost = true
                        }
                    } label: {
                        Label(
                            boardMode == .skillJams ? "Host Jam" : "Post Request",
                            systemImage: "plus.circle.fill"
                        )
                    }
                }
            }
            .sheet(isPresented: $showingNewPost) {
                NewHelpPostSheet()
            }
            .sheet(isPresented: $showingNewJam) {
                NewSkillJamSheet()
            }
        }
    }

    private var headerBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: boardMode == .skillJams ? "person.3.sequence.fill" : "hands.sparkles.fill")
                .font(.title2)
                .foregroundStyle(boardMode == .skillJams ? .indigo : .orange)
            VStack(alignment: .leading, spacing: 2) {
                Text(boardMode == .skillJams ? "Free Micro-Workshops" : "Quick Peer Help")
                    .font(.subheadline.bold())
                Text(
                    boardMode == .skillJams
                    ? "Join a small student circle for free, or host one to earn +1 Swap Credit."
                    : "Answer a student's quick skill request to earn +1 Swap Credit right away."
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .background(
            (boardMode == .skillJams ? Color.indigo : Color.orange).opacity(0.12),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .padding(.horizontal)
    }

    private func filterChip(title: String, category: SkillCategory?) -> some View {
        let isSelected = selectedCategory == category
        return Button {
            withAnimation(.snappy) { selectedCategory = category }
        } label: {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    isSelected ? (category?.accentColor ?? .indigo) : Color(.secondarySystemGroupedBackground),
                    in: Capsule()
                )
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

private struct SkillJamCard: View {
    @Environment(SkillSwapStore.self) private var store
    let jam: SkillJamCircle

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                AvatarCircle(initials: jam.hostInitials, color: jam.hostColor, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(jam.title)
                        .font(.headline)
                    Text("Hosted by \(jam.hostName) • \(jam.hostMajor)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            HStack(spacing: 8) {
                SkillPill(
                    title: jam.category.rawValue,
                    symbolName: jam.category.symbolName,
                    color: jam.category.accentColor
                )
                Label(jam.timeLabel, systemImage: "calendar")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                Label(jam.format.rawValue, systemImage: jam.format.symbolName)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Text(jam.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                ForEach(jam.agenda, id: \.self) { step in
                    Label(step, systemImage: "clock.arrow.circlepath")
                        .font(.caption)
                        .foregroundStyle(.primary)
                }
            }

            HStack {
                Text("\(jam.takenSeats)/\(jam.maxSeats) seats filled")
                    .font(.caption.bold())
                    .foregroundStyle(jam.seatsRemaining == 0 ? .red : .secondary)
                Spacer()
                Button {
                    withAnimation(.spring) {
                        store.toggleJoinJam(jam)
                    }
                } label: {
                    Label(
                        jam.isJoined ? "Seat Reserved" : "Join Free",
                        systemImage: jam.isJoined ? "checkmark.circle.fill" : "plus.circle"
                    )
                    .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(jam.isJoined ? .green : jam.category.accentColor)
                .disabled(!jam.isJoined && jam.seatsRemaining == 0)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct HelpPostCard: View {
    @Environment(SkillSwapStore.self) private var store
    let post: HelpRequestPost

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                AvatarCircle(initials: post.authorInitials, color: post.authorColor, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.authorName)
                        .font(.subheadline.bold())
                    Text(post.authorMajor)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(post.urgencyLabel)
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.14), in: Capsule())
                    .foregroundStyle(.orange)
            }

            VStack(alignment: .leading, spacing: 6) {
                SkillPill(
                    title: "Needs: \(post.neededSkill)",
                    symbolName: post.category.symbolName,
                    color: post.category.accentColor
                )
                Label("Offering in return: \(post.offeredSkill)", systemImage: "arrow.left.arrow.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.indigo)
            }

            Text(post.details)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if !post.isPostedByMe {
                Button {
                    withAnimation(.spring) {
                        store.respondToHelpPost(post)
                    }
                } label: {
                    HStack {
                        Image(systemName: post.isRespondedByMe ? "checkmark.circle.fill" : "hand.raised.fill")
                        Text(post.isRespondedByMe ? "Offer Sent (+1 Credit Earned)" : "Offer to Help (+1 Credit)")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(post.isRespondedByMe ? .green : .indigo)
                .disabled(post.isRespondedByMe)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

private struct NewSkillJamSheet: View {
    @Environment(SkillSwapStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var category: SkillCategory = .coding
    @State private var format: SessionFormat = .campusLibrary
    @State private var timeLabel = "Saturday 3:00 PM"
    @State private var summary = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Workshop Details") {
                    TextField("e.g., SwiftUI Layouts Crash Course", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(SkillCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    Picker("Format", selection: $format) {
                        ForEach(SessionFormat.allCases) { fmt in
                            Label(fmt.rawValue, systemImage: fmt.symbolName).tag(fmt)
                        }
                    }
                    TextField("When?", text: $timeLabel)
                }

                Section("What Will Students Learn?") {
                    TextField("Describe the 45-min hands-on session...", text: $summary, axis: .vertical)
                        .lineLimit(3...5)
                }

                Section {
                    Label("Hosting a free campus circle earns you +1 Swap Credit!", systemImage: "sparkles")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            .navigationTitle("Host Skill Jam")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Publish") {
                        store.createSkillJam(
                            title: title,
                            category: category,
                            format: format,
                            timeLabel: timeLabel,
                            summary: summary
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

private struct NewHelpPostSheet: View {
    @Environment(SkillSwapStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var neededSkill = ""
    @State private var category: SkillCategory = .coding
    @State private var offeredSkill = ""
    @State private var urgency = "This Week"
    @State private var details = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("What Do You Need Help With?") {
                    TextField("e.g., SwiftUI Lists, Calc II Integrals", text: $neededSkill)
                    Picker("Category", selection: $category) {
                        ForEach(SkillCategory.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                }

                Section("What Can You Offer?") {
                    TextField("e.g., Python Debugging or 1 Swap Credit", text: $offeredSkill)
                    Picker("Timeframe", selection: $urgency) {
                        Text("Today / Urgent").tag("Today")
                        Text("This Week").tag("This Week")
                        Text("Flexible").tag("Flexible")
                    }
                }

                Section("Details") {
                    TextField("Describe your goal or question...", text: $details, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .navigationTitle("Post Skill Request")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        store.createHelpPost(
                            neededSkill: neededSkill,
                            category: category,
                            offeredSkill: offeredSkill,
                            urgency: urgency,
                            details: details
                        )
                        dismiss()
                    }
                    .disabled(neededSkill.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
