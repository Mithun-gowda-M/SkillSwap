import SwiftUI
import TipKit

struct DiscoverView: View {
    @Environment(SkillSwapStore.self) private var store
    @State private var selectedCategory: SkillCategory? = nil
    @State private var searchText: String = ""
    @State private var mutualOnly: Bool = false
    @State private var selectedPeer: StudentProfile? = nil
    @State private var viewMode: DiscoverMode = .list

    private let skillGraphTip = SkillGraphTip()

    enum DiscoverMode: String, CaseIterable, Identifiable {
        case list = "List"
        case graph = "Skill Graph"
        var id: String { rawValue }
    }

    private var matches: [SwapMatch] {
        store.rankedMatches(
            category: selectedCategory,
            searchText: searchText,
            mutualOnly: mutualOnly
        )
    }

    private var mutualSpotlight: [SwapMatch] {
        store.rankedMatches(mutualOnly: true)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    impactBanner

                    if searchText.isEmpty && selectedCategory == nil && !mutualOnly && !mutualSpotlight.isEmpty {
                        spotlightSection
                    }

                    filterBar

                    if viewMode == .graph && !matches.isEmpty {
                        SkillConstellationView(
                            myInitials: store.myProfile.initials,
                            matches: matches,
                            onSelectPeer: { peer in
                                selectedPeer = peer
                            }
                        )
                    } else {
                        allMatchesSection
                    }
                }
                .padding(.vertical, 12)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Discover Peers")
            .searchable(text: $searchText, prompt: "Search skills, majors, or students")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    CreditPillButton(credits: store.swapCredits)
                }
            }
            .navigationDestination(item: $selectedPeer) { peer in
                StudentDetailView(peer: peer)
            }
            .onAppear {
                viewMode = store.discoverDefaultToGraph ? .graph : .list
            }
            .onChange(of: store.discoverDefaultToGraph) { _, useGraph in
                viewMode = useGraph ? .graph : .list
            }
        }
    }

    private var impactBanner: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Zero-Cost Campus Exchange")
                    .font(.subheadline.bold())
                Text("You've saved ~$\(store.estimatedMoneySaved) in course fees across \(store.hoursExchanged) peer hours.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "graduationcap.circle.fill")
                .font(.system(size: 34))
                .foregroundStyle(.indigo)
        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [.indigo.opacity(0.14), .teal.opacity(0.10)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .padding(.horizontal)
    }

    private var spotlightSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Best Mutual Swaps", systemImage: "arrow.triangle.2.circlepath")
                    .font(.headline)
                Spacer()
                Text("\(mutualSpotlight.count) found")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(mutualSpotlight) { match in
                        Button {
                            selectedPeer = match.student
                        } label: {
                            MutualSpotlightCard(match: match)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    categoryChip(title: "All Skills", symbol: "square.grid.2x2.fill", category: nil, color: .indigo)

                    ForEach(SkillCategory.allCases) { category in
                        categoryChip(
                            title: category.rawValue,
                            symbol: category.symbolName,
                            category: category,
                            color: category.accentColor
                        )
                    }
                }
                .padding(.horizontal)
            }

            HStack {
                Toggle(isOn: $mutualOnly.animation(.snappy)) {
                    Label("Mutual 1-for-1 Swaps", systemImage: "arrow.left.arrow.right.circle.fill")
                        .font(.subheadline.weight(.medium))
                }
                .tint(.green)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .padding(.horizontal)

            Picker("View Mode", selection: $viewMode.animation(.snappy)) {
                ForEach(DiscoverMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .popoverTip(skillGraphTip)
            .padding(.horizontal)
        }
    }

    private var allMatchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(selectedCategory?.rawValue ?? "Recommended Students")
                .font(.headline)
                .padding(.horizontal)

            if matches.isEmpty {
                EmptyStateCard(
                    symbolName: "magnifyingglass",
                    title: "No Matching Students",
                    message: "Try clearing a filter or adding more learning goals in your Profile."
                )
                .padding(.horizontal)
            } else {
                ForEach(matches) { match in
                    Button {
                        selectedPeer = match.student
                    } label: {
                        StudentMatchCard(match: match)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)
                }
            }
        }
    }

    private func categoryChip(title: String, symbol: String, category: SkillCategory?, color: Color) -> some View {
        let isSelected = selectedCategory == category
        return Button {
            withAnimation(.snappy) {
                selectedCategory = category
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.caption.weight(.semibold))
                Text(title)
                    .font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                isSelected ? color : Color(.secondarySystemGroupedBackground),
                in: Capsule()
            )
            .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

private struct MutualSpotlightCard: View {
    let match: SwapMatch

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                AvatarCircle(initials: match.student.initials, color: match.student.avatarColor, size: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text(match.student.name)
                        .font(.subheadline.bold())
                        .lineLimit(1)
                    Text(match.student.major)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                MatchRingBadge(score: match.matchScore, isMutual: true)
            }

            VStack(alignment: .leading, spacing: 5) {
                if let learn = match.theyTeachYouWant.first {
                    Label("Learn: \(learn.name)", systemImage: "arrow.down.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.teal)
                        .lineLimit(1)
                }
                if let teach = match.youTeachTheyWant.first {
                    Label("Teach: \(teach.name)", systemImage: "arrow.up.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.indigo)
                        .lineLimit(1)
                }
            }
        }
        .padding(14)
        .frame(width: 245, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.green.opacity(0.35), lineWidth: 1)
        )
    }
}

private struct StudentMatchCard: View {
    let match: SwapMatch

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                AvatarCircle(initials: match.student.initials, color: match.student.avatarColor, size: 50)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(match.student.name)
                            .font(.headline)
                        Image(systemName: match.student.verificationTier.symbolName)
                            .font(.caption)
                            .foregroundStyle(match.student.verificationTier.badgeColor)
                        Text("• \(match.student.year)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text(match.student.major)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                        Text(String(format: "%.1f", match.student.rating))
                            .font(.caption.bold())
                        Text("(\(match.student.completedSwapsCount) swaps)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                MatchRingBadge(score: match.matchScore, isMutual: match.isMutualSwap)
            }

            HStack(spacing: 6) {
                Image(systemName: match.isMutualSwap ? "arrow.triangle.swap" : "sparkles")
                    .font(.caption.weight(.bold))
                Text(match.matchHeadline)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                (match.isMutualSwap ? Color.green : Color.indigo).opacity(0.12),
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
            .foregroundStyle(match.isMutualSwap ? .green : .indigo)

            VStack(alignment: .leading, spacing: 6) {
                Text("Teaches")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(match.student.teachingSkills) { skill in
                            SkillPill(
                                title: skill.name,
                                symbolName: skill.category.symbolName,
                                color: skill.category.accentColor
                            )
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
