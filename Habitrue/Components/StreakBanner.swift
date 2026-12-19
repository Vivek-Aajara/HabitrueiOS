import SwiftUI

struct StreakBanner: View {
    @Environment(\.colorScheme) private var scheme
    let days: Int
    let status: String
    var onStats: () -> Void

    var body: some View {
        Button(action: onStats) {
            VStack(alignment: .leading, spacing: 6) {
                Text("BEST STREAK").font(.caption.bold()).tracking(1.6)
                Text(days == 1 ? "1 day" : "\(days) days")
                    .font(.system(size: 40, weight: .medium, design: .serif))
                    .foregroundStyle(scheme == .dark ? Color.white : AppTheme.plum)
                Label(status, systemImage: "arrow.up.right")
                    .font(.subheadline.weight(.medium))
            }
            .foregroundStyle(scheme == .dark ? AppTheme.almond : AppTheme.velvet)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background {
                AlpineLandscape()
                    .overlay(readabilityGradient)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(AppTheme.divider, lineWidth: 0.7)
            }
        }
        .buttonStyle(DropButtonStyle())
        .accessibilityHint("View statistics")
    }

    private var readabilityGradient: LinearGradient {
        let dark = scheme == .dark
        let tint = dark ? AppTheme.plum : Color(hex: "FFF2DD")
        return LinearGradient(stops: [
            .init(color: tint.opacity(dark ? 0.99 : 0.68), location: 0),
            .init(color: tint.opacity(dark ? 0.94 : 0.58), location: 0.36),
            .init(color: tint.opacity(dark ? 0.16 : 0), location: 0.78)
        ], startPoint: .leading, endPoint: .trailing)
    }
}

struct AlpineLandscape: View {
    var body: some View {
        // Anchor to the right so square crops retain the sun and pine trees.
        Color.clear
            .overlay(alignment: .trailing) {
                Image("Alpine")
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .accessibilityHidden(true)
            .allowsHitTesting(false)
    }
}
