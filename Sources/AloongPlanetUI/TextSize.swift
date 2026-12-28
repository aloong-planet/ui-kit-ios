import SwiftUI

/// The text sizes the kit's parts are set in. Each is one of the system's text styles, so it grows with the size the
/// person reads at, on lines as far apart as the design has them. The system sets the lines of these sizes closer.
enum TextSize {
    case body, subheadline, footnote

    var font: Font {
        switch self {
        case .body: .body
        case .subheadline: .subheadline
        case .footnote: .footnote
        }
    }

    fileprivate var style: UIFont.TextStyle {
        switch self {
        case .body: .body
        case .subheadline: .subheadline
        case .footnote: .footnote
        }
    }

    /// From one line to the next at the default size, on which 17, 15 and 13 points stand.
    fileprivate var lineHeight: CGFloat {
        switch self {
        case .body: 22
        case .subheadline: 20
        case .footnote: 18
        }
    }
}

private struct SizedText: ViewModifier {
    let size: TextSize
    let weight: Font.Weight
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(dynamicTypeSize))
        let wanted = UIFontMetrics(forTextStyle: size.style).scaledValue(for: size.lineHeight, compatibleWith: traits)
        let missing = max(wanted - UIFont.preferredFont(forTextStyle: size.style, compatibleWith: traits).lineHeight, 0)
        content.font(size.font.weight(weight)).lineSpacing(missing).padding(.vertical, missing / 2)
    }
}

extension View {
    func textSize(_ size: TextSize, _ weight: Font.Weight = .regular) -> some View {
        modifier(SizedText(size: size, weight: weight))
    }
}
