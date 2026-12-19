import SwiftUI

struct DropSurface<S: InsettableShape>: View {
    let shape: S
    var tint: Color = AppTheme.accent
    var showsStreak: Bool = false

    var body: some View {
        shape.fill(AppTheme.cardLight)
            .overlay(shape.fill(tint.opacity(showsStreak ? 0.16 : 0.08)))
            .overlay(shape.strokeBorder(tint.opacity(0.2), lineWidth: 1))
    }
}

extension View {
    func dropGlass<S: InsettableShape>(_ shape: S,
                                       tint: Color = AppTheme.accent,
                                       showsStreak: Bool = false) -> some View {
        background { DropSurface(shape: shape, tint: tint, showsStreak: showsStreak) }
    }
}

// Press feedback shared by all drop buttons.
struct DropButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .brightness(configuration.isPressed ? 0.06 : 0)
            .animation(.spring(response: 0.25, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

#Preview {
    VStack(spacing: 16) {
        Text("Log in")
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .dropGlass(RoundedRectangle(cornerRadius: 18, style: .continuous))
        Text("Profile")
            .foregroundStyle(.white)
            .padding(.horizontal, 20).padding(.vertical, 10)
            .dropGlass(Capsule())
    }
    .padding()
    .background(AppTheme.appBackground)
}
