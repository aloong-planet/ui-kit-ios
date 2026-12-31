import SwiftUI

/// The kit's colors, named after what they are for. Each has a light and a dark value in every theme, and follows the
/// color scheme and the theme.
extension ShapeStyle where Self == Color {
    /// Text and icons.
    public static var ink: Color { Palette.ink }
    /// Text that says more about something: a value, a note, a caption.
    public static var inkSecondary: Color { Palette.inkSecondary }
    /// Arrows, and what is switched off. Too faint for text that has to be read.
    public static var inkFaint: Color { Palette.inkFaint }
    /// The line between two rows.
    public static var line: Color { Palette.line }

    /// Text and icons that do something, or stand for what is chosen.
    public static var accent: Color { Palette.accent }
    /// Text of an action that destroys something.
    public static var danger: Color { Palette.danger }
    /// The theme's color as a solid ground, for marks no larger than a count.
    public static var accentSolid: Color { Palette.accentSolid }
    /// Text and icons on that solid ground and on an icon's tile.
    public static var onAccentSolid: Color { Palette.onAccentSolid }
    /// A pale ground for what has no line around it: pale violet, or gray in green.
    public static var accentPale: Color { Palette.accentPale }

    /// The ground of a screen made of groups of rows.
    public static var groupedPage: Color { Palette.groupedPage }
    /// The ground of a screen whose content lies on it directly, such as a conversation.
    public static var plainPage: Color { Palette.plainPage }
    /// The ground of a group of rows.
    public static var card: Color { Palette.card }
    /// What the other side said, and a field to type in.
    public static var bubble: Color { Palette.bubble }
    /// A gray button, and a main one that is switched off.
    public static var well: Color { Palette.well }
}

/// The color of the tile behind a row's icon.
public enum TileColor: CaseIterable, Sendable {
    case violet, blue, green, orange, red, gray, rose, teal

    public var color: Color {
        switch self {
        case .violet: Palette.tileViolet
        case .blue: Palette.tileBlue
        case .green: Palette.tileGreen
        case .orange: Palette.tileOrange
        case .red: Palette.tileRed
        case .gray: Palette.tileGray
        case .rose: Palette.tileRose
        case .teal: Palette.tileTeal
        }
    }
}

enum Palette {
    // Shared with ui-kit
    static let ink = Color { $0.foreground }
    static let inkSecondary = Color { $0.mutedForeground }
    static let inkFaint = Color { $0.faintForeground }
    static let line = Color { $0.line }
    static let accent = Color { $0.accentForeground }
    static let danger = Color { $0.errorBorder }
    static let onMain = Color { $0.tonalPrimaryForeground }
    // Light's value in dark too: ui-kit's primary is a light color there, on which white cannot be read.
    static let accentSolid = Color { ColorPair(both: $0.primary.light) }
    static let onAccentSolid = Color { ColorPair(both: $0.primaryForeground.light) }
    static let press = Color { ColorPair(light: $0.line.light.at(0.12), dark: $0.line.dark.at(0.07)) }

    // Purple's pale glass is ui-kit's tint, as strong as the phone's grounds need it, with lines a little lighter in dark.
    private static let purple = ThemeColors.purple, tint = purple.badge, tintLine = RGBA(0xAA87EB)
    private static let pale = ColorPair(light: tint.light.at(0.15), dark: tint.dark.at(0.24))
    private static let paleLine = ColorPair(light: tint.light.at(0.22), dark: tintLine.at(0.32))
    private static let solid = ColorPair(both: purple.primary.light)
    // Green has no green grounds but the main button and a switch that is on, as in ui-kit: what is the person's own or
    // chosen is told by its line, a round button by its icon and a count by its number. White is a ground only with a line:
    // without one it would not be seen on a white page.
    private static let green = ThemeColors.green, none = ColorPair(both: RGBA(0, 0))
    private static let gray = ColorPair(light: green.accentStrong.light, dark: green.accent.dark)

