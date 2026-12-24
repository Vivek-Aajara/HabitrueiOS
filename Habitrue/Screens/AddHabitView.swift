import SwiftUI

struct AddHabitView: View {
    @StateObject private var viewModel = AddHabitViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showSaveError = false
    var demoPlaces: [LocationAnchor]? = nil
    var onSave: (Habit) -> Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                AppGlassEffectContainer(spacing: 18) {
                    VStack(alignment: .leading, spacing: 18) {
                        HabitPreviewCard(
                            emoji: viewModel.icon,
                            title: viewModel.name,
                            subtitle: previewSubtitle,
                            color: viewModel.color
                        )
                        formCard {
                            FormSectionLabel(title: "HABIT TITLE")
                            AuthTextField(icon: "pencil", placeholder: "e.g. Morning run", text: $viewModel.name)
                        }
                        formCard {
                            FormSectionLabel(title: "ICON")
                            IconPickerGrid(selection: $viewModel.icon)
                        }
                        formCard {
                            FormSectionLabel(title: "COLOR THEME")
                            ColorPickerRow(selection: $viewModel.color)
                                .padding(.vertical, 4)
                        }
                        formCard {
                            FormSectionLabel(title: "FREQUENCY")
                            FrequencyPicker(selection: $viewModel.frequency)
                        }
                        formCard {
                            FormSectionLabel(title: "WHY IT MATTERS")
                            HabitNoteEditor(text: $viewModel.note)
                        }
                        LocationFieldRow(anchor: $viewModel.locationAnchor, demoPlaces: demoPlaces)
                    }
                    .padding(AppTheme.padding)
                }
            }
            .background(AppTheme.appBackground)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Couldn’t save the habit", isPresented: $showSaveError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your details are still here. Check device storage and try again.")
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppTheme.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if onSave(viewModel.buildHabit()) {
                            dismiss()
                        } else {
                            showSaveError = true
                        }
                    }
                    .disabled(!viewModel.isValid)
                    .foregroundStyle(viewModel.isValid ? AppTheme.accent : AppTheme.textSecondary)
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private var previewSubtitle: String {
        let note = viewModel.note.trimmingCharacters(in: .whitespacesAndNewlines)
        return note.isEmpty ? viewModel.frequency.label : "\(viewModel.frequency.label) · \(note)"
    }

    private func formCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            content()
        }
        .padding(14)
        .appGlassCard(cornerRadius: 18)
    }
}

private struct HabitNoteEditor: View {
    @Binding var text: String

    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text("Why does this habit matter today?")
                    .font(.system(size: 16))
                    .foregroundStyle(AppTheme.textSecondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
            }

            TextEditor(text: $text)
                .font(.system(size: 16))
                .foregroundStyle(AppTheme.textPrimary)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 104)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
        }
        .appGlassControl(cornerRadius: 14, tint: AppTheme.fieldBackground, isInteractive: false)
    }
}

#Preview {
    AddHabitView(onSave: { _ in true })
}
