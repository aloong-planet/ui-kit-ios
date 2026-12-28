import SwiftUI

/// The kit's colors, named after what they are for. Each has a light and a dark value and follows the color scheme.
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
    /// Solid violet, for marks no larger than a count or a switch.
    public static var accentSolid: Color { Palette.accentSolid }
    /// Text and icons on solid violet and on an icon's tile.
    public static var onAccentSolid: Color { Palette.onAccentSolid }
    /// The pale violet of `paleGlass(_:in:)`, without its line.
    public static var accentPale: Color { Palette.accentPale }

    /// The ground of a screen made of groups of rows.
    public static var groupedPage: Color { Palette.groupedPage }
    /// The ground of a screen whose content lies on it directly, such as a conversation.
    public static var plainPage: Color { Palette.plainPage }
    /// The ground of a group of rows.
    public static var card: Color { Palette.card }
    /// What the other side said, and a field to type in.
    public static var bubble: Color { Palette.bubble }
    /// A gray button, and a violet one that is switched off.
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
    static let ink = Color(ThemeColors.foreground)
    static let inkSecondary = Color(ThemeColors.mutedForeground)
    static let inkFaint = Color(ThemeColors.faintForeground)
    static let line = Color(ThemeColors.line)
    static let accent = Color(ThemeColors.accentForeground)
    static let danger = Color(ThemeColors.errorBorder)
    static let onMain = Color(ThemeColors.tonalPrimaryForeground)
    // Light's value in dark too: ui-kit's primary is a light violet there, on which white cannot be read.
    static let accentSolid = Color(ColorPair(both: ThemeColors.primary.light))
    static let onAccentSolid = Color(ColorPair(both: ThemeColors.primaryForeground.light))

    // Pale violet glass: ui-kit's tint, as strong as the phone's grounds need it. The lines are a little lighter in dark.
    private static let tint = ThemeColors.badge, tintLine = RGBA(0xAA87EB)
    static let accentPale = Color(ColorPair(light: tint.light.at(0.15), dark: tint.dark.at(0.24)))
    static let accentPaleLine = Color(ColorPair(light: tint.light.at(0.22), dark: tintLine.at(0.32)))
    static let main = Color(ColorPair(light: tint.light.at(0.32), dark: tint.dark.at(0.45)))
    static let mainLine = Color(ColorPair(light: tint.light.at(0.32), dark: tintLine.at(0.40)))

    // The phone's own
    static let groupedPage = Color(ColorPair(light: RGBA(0xF2F2F7), dark: RGBA(0x0E0E11)))
    static let plainPage = Color(ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0x0E0E11)))
    static let card = Color(ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0x1C1C20)))
    static let bubble = Color(ColorPair(light: RGBA(0xF1F1F4), dark: RGBA(0x26262B)))
    static let well = Color(ColorPair(light: RGBA(0xE8E8ED), dark: RGBA(0x2E2E34)))
    static let press = Color(ColorPair(light: RGBA(0x3C384C, 0.12), dark: RGBA(0xFFFFFF, 0.07)))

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
    init(_ pair: ColorPair) {
        self.init(uiColor: UIColor { UIColor($0.userInterfaceStyle == .dark ? pair.dark : pair.light) })
    }
}

extension UIColor {
    convenience init(_ color: RGBA) {
        let part = { (shift: UInt32) in CGFloat(color.rgb >> shift & 0xFF) / 255 }
        self.init(red: part(16), green: part(8), blue: part(0), alpha: color.alpha)
    }
}
