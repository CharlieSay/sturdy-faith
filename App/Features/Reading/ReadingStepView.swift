import FaithModels
import Scripture
import SwiftData
import SwiftUI

/// Today's chapter, NIV UK when it can be had, the BSB otherwise. "Done reading" marks the step.
struct ReadingStepView: View {
    let record: PracticeRecord

    @Environment(\.modelContext) private var context
    @State private var content: ReadingContent?
    @State private var loadFailed = false
    @State private var showBSB = false
    @State private var choosingBook = false
    @State private var saveFailed = false
    @State private var reloadToken = 0

    var body: some View {
        Group {
            if let content {
                reader(content)
            } else if loadFailed {
                ContentUnavailableView("Couldn't open today's chapter", systemImage: "book.closed")
            } else {
                ProgressView("Opening today's chapter")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .paperScreen()
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle("Read")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Change book") { choosingBook = true }
                    .disabled(content == nil)
            }
        }
        .sheet(isPresented: $choosingBook) {
            if let content {
                BookPickerView(bookCode: content.next.bookCode, chapter: content.next.chapter, onSave: choose)
            }
        }
        .alert("Couldn't save that", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Nothing was changed. Try again.")
        }
        .task(id: reloadToken) { await load() }
    }

    private func reader(_ content: ReadingContent) -> some View {
        let passage = showBSB ? content.bsb : (content.niv?.passage ?? content.bsb)
        let attribution = passage.translation == .nivUK ? (content.niv?.attribution ?? "") : BSB.attribution
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header(content, translation: passage.translation)
                PassageTextView(verses: passage.verses)
                Hairline()
                footer(content, attribution: attribution, translation: passage.translation)
                doneSection
            }
            .padding(.horizontal, Theme.margin)
            .padding(.vertical, 20)
        }
    }

    private func header(_ content: ReadingContent, translation: Translation) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(content.reference.description)
                .font(Theme.serif(.largeTitle, weight: .semibold))
                .foregroundStyle(Theme.ink)
            if content.niv != nil {
                Picker("Translation", selection: $showBSB) {
                    Text("NIV UK").tag(false)
                    Text("BSB").tag(true)
                }
                .pickerStyle(.segmented)
            } else {
                Text(translation.label)
                    .sectionLabel()
            }
        }
    }

    private func footer(_ content: ReadingContent, attribution: String, translation: Translation) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(attribution)
            if translation == .nivUK {
                Text("Today's questions are drawn from the BSB text of this chapter.")
            }
            if !content.planChosen {
                Text("Starting at Genesis until you choose your book.")
            }
        }
        .font(.footnote)
        .foregroundStyle(Theme.muted)
    }

    @ViewBuilder private var doneSection: some View {
        if let readAt = record.readAt {
            Text("Read at \(readAt.formatted(date: .omitted, time: .shortened))")
                .sectionLabel(Theme.accent)
        } else {
            Button("Done reading", action: markRead)
                .buttonStyle(PrimaryButtonStyle())
        }
    }

    // MARK: - Actions

    private func load() async {
        do {
            let plan = try ReadingPlanRecord.current(in: context)
            let reference = try TodaysPassage.reference(for: day, context: context)
            let bsb = try BSB.chapter(reference)
            let niv = await NIVLoader.load(reference, context: context)
            content = ReadingContent(
                reference: reference,
                bsb: bsb,
                niv: niv,
                next: plan.state.next,
                planChosen: plan.chosenAt != nil
            )
            loadFailed = false
        } catch {
            loadFailed = content == nil
        }
    }

    private func markRead() {
        do {
            try ReadingProgress.markRead(record, day: day, context: context, now: Date())
        } catch {
            context.rollback()
            saveFailed = true
        }
    }

    private func choose(bookCode: String, chapter: Int) {
        do {
            try ReadingProgress.choose(
                bookCode: bookCode, chapter: chapter, for: record, day: day, context: context, now: Date()
            )
            showBSB = false
            reloadToken += 1
        } catch {
            context.rollback()
            saveFailed = true
        }
    }

    /// The practice day this record belongs to, from its "yyyy-MM-dd" id.
    private var day: PracticeDay {
        RecordDay.parse(record.dayID) ?? PracticeClock.today()
    }
}

/// What the reading screen shows for one practice day.
private struct ReadingContent {
    let reference: PassageReference
    /// Always loaded: the offline fallback and the questions' source.
    let bsb: Passage
    /// Display only. Never passed to any model.
    let niv: NIVChapter?
    /// Where the plan goes next, to seed the book picker.
    let next: ReadingPosition
    let planChosen: Bool
}

private extension Translation {
    var label: String {
        switch self {
        case .bsb: "Berean Standard Bible"
        case .nivUK: "NIV UK"
        }
    }
}
