import SwiftData
import SwiftUI

/// The prayer list: add what you're praying for, mark it answered, look back at answered ones.
/// Shown as a sheet so the prayer timer underneath keeps running.
struct PrayerListView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<PrayerItem> { $0.answeredAt == nil }, sort: \PrayerItem.createdAt)
    private var open: [PrayerItem]
    @Query(filter: #Predicate<PrayerItem> { $0.answeredAt != nil }, sort: \PrayerItem.answeredAt, order: .reverse)
    private var answered: [PrayerItem]

    @State private var draft = ""
    @State private var saveFailed = false
    @FocusState private var draftFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    addRow
                    ForEach(open) { item in
                        Text(item.text)
                            .font(Theme.serif(.body))
                            .foregroundStyle(Theme.ink)
                            .swipeActions(edge: .leading) {
                                Button("Answered") { change { item.answeredAt = .now } }
                                    .tint(Theme.accent)
                            }
                            .swipeActions(edge: .trailing) { removeButton(item) }
                    }
                } footer: {
                    Text(saveFailed ? "Couldn't save that. Try again." : "Swipe right when a prayer is answered.")
                        .font(.footnote)
                        .foregroundStyle(saveFailed ? Theme.accent : Theme.muted)
                        .padding(.top, 4)
                }
                .paperRow()

                if !answered.isEmpty {
                    Section {
                        ForEach(answered) { item in
                            AnsweredRow(item: item)
                                .swipeActions(edge: .leading) {
                                    Button("Reopen") { change { item.answeredAt = nil } }
                                        .tint(Theme.muted)
                                }
                                .swipeActions(edge: .trailing) { removeButton(item) }
                        }
                    } header: {
                        Text("Answered").sectionLabel()
                    }
                    .paperRow()
                }
            }
            .listStyle(.plain)
            .listSectionSeparator(.hidden, edges: .bottom)
            .paperScreen()
            .navigationTitle("Prayer list")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(Theme.accent)
    }

    private var addRow: some View {
        TextField("Add a prayer", text: $draft, axis: .vertical)
            .font(Theme.serif(.body))
            .focused($draftFocused)
            .submitLabel(.done)
            .onSubmit(add)
    }

    private func removeButton(_ item: PrayerItem) -> some View {
        Button("Remove") { change { context.delete(item) } }
            .tint(Theme.muted)
    }

    private func add() {
        guard let text = PrayerItem.cleaned(draft) else { return }
        change { context.insert(PrayerItem(text: text, createdAt: .now)) }
        if !saveFailed { draft = "" }
        draftFocused = true
    }

    /// Applies one edit and saves it. On failure the edit is undone and a message shows.
    private func change(_ edit: () -> Void) {
        edit()
        do {
            try context.save()
            saveFailed = false
        } catch {
            context.rollback()
            saveFailed = true
        }
    }
}

private struct AnsweredRow: View {
    let item: PrayerItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.text)
                .font(Theme.serif(.body))
                .foregroundStyle(Theme.muted)
            if let answeredAt = item.answeredAt {
                Text(answeredAt.formatted(.dateTime.day().month(.abbreviated).year()).uppercased())
                    .font(Theme.label())
                    .tracking(1.5)
                    .foregroundStyle(Theme.accent)
            }
        }
    }
}

/// The open prayers, read-only, for the Pray screen. Scrolls when the list is long.
struct PrayerListGlance: View {
    @Query(filter: #Predicate<PrayerItem> { $0.answeredAt == nil }, sort: \PrayerItem.createdAt)
    private var open: [PrayerItem]

    var body: some View {
        if open.isEmpty {
            Text("Your prayer list is empty. Tap List to add to it.")
                .font(.footnote)
                .foregroundStyle(Theme.muted)
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(open) { item in
                        Text(item.text)
                            .font(Theme.serif(.body))
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 10)
                        Hairline()
                    }
                }
            }
            .frame(maxHeight: 220)
        }
    }
}
