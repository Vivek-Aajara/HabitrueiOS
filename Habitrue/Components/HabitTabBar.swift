import SwiftUI
import UIKit

enum AppTab: Int, CaseIterable, Hashable {
    case habits, stats, badges, settings
}

struct HabitTabBar: View {
    @Binding var selected: AppTab
    var onAdd: () -> Void

    @State private var dragX: CGFloat?
    @State private var barWidth: CGFloat = 340

    private let addWidth: CGFloat = 84
    private let pillHeight: CGFloat = 54

    // MARK: - Layout math

    private var slotWidth: CGFloat { max((barWidth - addWidth) / 4, 0) }
    private var hoverTab: AppTab? { dragX.flatMap { tab(at: $0) } }
    private var highlighted: AppTab { hoverTab ?? selected }

    private var pillCenter: CGFloat {
        if let dragX { return min(max(dragX, slotWidth / 2), barWidth - slotWidth / 2) }
        return center(of: selected)
    }

    private func center(of tab: AppTab) -> CGFloat {
        switch tab {
        case .habits: return slotWidth * 0.5
        case .stats: return slotWidth * 1.5
        case .badges: return slotWidth * 2 + addWidth + slotWidth * 0.5
        case .settings: return slotWidth * 2 + addWidth + slotWidth * 1.5
        }
    }

    /// Which tab sits under x. nil means the add slot.
    private func tab(at x: CGFloat) -> AppTab? {
        if x < slotWidth * 2 { return x < slotWidth ? .habits : .stats }
        if x < slotWidth * 2 + addWidth { return nil }
        return x < slotWidth * 3 + addWidth ? .badges : .settings
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: 0) {
            item(.habits, "flame.fill", "Habits")
            item(.stats, "chart.bar.fill", "Stats")
            addButton
            item(.badges, "trophy.fill", "Badges")
            item(.settings, "gearshape.fill", "Settings")
        }
        .onGeometryChange(for: CGFloat.self, of: { $0.size.width }, action: { barWidth = $0 })
        .background(alignment: .leading) { pill }
        .contentShape(Rectangle())
        .simultaneousGesture(dragGesture)
        .onChange(of: hoverTab) { _, new in
            if new != nil { UISelectionFeedbackGenerator().selectionChanged() }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .tabBarGlass()
        .shadow(color: .black.opacity(0.18), radius: 18, y: 8)
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
    }

    // MARK: - Pieces

    // Glass cylinder that slides under the selected tab (or follows the finger).
    private var pill: some View {
        let width = max(slotWidth - 6, 0)
        return CylinderTile(isActive: dragX != nil)
            .frame(width: width, height: pillHeight)
            .scaleEffect(dragX == nil ? 1 : 1.1)
            .offset(x: pillCenter - width / 2)
            .animation(.spring(response: 0.38, dampingFraction: 0.8), value: selected)
            .animation(.interactiveSpring(response: 0.22, dampingFraction: 0.82), value: dragX)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                dragX = value.location.x
            }
            .onEnded { value in
                if let target = tab(at: value.location.x), target != selected {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    selected = target
                }
                withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) { dragX = nil }
            }
    }

    private func item(_ tab: AppTab, _ icon: String, _ title: String) -> some View {
        let isHighlighted = highlighted == tab
        return Button {
            guard selected != tab else { return }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            selected = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .semibold))
                    .symbolEffect(.bounce, value: isHighlighted)
                Text(title)
                    .font(.system(size: 10.5, weight: .semibold))
            }
            .foregroundStyle(isHighlighted ? AppTheme.accent : AppTheme.textSecondary)
            .frame(width: slotWidth, height: pillHeight)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected == tab ? .isSelected : [])
    }

    private var addButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            onAdd()
        } label: {
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.45))
                    .frame(width: 68, height: 68)
                    .blur(radius: 14)

                Circle()
                    .fill(LinearGradient(colors: [AppTheme.accent, AppTheme.accentSecondary],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 68, height: 68)
                    .overlay(
                        Circle().fill(LinearGradient(colors: [.white.opacity(0.35), .clear],
                                                     startPoint: .top, endPoint: .center))
                    )
                    .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1))

                Image(systemName: "plus")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
            }
            .frame(width: addWidth, height: 68)
        }
        .buttonStyle(PressScaleStyle())
        .accessibilityLabel("New habit")
    }
}

// MARK: - Cylinder tile
// Ex. Approach: a Capsule with a vertical light-to-dark gradient (round body), a thin glossy
// highlight along the top (light hitting the tube), and a soft rim so it reads as glass.

private struct CylinderTile: View {
    var isActive: Bool

    var body: some View {
        let a = AppTheme.accent
        ZStack {
            Capsule()
                .fill(LinearGradient(
                    colors: [
                        a.opacity(isActive ? 0.62 : 0.46),
                        a.opacity(isActive ? 0.30 : 0.16),
                        a.opacity(isActive ? 0.50 : 0.32)
                    ],
                    startPoint: .top, endPoint: .bottom))

            // glossy highlight along the top of the tube
            Capsule()
                .fill(LinearGradient(colors: [.white.opacity(0.42), .white.opacity(0.02)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(height: 20)
                .padding(.horizontal, 10)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, 4)

            // soft glow along the bottom edge
            Capsule()
                .fill(AppTheme.accentSecondary.opacity(0.22))
                .frame(height: 8)
                .blur(radius: 5)
                .padding(.horizontal, 14)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 3)

            Capsule()
                .strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.6), .white.opacity(0.05), .white.opacity(0.25)],
                                   startPoint: .top, endPoint: .bottom),
                    lineWidth: 1)
        }
        .shadow(color: a.opacity(isActive ? 0.45 : 0.2), radius: isActive ? 12 : 7, y: 4)
    }
}

// MARK: - Helpers

private struct PressScaleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.88 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

private extension View {
    @ViewBuilder
    func tabBarGlass() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular, in: Capsule())
        } else {
            self
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1))
        }
    }
}

#Preview {
    VStack {
        Spacer()
        HabitTabBar(selected: .constant(.habits), onAdd: {})
    }
    .background(AppTheme.appBackground)
}
