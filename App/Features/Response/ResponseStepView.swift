import FaithModels
import Scripture
import SwiftData
import SwiftUI

struct ResponseStepView: View {
    let record: PracticeRecord
    let day: PracticeDay
    let passage: Passage

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft = ""
    @State private var reason: String?
    @FocusState private var focused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(record.passageLabel ?? passage.reference.description).sectionLabel()
                if let verse = passage.verses.first(where: { $0.number == record.verseNumber }) {
                    Text(verse.text).font(Theme.serif(.title3).italic()).lineSpacing(5)
                    Text(passage.translation == .bsb ? "BSB" : "NIV UK").sectionLabel()
                }
                Hairline()
                Text("What will you do today?").font(Theme.serif(.title2, weight: .semibold))
                TextField("One thing I’ll do…", text: $draft, axis: .vertical)
                    .font(Theme.serif(.title3))
                    .focused($focused)
                    .onChange(of: draft) { reason = nil }
                if let reason { Text(reason).foregroundStyle(Theme.accent) }
                Button("Save response", action: save)
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.margin)
        }
        .paperScreen()
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Respond")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { focused = true }
    }

    private func save() {
        guard record.responseAcceptedAt == nil else { return }
        let start = day.adding(days: -14, in: PracticeClock.timeZone).id
        let end = day.id
        let history = FetchDescriptor<PracticeRecord>(predicate: #Predicate {
            $0.dayID >= start && $0.dayID < end
        })
        do {
            let recent = try context.fetch(history).compactMap(\.responseText)
            let line = draft.trimmingCharacters(in: .whitespacesAndNewlines)
            reason = Response.problem(line, in: passage, recent: recent)
            guard reason == nil else { return }
            let now = Date.now
            record.responseText = line
            record.responseAcceptedAt = now
            try record.save(at: now, in: context)
            dismiss()
        } catch {
            reason = "Couldn’t save your response. Try again."
        }
    }
}
