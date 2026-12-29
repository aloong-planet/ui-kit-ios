import SwiftUI

/// How strong the color of `paleGlass(_:in:)` is.
public enum PaleGlassDepth: Sendable {
    /// For what is the person's own, and for what is chosen.
    case regular
    /// Stronger, for the main action of a screen.
    case main
}

extension View {
    /// Puts the theme's pale glass behind the view: one even color with one even line around it.
    ///
    /// In purple it is pale violet, a step deeper for the main action. Green has no pale green: what is the person's own or
    /// chosen has a green line around white, or around gray in dark, and the main action is solid green.
    ///
    /// It has no gradient and no light along its top edge. The eye takes light to come from above, so a ground that
    /// gets darker downwards looks tilted, and one that gets lighter downwards looks hollow.
    public func paleGlass(_ depth: PaleGlassDepth = .regular, in shape: some InsettableShape) -> some View {
        switch depth {
        case .regular: evenGround(Palette.chosen, line: Palette.chosenLine, in: shape)
        case .main: evenGround(Palette.main, line: Palette.mainLine, in: shape)
        }
    }

    /// One even color with one even line around it.
    func evenGround(_ color: Color, line: Color, in shape: some InsettableShape) -> some View {
        background { shape.fill(color).overlay { shape.strokeBorder(line) } }
    }
}

extension Shape where Self == UnevenRoundedRectangle {
    /// The outline of a message: round, but for the corner at the foot on its sender's side.
    public static func bubble(isMine: Bool) -> UnevenRoundedRectangle {
        UnevenRoundedRectangle(topLeadingRadius: 22, bottomLeadingRadius: isMine ? 22 : 7,
                               bottomTrailingRadius: isMine ? 7 : 22, topTrailingRadius: 22, style: .continuous)
    }
}
