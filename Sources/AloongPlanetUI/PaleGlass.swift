import SwiftUI

/// How deep the violet of `paleGlass(_:in:)` is.
public enum PaleGlassDepth: Sendable {
    /// For what is the person's own, and for what is chosen.
    case regular
    /// One step deeper, for the main action of a screen.
    case main
}

extension View {
    /// Puts pale violet glass behind the view: one even color with one even line around it.
    ///
    /// It has no gradient and no light along its top edge. The eye takes light to come from above, so a ground that
    /// gets darker downwards looks tilted, and one that gets lighter downwards looks hollow.
    public func paleGlass(_ depth: PaleGlassDepth = .regular, in shape: some InsettableShape) -> some View {
        background {
            shape.fill(depth == .main ? Palette.main : Palette.accentPale)
                .overlay { shape.strokeBorder(depth == .main ? Palette.mainLine : Palette.accentPaleLine) }
        }
    }
}

extension Shape where Self == UnevenRoundedRectangle {
    /// The outline of a message: round, but for the corner at the foot on its sender's side.
    public static func bubble(isMine: Bool) -> UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: isMine ? 22 : 7,
                               bottomTrailingRadius: isMine ? 7 : 22, topTrailingRadius: 22, style: .continuous)
    }
}
