import SwiftUI

struct BoardView: View {
    @Environment(SkillSwapStore.self) private var store
    @State private var showingNewPost = false
    @State private var selectedCategory: SkillCategory? = nil

    private var filteredPosts: [HelpRequestPost] {
        store.helpBoard.filter { post in
            selectedCategory == nil || post.category == selectedCategory
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    headerBanner

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterChip(title: "All Requests", category: nil)
                            ForEach(SkillCategory.allCases) { category in
                                filterChip(title: category.rawValue, category: category)
                            }
                        }
                        .padding(.horizontal)
                    }

                    ForEach(filteredPosts) { post in
                        HelpPostCard(post: post)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Teach & Learn Board")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewPost = true
                    } label: {
                        Label("Post Request", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingNewPost) {
                NewHelpPostSheet()
            }
        }
    }

    private var headerBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "hands.sparkles.fill")
                .font(.title2)
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text("Quick Peer Help")
                    .font(.subheadline.bold())
                Text("Answer a student's quick skill request to earn +1 Swap Credit right away.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(14)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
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
                HStack(spacing: 6) {
                    SkillPill(
                        title: "Needs: \(post.neededSkill)",
                        symbolName: post.category.symbolName,
                        color: post.category.accentColor
                    )
                }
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
