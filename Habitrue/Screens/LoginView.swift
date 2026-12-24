import SwiftUI

struct LoginView: View {
    @ObservedObject var viewModel: AuthViewModel
    var onLoginSuccess: () -> Void
    var onSignUpTapped: () -> Void

    var body: some View {
        ScrollView {
            AppGlassEffectContainer(spacing: 24) {
                VStack(spacing: 24) {
                    Spacer(minLength: 40)

                    AlpineLandscape()
                        .frame(width: 84, height: 84)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: AppTheme.accent.opacity(0.18), radius: 18, y: 8)

                    VStack(spacing: 6) {
                        Text("Welcome back")
                            .font(.system(size: 30, weight: .semibold, design: .serif))
                            .foregroundStyle(AppTheme.textPrimary)
                        Text("Sign in to pick up where you left off.")
                            .font(.system(size: 16))
                            .foregroundStyle(AppTheme.textSecondary)
                    }

                    VStack(spacing: 14) {
                        AuthTextField(icon: "envelope.fill", placeholder: "Email Address", text: $viewModel.loginEmail)

                        AuthTextField(
                            icon: "lock.fill",
                            placeholder: "Password",
                            text: $viewModel.loginPassword,
                            isSecure: true,
                            isRevealed: $viewModel.isLoginPasswordRevealed
                        )

                        if let error = viewModel.errorMessage {
                            Text(error)
                                .font(.system(size: 13))
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        
                        if let info = viewModel.infoMessage {
                            Text(info)
                                .font(.system(size: 13))
                                .foregroundStyle(.green)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        PrimaryButton(
                            title: "Sign in",
                            isLoading: viewModel.isLoading && !viewModel.isGoogleLoading,
                            isDisabled: !viewModel.isLoginValid
                        )
                        {
                            viewModel.login(onSuccess: onLoginSuccess)
                        }
                        
                        Button("Forgot password?") {
                            viewModel.sendPasswordReset()
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                        .buttonStyle(.plain)
                    }
                    .padding(20)
                    .appGlassCard()

                    OrDivider()
                    GoogleAccountButton(viewModel: viewModel, onSuccess: onLoginSuccess)

                    DemoButton()

                    Button(action: onSignUpTapped) {
                        (Text("Don't have an account? ")
                            .foregroundStyle(AppTheme.textSecondary)
                         + Text("Sign Up")
                            .foregroundStyle(AppTheme.accent)
                            .fontWeight(.semibold))
                        .font(.system(size: 15))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, AppTheme.padding)
                .padding(.top, 12)
            }
        }
        .disabled(viewModel.isLoading)
        .background(AppTheme.appBackground)
        .scrollDismissesKeyboard(.interactively)
    }
}

#Preview {
    LoginView(viewModel: AuthViewModel(), onLoginSuccess: {}, onSignUpTapped: {})
}
