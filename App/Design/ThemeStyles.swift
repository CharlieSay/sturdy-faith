import SwiftUI

/// The one filled button a screen may have: accent fill, paper text, small radius.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(Theme.paper)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                Theme.accent.opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4),
                in: RoundedRectangle(cornerRadius: 4)
            )
    }
}

/// A secondary action: ink text inside a hairline outline.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body)
            .foregroundStyle(Theme.ink.opacity(configuration.isPressed ? 0.6 : 1))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Theme.rule, lineWidth: Theme.hairline))
            .contentShape(Rectangle())
    }
}

extension View {
    /// Paper behind the whole screen, including lists, forms and the navigation bar.
    func paperScreen() -> some View {
        scrollContentBackground(.hidden)
            .background(Theme.paper.ignoresSafeArea())
            .toolbarBackground(Theme.paper, for: .navigationBar)
    }

    /// List rows that sit straight on the paper, separated by hairlines.
    func paperRow() -> some View {
        listRowBackground(Theme.paper)
            .listRowSeparatorTint(Theme.rule)
    }

    /// Small monospaced capitals for dates, counts and section labels.
    func sectionLabel(_ color: Color = Theme.muted) -> some View {
        font(Theme.label())
            .tracking(1.5)
            .textCase(.uppercase)
            .foregroundStyle(color)
    }
}
