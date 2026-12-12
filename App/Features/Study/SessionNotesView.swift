import SwiftUI

/// The four prompts after a session. Saved on this phone only.
struct SessionNotesView: View {
    let lessonNumber: Int?
    let onSave: (SessionAnswers, _ tickLesson: Bool) -> Void

    @State private var answers = SessionAnswers()
    @State private var tickLesson = false

    var body: some View {
        List {
            Group {
            prompt("Main claim", text: $answers.mainClaim)
            prompt("Supporting Scripture", text: $answers.supportingScripture)
            prompt("What I still question", text: $answers.stillQuestion)
            prompt("What I'll apply", text: $answers.willApply)
            if let lessonNumber {
                Section {
                    Toggle("Tick lesson \(lessonNumber) as done", isOn: $tickLesson)
                }
            }
            }
            .paperRow()
        }
        .listStyle(.plain)
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { onSave(answers, tickLesson) }
                    .disabled(isBlank)
            }
        }
    }

    private var isBlank: Bool {
        [answers.mainClaim, answers.supportingScripture, answers.stillQuestion, answers.willApply]
            .allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private func prompt(_ title: String, text: Binding<String>) -> some View {
        Section {
            TextField(title, text: text, axis: .vertical)
                .font(Theme.serif(.body))
                .lineLimit(2...8)
        } header: {
            Text(title).sectionLabel()
        }
    }
}
