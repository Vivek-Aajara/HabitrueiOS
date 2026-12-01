import SwiftUI

// Compact streak card for Home: flame badge, big day count, status line, "Stats" shortcut.
struct StreakBanner: View {
    let days: Int
    let status: String
    var onStats: () -> Void = {}

    var body: some View {
        HStack(spacing: 16) {
            Text("🔥")
                .font(.system(size: 30))
                .frame(width: 62, height: 62)
                .background(.white.opacity(0.2), in: RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(days)")
                        .font(.system(size: 38, weight: .bold))
                    Text("day streak")
                        .font(.system(size: 15, weight: .semibold))
                        .opacity(0.9)
                }
                Text(status)
                    .font(.system(size: 13, weight: .medium))
                    .opacity(0.85)
            }
            .foregroundStyle(.white)

            Spacer(minLength: 0)

            Button(action: onStats) {
                HStack(spacing: 2) {
                    Text("Stats")
                    Image(systemName: "chevron.right").font(.system(size: 10, weight: .bold))
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.white.opacity(0.22), in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(AppTheme.padding)
        .appGlassCard(gradient: LinearGradient(
            colors: [AppTheme.accent, AppTheme.accentSecondary],
            startPoint: .topLeading, endPoint: .bottomTrailing
        ))
    }
}

#Preview {
    StreakBanner(days: 12, status: "2 left today").padding()
}