    static let accentPale = Color(purple: pale, green: gray)
    static let accentPaleLine = Color(purple: paleLine, green: none)
    static let chosen = Color(purple: pale, green: green.chosen)
    static let chosenLine = Color(purple: paleLine, green: green.chosenBorder)
    static let main = Color(purple: ColorPair(light: tint.light.at(0.32), dark: tint.dark.at(0.45)), green: green.tonalPrimary)
    static let mainLine = Color(purple: ColorPair(light: tint.light.at(0.32), dark: tintLine.at(0.40)), green: none)
    static let count = Color(purple: solid, green: green.badge)
    static let onCount = Color(purple: ColorPair(both: purple.primaryForeground.light), green: green.accentForeground)
    // Green in every theme, as the iPhone's own switch is.
    static let switchedOn = Color(purple: ColorPair(light: RGBA(0x34C759), dark: RGBA(0x30B653)), green: green.mark)

    // Purple's grounds are the phone's own. Green's are grays of ui-kit's that stand about as far from the page.
    static let groupedPage = Color(purple: ColorPair(light: RGBA(0xF2F2F7), dark: RGBA(0x0E0E11)), green: green.background)
    static let plainPage = Color(purple: ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0x0E0E11)),
                                 green: ColorPair(light: green.card.light, dark: green.background.dark))
    static let card = Color(purple: ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0x1C1C20)), green: green.card)
    static let bubble = Color(purple: ColorPair(light: RGBA(0xF1F1F4), dark: RGBA(0x26262B)),
                              green: ColorPair(light: green.accent.light, dark: green.muted.dark))
    static let well = Color(purple: ColorPair(light: RGBA(0xE8E8ED), dark: RGBA(0x2E2E34)), green: gray)

    // The same in every theme: an app gives each icon a color of its own.
    static let tileViolet = Color(ColorPair(light: RGBA(0x7C56BE), dark: RGBA(0x8A66CC)))
    static let tileBlue = Color(ColorPair(light: RGBA(0x2F6FD6), dark: RGBA(0x3F7DE0)))
    static let tileGreen = Color(ColorPair(light: RGBA(0x1E8E55), dark: RGBA(0x2A9A62)))
    static let tileOrange = Color(ColorPair(light: RGBA(0xCC5C0C), dark: RGBA(0xD9701F)))
    static let tileRed = Color(ColorPair(light: RGBA(0xD9453D), dark: RGBA(0xE0574F)))
    static let tileGray = Color(ColorPair(light: RGBA(0x737787), dark: RGBA(0x7C8091)))
    static let tileRose = Color(ColorPair(light: RGBA(0xBF3F73), dark: RGBA(0xD25A8B)))
    static let tileTeal = Color(ColorPair(light: RGBA(0x0C7F73), dark: RGBA(0x17958A)))
}

/// A color in sRGB, and how much of it there is.
struct RGBA: Sendable {
    let rgb: UInt32
    let alpha: Double

    init(_ rgb: UInt32, _ alpha: Double = 1) {
        self.rgb = rgb
        self.alpha = alpha
    }

    func at(_ alpha: Double) -> RGBA { RGBA(rgb, alpha) }
}

struct ColorPair: Sendable {
    let light: RGBA
    let dark: RGBA
}

extension ColorPair {
    init(both: RGBA) { self.init(light: both, dark: both) }
}

extension Color {
    /// The same in every theme
    init(_ pair: ColorPair) { self.init(purple: pair, green: pair) }

    init(purple: ColorPair, green: ColorPair) {
        self.init(uiColor: UIColor { traits in
            let pair = switch Theme.current { case .purple: purple; case .green: green }
            return UIColor(traits.userInterfaceStyle == .dark ? pair.dark : pair.light)
        })
    }

    /// Worked out in the same way from each theme's colors
    init(_ pair: (ThemeColors) -> ColorPair) { self.init(purple: pair(.purple), green: pair(.green)) }
}

extension UIColor {
    convenience init(_ color: RGBA) {
        let part = { (shift: UInt32) in CGFloat(color.rgb >> shift & 0xFF) / 255 }
        self.init(red: part(16), green: part(8), blue: part(0), alpha: color.alpha)
    }
}
