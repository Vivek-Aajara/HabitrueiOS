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

    private let addWidth: CGFloat = 60
    private let restHeight: CGFloat = 54
    private let touchedHeight: CGFloat = 76
    private let itemHeight: CGFloat = 54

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
        .simultaneousGesture(touchGesture)
        .onChange(of: hoverTab) { _, new in
            if new != nil { UISelectionFeedbackGenerator().selectionChanged() }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(AppTheme.cardLight, in: Capsule())
        .overlay(Capsule().strokeBorder(AppTheme.divider, lineWidth: 1))
        .shadow(color: .black.opacity(0.09), radius: 12, y: 8)
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
    }

    // MARK: - Pieces

    private var pill: some View {
        let isTouched = dragX != nil
        let width = max(slotWidth + (isTouched ? 10 : -4), 0)
        let height = isTouched ? touchedHeight : restHeight
        return DropTile(isActive: isTouched)
            .frame(width: width, height: height)
            .offset(x: pillCenter - width / 2)
            .animation(.spring(response: 0.38, dampingFraction: 0.8), value: selected)
            .animation(.spring(response: 0.3, dampingFraction: 0.72), value: isTouched)
            .animation(.interactiveSpring(response: 0.22, dampingFraction: 0.82), value: dragX)
    }

    private var touchGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard tab(at: value.startLocation.x) != nil else { return }
                dragX = value.location.x
            }
            .onEnded { value in
                guard tab(at: value.startLocation.x) != nil else { return }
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
            selected = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .semibold))
                    .symbolEffect(.bounce, value: isHighlighted)
                Text(title)
                    .font(.system(size: 10.5, weight: isHighlighted ? .bold : .semibold))
            }
            .foregroundStyle(isHighlighted ? AppTheme.textPrimary : AppTheme.textSecondary)
            .shadow(color: isHighlighted ? AppTheme.accent.opacity(0.08) : .clear, radius: 4, y: 1)
            .scaleEffect(isHighlighted ? 1.08 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHighlighted)
            .frame(width: slotWidth, height: itemHeight)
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
                Circle().fill(AppTheme.accent).frame(width: 50, height: 50)
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(AppTheme.onSolid)
            }
            .frame(width: addWidth, height: 54)
        }
        .buttonStyle(PressScaleStyle())
        .accessibilityLabel("New habit")
    }
}

private struct DropTile: View {
    var isActive: Bool
    var body: some View {
        Capsule().fill(AppTheme.accent.opacity(isActive ? 0.18 : 0.09))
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

#Preview {
    VStack {
        Spacer()
        HabitTabBar(selected: .constant(.habits), onAdd: {})
    }
    .background(AppTheme.appBackground)
}
