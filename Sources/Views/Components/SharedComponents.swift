import SwiftUI

struct AvatarCircle: View {
    let initials: String
    let color: Color
    var size: CGFloat = 48

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [color.opacity(0.9), color.opacity(0.65)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(initials)
                .font(.system(size: size * 0.36, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .shadow(color: color.opacity(0.25), radius: 4, y: 2)
        .accessibilityHidden(true)
    }
}

struct SkillPill: View {
    let title: String
    var symbolName: String? = nil
    let color: Color
    var isFilled: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            if let symbolName {
                Image(systemName: symbolName)
                    .font(.caption2.weight(.semibold))
            }
            Text(title)
                .font(.caption.weight(.medium))
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(isFilled ? color : color.opacity(0.12), in: Capsule())
        .foregroundStyle(isFilled ? .white : color)
    }
}

struct MatchRingBadge: View {
    let score: Int
    let isMutual: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.18), lineWidth: 4)
            Circle()
                .trim(from: 0, to: CGFloat(score) / 100.0)
                .stroke(
                    isMutual ? Color.green : Color.indigo,
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            VStack(spacing: -2) {
                Text("\(score)%")
                    .font(.caption2.bold())
                    .monospacedDigit()
                Text(isMutual ? "SWAP" : "FIT")
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 46, height: 46)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(score) percent \(isMutual ? "mutual swap" : "match")")
    }
}

struct CreditPillButton: View {
    let credits: Int

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "sparkles")
                .font(.caption.weight(.bold))
                .foregroundStyle(.orange)
            Text("\(credits)")
                .font(.subheadline.bold())
                .monospacedDigit()
            Text(credits == 1 ? "Credit" : "Credits")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(Color.orange.opacity(0.35), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(credits) Swap Credits available")
    }
}

struct EmptyStateCard: View {
    let symbolName: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbolName)
                .font(.system(size: 38))
                .foregroundStyle(.indigo.opacity(0.8))
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
