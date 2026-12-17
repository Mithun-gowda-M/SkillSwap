import SwiftUI
import Charts

struct ImpactDashboardView: View {
    @Environment(SkillSwapStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                savingsHeroCard
                categoryChartCard
                rippleChainCard
                badgesCard
            }
            .padding()
        }
        .background(AppSurface.groupedBackground)
        .navigationTitle("Impact & Ripple")
        .inlineNavigationTitle()
    }

    private var savingsHeroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Community Education Impact", systemImage: "chart.line.uptrend.xyaxis")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.9))

            HStack(alignment: .firstTextBaseline) {
                Text("$\(store.estimatedMoneySaved)")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("saved in paid courses")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }

            Text("Across \(store.hoursExchanged) peer-led hours and \(store.rippleChain.count) pay-it-forward links on campus.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.88))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [.indigo, .teal],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    private var categoryChartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hours Exchanged by Discipline")
                .font(.headline)

            Chart(store.categoryImpactStats) { stat in
                BarMark(
                    x: .value("Category", stat.category.rawValue),
                    y: .value("Hours", stat.hours)
                )
                .foregroundStyle(stat.category.accentColor.gradient)
                .cornerRadius(6)
                .annotation(position: .top) {
                    Text("\(stat.hours)h")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                }
            }
            .frame(height: 190)
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .accessibilityLabel("Bar chart of hours exchanged by discipline")
        }
        .padding(16)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var rippleChainCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Pay-It-Forward Ripple Chain", systemImage: "waveform.path.ecg")
                    .font(.headline)
                Spacer()
                Text("\(store.rippleChain.count) hops")
                    .font(.caption.bold())
                    .foregroundStyle(.teal)
            }

            Text("Every skill you share unlocks another student's curiosity—creating a zero-cost ripple across majors.")
                .font(.caption)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(store.rippleChain.enumerated()), id: \.element.id) { index, link in
                    HStack(alignment: .top, spacing: 12) {
                        VStack(spacing: 0) {
                            Circle()
                                .fill(link.category.accentColor)
                                .frame(width: 12, height: 12)
                                .padding(.top, 4)
                            if index < store.rippleChain.count - 1 {
                                Rectangle()
                                    .fill(Color.secondary.opacity(0.25))
                                    .frame(width: 2, height: 34)
                            }
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(link.fromName) → \(link.toName)")
                                .font(.subheadline.bold())
                            Text("Shared \(link.skillName) • \(link.stepLabel)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.bottom, index < store.rippleChain.count - 1 ? 12 : 0)

                        Spacer()
                    }
                }
            }
        }
        .padding(16)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var badgesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SkillSwap Milestones")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(store.achievementBadges) { badge in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: badge.symbolName)
                                .font(.title2)
                                .foregroundStyle(badge.isUnlocked ? badge.color : .secondary)
                            Spacer()
                            Text("\(min(badge.progress, badge.target))/\(badge.target)")
                                .font(.caption2.bold())
                                .foregroundStyle(badge.isUnlocked ? badge.color : .secondary)
                        }
                        Text(badge.title)
                            .font(.subheadline.bold())
                        Text(badge.subtitle)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                        ProgressView(
                            value: Double(min(badge.progress, badge.target)),
                            total: Double(badge.target)
                        )
                        .tint(badge.color)
                    }
                    .padding(12)
                    .background(AppSurface.subtleBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .opacity(badge.isUnlocked ? 1.0 : 0.78)
                }
            }
        }
        .padding(16)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
