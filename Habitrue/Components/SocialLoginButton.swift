import SwiftUI

struct GoogleAccountButton: View {
    @ObservedObject var viewModel: AuthViewModel
    let onSuccess: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.loginWithGoogle(onSuccess: onSuccess)
            } label: {
                GoogleAccountLabel(isSigningIn: viewModel.isGoogleLoading)
            }
            .buttonStyle(GooglePressStyle())
            .disabled(viewModel.isLoading)
            .accessibilityIdentifier("googleSignIn")

            if let message = viewModel.googleError {
                Text(message)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(AppTheme.danger)
                    .multilineTextAlignment(.center)
            }
        }
        // Align the capsule with the email action inside the auth card.
        .padding(.horizontal, 20)
    }
}

private struct GoogleAccountLabel: View {
    @Environment(\.colorScheme) private var scheme
    let isSigningIn: Bool

    private var surface: LinearGradient {
        LinearGradient(
            colors: scheme == .dark
                ? [AppTheme.almond, AppTheme.accent]
                : [Color(hex: "673848"), AppTheme.plum],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    var body: some View {
        Text(isSigningIn ? "Signing in…" : "Continue with Google")
            .font(.callout.weight(.semibold))
            .foregroundStyle(scheme == .dark ? AppTheme.carbon : AppTheme.cardLight)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 54)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 54)
            .overlay(alignment: .leading) {
                Circle()
                    .fill(.white)
                    .frame(width: 36, height: 36)
                    .overlay {
                        if isSigningIn {
                            ProgressView()
                                .controlSize(.small)
                                .tint(AppTheme.plum)
                        } else {
                            // Original 1x, 2x and 3x marks from GoogleSignIn-iOS 10.1.0.
                            Image("GoogleMark").renderingMode(.original)
                        }
                    }
                    .padding(.leading, 9)
                    .accessibilityHidden(true)
            }
            .background(surface, in: Capsule())
            .overlay {
                Capsule().strokeBorder(.white.opacity(0.21), lineWidth: 1)
            }
            .contentShape(Capsule())
            .shadow(color: AppTheme.carbon.opacity(scheme == .dark ? 0.22 : 0.12),
                    radius: 7, y: 4)
    }
}

private struct GooglePressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .brightness(configuration.isPressed ? -0.05 : 0)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

#Preview("Google • Light") {
    GoogleAccountButton(viewModel: AuthViewModel(), onSuccess: {})
        .padding(.horizontal, AppTheme.padding)
        .background(AppTheme.appBackground)
        .preferredColorScheme(.light)
}

#Preview("Google • Dark") {
    GoogleAccountButton(viewModel: AuthViewModel(), onSuccess: {})
        .padding(.horizontal, AppTheme.padding)
        .background(AppTheme.appBackground)
        .preferredColorScheme(.dark)
}
