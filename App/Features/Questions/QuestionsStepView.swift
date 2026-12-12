import FaithModels
import PracticeGate
import SwiftData
import SwiftUI

/// Two questions on today's BSB passage. Wrong answers can be changed and checked again.
struct QuestionsStepView: View {
    let record: PracticeRecord

    @Environment(\.modelContext) private var context
    @State private var questions: [Question] = []
    @State private var answers: [String: Int] = [:]
    /// Questions marked wrong at the last check. Cleared per question when the answer changes,
    /// so trying choices one by one doesn't reveal the answer without checking again.
    @State private var wrongIDs: Set<String> = []
    @State private var reason: String?
    @State private var loadState = LoadState.loading

    private enum LoadState { case loading, ready, failed(String) }

    private var passed: Bool { record.questionsPassedAt != nil }

    var body: some View {
        List {
            Group {
            switch loadState {
            case .loading:
                ProgressView("Preparing today's questions")
            case .failed(let message):
                Text(message).foregroundStyle(Theme.muted)
            case .ready:
                ForEach(Array(questions.enumerated()), id: \.element.id) { offset, question in
                    QuestionSection(
                        number: offset + 1,
                        question: question,
                        reference: record.questionsReference ?? record.readReference,
                        selection: answers[question.id],
                        markWrong: wrongIDs.contains(question.id),
                        locked: passed
                    ) { choice in
                        answers[question.id] = choice
                        wrongIDs.remove(question.id)
                        reason = nil
                    }
                }
                checkSection
            }
            }
            .paperRow()
        }
        .listStyle(.plain)
        .paperScreen()
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Questions")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    @ViewBuilder private var checkSection: some View {
        Section {
            if passed {
                Text("Done for today")
                    .sectionLabel(Theme.accent)
            } else {
                Button("Check answers", action: check)
                    .buttonStyle(PrimaryButtonStyle())
                    .listRowSeparator(.hidden)
            }
        } footer: {
            if let reason { Text(reason).foregroundStyle(Theme.muted) }
        }
    }

    private func load() async {
        do {
            let loaded = try await TodaysQuestions.load(for: record, context: context)
            guard !loaded.isEmpty else {
                loadState = .failed("Couldn't build questions from today's passage.")
                return
            }
            questions = loaded
            if passed {
                answers = Dictionary(uniqueKeysWithValues: loaded.map { ($0.id, $0.correctIndex) })
            }
            loadState = .ready
        } catch {
            let unknownDay = error == .unknownDay
            loadState = .failed(unknownDay ? "Couldn't open today's practice." : "Couldn't load today's passage.")
        }
    }

    private func check() {
        wrongIDs = Set(questions.filter { answers[$0.id] != nil && !AnswerCheck.isCorrect($0, choice: answers[$0.id]) }.map(\.id))
        let verdict = AnswerCheck.verdict(questions: questions, answers: answers)
        reason = verdict.reason
        guard verdict.passed else { return }
        do {
            try record.pass(.questions, at: .now, in: context)
        } catch {
            reason = "Couldn't save that. Your answers are still here, so try again in a moment."
        }
    }
}

private struct QuestionSection: View {
    let number: Int
    let question: Question
    let reference: String?
    let selection: Int?
    let markWrong: Bool
    let locked: Bool
    let choose: (Int) -> Void

    var body: some View {
        Section {
            Text(question.prompt)
                .font(Theme.serif(.title3))
                .foregroundStyle(Theme.ink)
                .padding(.vertical, 6)
            ForEach(question.choices.indices, id: \.self) { index in
                Button { choose(index) } label: {
                    HStack {
                        Text(question.choices[index])
                            .foregroundStyle(selection == index ? Theme.accent : Theme.ink)
                        Spacer()
                        if selection == index {
                            Image(systemName: "checkmark")
                                .foregroundStyle(Theme.accent)
                                .accessibilityLabel("Selected")
                        }
                    }
                }
                .disabled(locked)
            }
            if markWrong {
                Text("Not quite. Have another look at the passage.")
                    .font(.footnote)
                    .foregroundStyle(Theme.accent)
            }
        } header: {
            Text(header).sectionLabel()
        } footer: {
            if question.source == .generated {
                Text("Generated from the BSB").foregroundStyle(Theme.muted)
            }
        }
    }

    private var header: String {
        let kind = question.source == .cloze ? "Fill in the blank" : "Question \(number)"
        guard let verse = question.verseNumber, let reference else { return kind }
        return "\(kind) · \(reference):\(verse)"
    }
}
