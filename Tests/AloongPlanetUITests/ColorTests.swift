import SwiftUI
import XCTest
@testable import AloongPlanetUI

/// WCAG 2.x, level AA: text stands out 4.5:1 from its ground (SC 1.4.3), and an icon or an arrow 3:1 (SC 1.4.11).
/// What is switched off is exempt from both.
@MainActor
final class ColorTests: XCTestCase {
    private let pages: [(String, Color)] = [("grouped page", .groupedPage), ("plain page", .plainPage), ("card", .card)]

    func testTextStandsOut() {
        for (page, ground) in pages {
            for (name, ink) in [("ink", Color.ink), ("secondary ink", .inkSecondary), ("accent", .accent), ("danger", .danger)] {
                assertContrast(ink, on: [ground], 4.5, "\(name) on the \(page)")
            }
            assertContrast(.ink, on: [ground, .accentPale], 4.5, "ink on pale violet on the \(page)")
            assertContrast(.accent, on: [ground, .accentPale], 4.5, "accent on pale violet on the \(page)")
            assertContrast(Palette.onMain, on: [ground, Palette.main], 4.5, "the main button's words on the \(page)")
        }
        assertContrast(.ink, on: [.bubble], 4.5, "ink on a bubble")
        assertContrast(.inkSecondary, on: [.bubble], 4.5, "secondary ink on a bubble")
        assertContrast(.ink, on: [.well], 4.5, "the gray button's words")
        assertContrast(.onAccentSolid, on: [.accentSolid], 4.5, "a count")
        for ink in [Color.ink, .inkSecondary, .accent, .danger] {
            assertContrast(ink, on: [.card, Palette.press], 4.5, "words on a row that is held down")
        }
    }

    func testIconsStandOut() {
        assertContrast(.inkFaint, on: [.card], 3, "an arrow")
        for tile in TileColor.allCases { assertContrast(.onAccentSolid, on: [tile.color], 3, "the icon on the \(tile) tile") }
    }

    private func assertContrast(_ ink: Color, on grounds: [Color], _ least: Double, _ what: String, line: UInt = #line) {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let ground = grounds.map { RGB($0, traits) }.reduce(RGB(0, 0, 0)) { $1.over($0) }
            let text = RGB(ink, traits).over(ground)
            let bright = max(text.luminance, ground.luminance), dim = min(text.luminance, ground.luminance)
            let contrast = (bright + 0.05) / (dim + 0.05)
            XCTAssertGreaterThanOrEqual(contrast, least, "\(what), \(style == .dark ? "dark" : "light")", line: line)
        }
    }
}

struct RGB {
    var red, green, blue, alpha: Double

    init(_ red: Double, _ green: Double, _ blue: Double) { (self.red, self.green, self.blue, alpha) = (red, green, blue, 1) }

    init(_ color: Color, _ traits: UITraitCollection) {
        var red = CGFloat(0), green = CGFloat(0), blue = CGFloat(0), alpha = CGFloat(0)
        UIColor(color).resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        (self.red, self.green, self.blue, self.alpha) = (red, green, blue, alpha)
    }

    func over(_ ground: RGB) -> RGB {
        func mixed(_ part: KeyPath<RGB, Double>) -> Double { self[keyPath: part] * alpha + ground[keyPath: part] * (1 - alpha) }
        return RGB(mixed(\.red), mixed(\.green), mixed(\.blue))
    }

    /// WCAG's relative luminance
    var luminance: Double {
        func linear(_ part: Double) -> Double { part <= 0.04045 ? part / 12.92 : pow((part + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }
}
