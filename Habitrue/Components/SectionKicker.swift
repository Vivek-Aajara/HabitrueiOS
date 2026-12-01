import SwiftUI

// Small uppercase label used above cards on Stats, Badges and Home.
struct SectionKicker: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.system(size: 12, weight: .bold))
            .tracking(1)
            .foregroundStyle(AppTheme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    SectionKicker(title: "WEEKLY COMPLETION").padding()
}
