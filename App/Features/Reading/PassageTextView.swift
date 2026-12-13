import FaithModels
import SwiftUI

/// Verses with small numbers in the margin. Plain text, no styling beyond that.
struct PassageTextView: View {
    let verses: [Verse]
    let selected: Int?
    let choose: (Int) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 12) {
            ForEach(verses, id: \.number) { verse in
                Button { choose(verse.number) } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("\(verse.number)")
                            .font(Theme.label())
                            .foregroundStyle(Theme.muted)
                            .frame(minWidth: 22, alignment: .trailing)
                            .accessibilityLabel("Verse \(verse.number)")
                        Text(verse.text)
                            .font(Theme.serif(.title3))
                            .foregroundStyle(selected == verse.number ? Theme.accent : Theme.ink)
                            .lineSpacing(6)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .contentShape(Rectangle())
                    .overlay(alignment: .leading) {
                        if verse.number == selected {
                            Rectangle().fill(Theme.accent).frame(width: 2).offset(x: -6)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("verse-\(verse.number)")
                .accessibilityAddTraits(selected == verse.number ? .isSelected : [])
            }
        }
    }
}
