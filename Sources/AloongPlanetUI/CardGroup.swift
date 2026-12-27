import SwiftUI

/// A group of rows on one card, with a name over it and a note under it if it has them.
///
///     VStack(spacing: CardGroupMetrics.spacing) {
///         CardGroup("Notes", note: "They are kept on this phone too.") {
///             ValueRow("Last synced", value: "09:12")
///             ActionRow("Sync now") { … }
///         }
///     }
///     .padding(.horizontal, CardGroupMetrics.margin)
///     .background(.groupedPage)
///
/// The lines between the rows are part of the rows: each draws one over its upper edge, and the card cuts off the first.
public struct CardGroup<Rows: View>: View {
    private let name: LocalizedStringKey?
    private let note: LocalizedStringKey?
    private let rows: Rows

    public init(_ name: LocalizedStringKey? = nil, note: LocalizedStringKey? = nil, @ViewBuilder rows: () -> Rows) {
        self.name = name
        self.note = note
        self.rows = rows()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let name {
                Text(name).textSize(.subheadline, .semibold).foregroundStyle(.inkSecondary)
                    .padding(.horizontal, 16).padding(.vertical, 8)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: 0) { rows }
                .frame(maxWidth: .infinity)
                .background(.card)
                .clipShape(RoundedRectangle(cornerRadius: CardGroupMetrics.corner, style: .continuous))
            if let note {
                Text(note).textSize(.footnote).foregroundStyle(.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 16).padding(.top, 10)
            }
        }
    }
}

/// How groups stand on a screen, as in the iPhone's own Settings.
public enum CardGroupMetrics {
    /// Between two groups.
    public static let spacing: CGFloat = 22
    /// From a group to the edge of the screen.
    public static let margin: CGFloat = 16
    /// The corners of a card.
    public static let corner: CGFloat = 26
}
