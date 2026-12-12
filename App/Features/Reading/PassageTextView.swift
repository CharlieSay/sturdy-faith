import FaithModels
import SwiftUI

/// Verses with small numbers in the margin. Plain text, no styling beyond that.
struct PassageTextView: View {
    let verses: [Verse]

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 12) {
            ForEach(verses, id: \.number) { verse in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text("\(verse.number)")
                        .font(Theme.label())
                        .foregroundStyle(Theme.muted)
                        .frame(minWidth: 22, alignment: .trailing)
                        .accessibilityLabel("Verse \(verse.number)")
                    Text(verse.text)
                        .font(Theme.serif(.title3))
                        .foregroundStyle(Theme.ink)
                        .lineSpacing(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .textSelection(.enabled)
    }
}
