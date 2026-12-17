import SwiftUI

struct SkillConstellationView: View {
    let myInitials: String
    let matches: [SwapMatch]
    let onSelectPeer: (StudentProfile) -> Void

    @State private var selectedMatchId: UUID? = nil

    private var selectedMatch: SwapMatch? {
        matches.first { $0.id == selectedMatchId } ?? matches.first
    }

    var body: some View {
        VStack(spacing: 14) {
            legendBar

            GeometryReader { geo in
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                let maxRadius = min(geo.size.width, geo.size.height) * 0.39
                let innerRadius = maxRadius * 0.62
                let outerRadius = maxRadius

                ZStack {
                    Canvas { context, _ in
                        // Orbit guide rings
                        for radius in [innerRadius, outerRadius] {
                            let rect = CGRect(
                                x: center.x - radius,
                                y: center.y - radius,
                                width: radius * 2,
                                height: radius * 2
                            )
                            context.stroke(
                                Path(ellipseIn: rect),
                                with: .color(.secondary.opacity(0.14)),
                                style: StrokeStyle(lineWidth: 1, dash: [4, 4])
                            )
                        }

                        // Connection edges
                        for (index, match) in matches.enumerated() {
                            let point = nodePosition(
                                index: index,
                                total: matches.count,
                                isMutual: match.isMutualSwap,
                                center: center,
                                innerRadius: innerRadius,
                                outerRadius: outerRadius
                            )

                            var path = Path()
                            path.move(to: center)
                            let midX = (center.x + point.x) / 2
                            let midY = (center.y + point.y) / 2 - 14
                            path.addQuadCurve(to: point, control: CGPoint(x: midX, y: midY))

                            let isSelected = selectedMatch?.id == match.id
                            let edgeColor: Color = match.isMutualSwap ? .green : .indigo
                            context.stroke(
                                path,
                                with: .color(edgeColor.opacity(isSelected ? 0.9 : 0.35)),
                                style: StrokeStyle(
                                    lineWidth: isSelected ? 3.2 : 1.6,
                                    lineCap: .round,
                                    dash: match.isMutualSwap ? [] : [5, 4]
                                )
                            )
                        }
                    }

                    // Center "YOU" node
                    VStack(spacing: 3) {
                        AvatarCircle(initials: myInitials, color: .indigo, size: 54)
                            .overlay(
                                Circle()
                                    .strokeBorder(.white, lineWidth: 2.5)
                            )
                        Text("YOU")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.ultraThinMaterial, in: Capsule())
                    }
                    .position(center)

                    // Peer nodes
                    ForEach(Array(matches.enumerated()), id: \.element.id) { index, match in
                        let point = nodePosition(
                            index: index,
                            total: matches.count,
                            isMutual: match.isMutualSwap,
                            center: center,
                            innerRadius: innerRadius,
                            outerRadius: outerRadius
                        )
                        let isSelected = selectedMatch?.id == match.id

                        Button {
                            withAnimation(.spring(duration: 0.35)) {
                                selectedMatchId = match.id
                            }
                        } label: {
                            VStack(spacing: 3) {
                                AvatarCircle(
                                    initials: match.student.initials,
                                    color: match.student.avatarColor,
                                    size: isSelected ? 48 : 40
                                )
                                .overlay(
                                    Circle()
                                        .strokeBorder(
                                            match.isMutualSwap ? Color.green : Color.indigo,
                                            lineWidth: isSelected ? 3 : 1.5
                                        )
                                )
                                Text(match.student.name.split(separator: " ").first.map(String.init) ?? "")
                                    .font(.caption2.weight(isSelected ? .bold : .medium))
                                    .foregroundStyle(.primary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 1)
                                    .background(.ultraThinMaterial, in: Capsule())
                            }
                        }
                        .buttonStyle(.plain)
                        .scaleEffect(isSelected ? 1.08 : 1.0)
                        .position(point)
                    }
                }
            }
            .frame(height: 360)
            .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Skill Constellation graph with \(matches.filter(\.isMutualSwap).count) mutual swaps and \(matches.filter { !$0.isMutualSwap }.count) credit swaps")
            .padding(.horizontal)

            if let selectedMatch {
                inspectorCard(selectedMatch)
                    .padding(.horizontal)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
    }

    private var legendBar: some View {
        HStack(spacing: 16) {
            HStack(spacing: 6) {
                Circle().fill(.green).frame(width: 9, height: 9)
                Text("Inner Orbit: Mutual 1-for-1 Swap")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 6) {
                Circle().fill(.indigo).frame(width: 9, height: 9)
                Text("Outer: Credit Swap")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
    }

    private func inspectorCard(_ match: SwapMatch) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                AvatarCircle(initials: match.student.initials, color: match.student.avatarColor, size: 46)
                VStack(alignment: .leading, spacing: 2) {
                    Text(match.student.name)
                        .font(.headline)
                    Text("\(match.student.major) • \(match.student.year)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                MatchRingBadge(score: match.matchScore, isMutual: match.isMutualSwap)
            }

            Text(match.matchHeadline)
                .font(.caption.weight(.semibold))
                .foregroundStyle(match.isMutualSwap ? .green : .indigo)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background((match.isMutualSwap ? Color.green : Color.indigo).opacity(0.12), in: Capsule())

            Button {
                onSelectPeer(match.student)
            } label: {
                Label("Open Profile & Propose Swap", systemImage: "arrow.right.circle.fill")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(AppSurface.cardBackground, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func nodePosition(
        index: Int,
        total: Int,
        isMutual: Bool,
        center: CGPoint,
        innerRadius: CGFloat,
        outerRadius: CGFloat
    ) -> CGPoint {
        guard total > 0 else { return center }
        let angle = (Double(index) / Double(total)) * (2.0 * .pi) - (.pi / 2.0)
        let radius = isMutual ? innerRadius : outerRadius
        return CGPoint(
            x: center.x + CGFloat(cos(angle)) * radius,
            y: center.y + CGFloat(sin(angle)) * radius
        )
    }
}
