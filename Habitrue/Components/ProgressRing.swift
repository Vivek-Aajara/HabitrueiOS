import SwiftUI

struct ProgressRing: View {
    let progress: Double
    let centerText: String
    let caption: String
    var lineWidth: CGFloat = 14

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppTheme.fieldBackground, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(progress, 0), 1)))
                .stroke(
                    LinearGradient(colors: [AppTheme.accent, AppTheme.accentSecondary],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.8), value: progress)
            VStack(spacing: 2) {
                Text(centerText)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text(caption)
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }
}

#Preview {
    ProgressRing(progress: 0.65, centerText: "65%", caption: "WEEKLY")
        .frame(width: 150, height: 150)
        .padding()
}
