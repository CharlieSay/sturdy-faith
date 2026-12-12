import Study
import SwiftUI

/// Two recall questions from Charlie's own past notes. Skippable; answers aren't stored.
/// With no usable notes it hands straight on to the timer.
struct RecallStepView: View {
    let notes: [StudyNote]
    let rotation: Int
    let onDone: () -> Void

    @State private var questions: [RecallQuestion]?
    @State private var index = 0
    @State private var answer = ""
    @State private var revealed = false

    var body: some View {
        Group {
            if let questions, questions.indices.contains(index) {
                questionView(questions[index], number: index + 1, of: questions.count)
            } else {
                ProgressView("Getting recall questions ready")
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Skip", action: onDone)
            }
        }
        .task { await load() }
    }

    private func questionView(_ question: RecallQuestion, number: Int, of total: Int) -> some View {
        List {
            Group {
            Section {
                Text(question.prompt).font(Theme.serif(.title3)).foregroundStyle(Theme.ink)
                TextField("Your answer", text: $answer, axis: .vertical)
                    .lineLimit(2...6)
            } header: {
                Text("Recall \(number) of \(total)").sectionLabel()
            } footer: {
                Text(question.source == .generated ? "Written on this phone from your notes." : "From your past notes.")
            }
            if revealed {
                Section("What you wrote") {
                    ForEach(question.reveal, id: \.label) { field in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(field.label).sectionLabel()
                            Text(field.text).font(Theme.serif(.body)).foregroundStyle(Theme.ink)
                        }
                    }
                }
            }
            Section {
                if revealed {
                    Button(number == total ? "Start the timer" : "Next question") { advance() }
                        .buttonStyle(PrimaryButtonStyle())
                } else {
                    Button("Show my note") { revealed = true }
                        .buttonStyle(PrimaryButtonStyle())
                }
            }
            .listRowSeparator(.hidden)
            }
            .paperRow()
        }
        .listStyle(.plain)
    }

    private func load() async {
        guard questions == nil else { return }
        let loaded = await RecallQuestionSource.questions(notes: notes, rotation: rotation)
        // Skipped while loading: the view is gone and the timer may already be running.
        guard !Task.isCancelled else { return }
        if loaded.isEmpty {
            onDone()
        } else {
            questions = loaded
        }
    }

    private func advance() {
        answer = ""
        revealed = false
        if index + 1 < (questions?.count ?? 0) {
            index += 1
        } else {
            onDone()
        }
    }
}
