import FaithModels
import PracticeGate
import SwiftData
import SwiftUI

/// One line on today's passage. Checked for length, that it refers to the passage,
/// and that it isn't a repeat of the last 14 days. Never logged.
struct ResponseStepView: View {
    let record: PracticeRecord

    @Environment(\.modelContext) private var context
    @State private var draft = ""
    @State private var reason: String?
    @FocusState private var focused: Bool

    private var accepted: Bool { record.responseAcceptedAt != nil }

    var body: some View {
        Form {
            Section {
                if accepted, let text = record.responseText {
                    Text(text)
                        .font(Theme.serif(.title3))
                        .foregroundStyle(Theme.ink)
                } else {
                    TextField("One line on today's passage", text: $draft)
                        .font(Theme.serif(.title3))
                        .focused($focused)
                        .submitLabel(.done)
                        .onSubmit(check)
                        .onChange(of: draft) { reason = nil }
                }
            } header: {
                Text(record.readReference ?? "Today's passage").sectionLabel()
            } footer: {
                if let reason {
                    Text(reason)
                } else if accepted {
                    Text("Done for today")
                } else {
                    Text("Say what stood out to you, in your own words.")
                }
            }
            .paperRow()

            if !accepted {
                Section {
                    Button("Check response", action: check)
                        .buttonStyle(PrimaryButtonStyle())
                }
                .paperRow()
                .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .paperScreen()
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Response")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { focused = !accepted }
    }

    private func check() {
        let responseContext: ResponseContext
        do {
            responseContext = try ResponseInputs.context(for: record, in: context)
        } catch {
            let unknownDay = error == .unknownDay
            reason = unknownDay ? "Couldn't open today's practice." : "Couldn't load today's passage."
            return
        }
        let verdict = ResponseCheck.verdict(
            draft,
            context: responseContext,
            semanticSimilarity: EmbeddingSimilarity.make()
        )
        reason = verdict.reason
        guard verdict.passed else { return }
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            try record.pass(.response(text: text), at: .now, in: context)
            focused = false
        } catch {
            reason = "Couldn't save your response. It's still here, so try again in a moment."
        }
    }
}
