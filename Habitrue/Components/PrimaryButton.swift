import SwiftUI

struct PrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    var isDisabled: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if isLoading {
                    ProgressView().tint(AppTheme.onSolid)
                } else {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                }
            }
            .foregroundStyle(AppTheme.onSolid)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppTheme.accent, in: Capsule())
            .opacity(isDisabled ? 0.6 : 1)
        }
        .buttonStyle(DropButtonStyle())
        .disabled(isLoading || isDisabled)
    }
}

#Preview {
    VStack(spacing: 12) {
        PrimaryButton(title: "Login", action: {})
        PrimaryButton(title: "Loading", isLoading: true, action: {})
        PrimaryButton(title: "Disabled", isDisabled: true, action: {})
    }
    .padding()
    .background(AppTheme.appBackground)
}
