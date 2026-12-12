import Scripture
import SwiftUI

/// Picks the book Charlie is studying and the chapter to start from.
struct BookPickerView: View {
    let onSave: (_ bookCode: String, _ chapter: Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var bookCode: String
    @State private var chapter: Int

    init(bookCode: String, chapter: Int, onSave: @escaping (_ bookCode: String, _ chapter: Int) -> Void) {
        self.onSave = onSave
        _bookCode = State(initialValue: Canon.book(code: bookCode) == nil ? "GEN" : bookCode)
        _chapter = State(initialValue: max(1, chapter))
    }

    private var book: BibleBook? { Canon.book(code: bookCode) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Book", selection: $bookCode) {
                        bookSection("Old Testament", testament: .old)
                        bookSection("New Testament", testament: .new)
                    }
                    .pickerStyle(.navigationLink)
                    Picker("Start at chapter", selection: $chapter) {
                        ForEach(Array(book?.chapters ?? (1...1)), id: \.self) { number in
                            Text("\(number)").monospacedDigit().tag(number)
                        }
                    }
                    .pickerStyle(.navigationLink)
                } footer: {
                    Text("One chapter each practice day, then on to the next book. "
                        + "If you've already read, answered or responded today, the change starts tomorrow.")
                }
                .paperRow()
            }
            .paperScreen()
            .tint(Theme.accent)
            .navigationTitle("Reading plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(bookCode, chapter)
                        dismiss()
                    }
                }
            }
            .onChange(of: bookCode) {
                chapter = 1
            }
        }
    }

    private func bookSection(_ title: String, testament: Testament) -> some View {
        Section(title) {
            ForEach(Canon.books.filter { $0.testament == testament }) { book in
                Text(book.name).tag(book.code)
            }
        }
    }
}
