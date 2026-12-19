import SwiftUI

struct ScreenHeaderBar: View {
    let title: String
    var onBack: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 16) {
            if let onBack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                }
                .buttonStyle(.plain)
            }

            Text(title)
                .font(.system(size: 26, weight: .semibold, design: .serif))
                .foregroundStyle(AppTheme.textPrimary)

            Spacer()
        }
        .padding(.horizontal, AppTheme.padding)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }
}

#Preview {
    ScreenHeaderBar(title: "Title", onBack: {})
}
