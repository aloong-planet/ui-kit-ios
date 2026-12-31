import SwiftUI
import XCTest
@testable import AloongPlanetUI

/// In every theme. WCAG 2.x, level AA: text stands out 4.5:1 from its ground (SC 1.4.3), and an icon or an arrow 3:1
/// (SC 1.4.11). What is switched off is exempt from both.
@MainActor
final class ColorTests: XCTestCase {
    private let pages: [(String, Color)] = [("grouped page", .groupedPage), ("plain page", .plainPage), ("card", .card)]

    override func tearDown() async throws { Theme.current = .purple }

    func testTextStandsOut() {
        for (page, ground) in pages {
            for (name, ink) in [("ink", Color.ink), ("secondary ink", .inkSecondary), ("accent", .accent), ("danger", .danger)] {
                assertContrast(ink, on: [ground], 4.5, "\(name) on the \(page)")
            }
            for (name, pale) in [("pale glass", Palette.chosen), ("a pale ground", .accentPale)] {
                assertContrast(.ink, on: [ground, pale], 4.5, "ink on \(name) on the \(page)")
                assertContrast(.accent, on: [ground, pale], 4.5, "accent on \(name) on the \(page)")
            }
            assertContrast(Palette.onMain, on: [ground, Palette.main], 4.5, "the main button's words on the \(page)")
        }
        assertContrast(.ink, on: [.bubble], 4.5, "ink on a bubble")
        assertContrast(.inkSecondary, on: [.bubble], 4.5, "secondary ink on a bubble")
        assertContrast(.ink, on: [.well], 4.5, "the gray button's words")
        assertContrast(.onAccentSolid, on: [.accentSolid], 4.5, "words on the solid accent")
        assertContrast(Palette.onCount, on: [.card, Palette.count], 4.5, "a count")
        for ink in [Color.ink, .inkSecondary, .accent, .danger] {
            assertContrast(ink, on: [.card, Palette.press], 4.5, "words on a row that is held down")
        }
    }

    func testIconsStandOut() {
        assertContrast(.inkFaint, on: [.card], 3, "an arrow")
        for page in [Color.plainPage, .card, .bubble] { assertContrast(.accent, on: [page, .accentPale], 3, "a round button's icon") }
        for tile in TileColor.allCases { assertContrast(.onAccentSolid, on: [tile.color], 3, "the icon on the \(tile) tile") }
    }

    /// No standard sets a limit for this. 1.1:1 is about what the gray button has on the grouped page.
    func testPaleGroundIsSeenWithoutALine() {
        for (page, ground) in pages { assertContrast(.accentPale, on: [ground], 1.1, "a pale ground on the \(page)") }
    }

    func testThemeOfTheFirstViewHoldsForEveryColor() {
        let light = UITraitCollection(userInterfaceStyle: .light), main = Palette.main
        _ = Text(verbatim: "").theme(.green)
        XCTAssertEqual(RGB(main, light).hex, "#00874E")
        _ = Text(verbatim: "").theme(.purple)
        XCTAssertEqual(RGB(main, light).hex, "#8B67C9")
    }

    func testSwitchIsGreenInEveryTheme() {
        for theme in Theme.allCases {
            Theme.current = theme
            for style in [UIUserInterfaceStyle.light, .dark] {
                var hue = CGFloat(0), alpha = CGFloat(0)
                UIColor(Palette.switchedOn).resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getHue(&hue, saturation: nil, brightness: nil, alpha: &alpha)
                XCTAssertEqual(alpha, 1)
                // Pure green is at 120 degrees, yellow at 60 and cyan at 180.
                XCTAssertEqual(hue * 360, 120, accuracy: 40, "\(theme), \(style == .dark ? "dark" : "light")")
            }
        }
    }

    /// The main button and a switch that is on are green. Whatever else has a ground is white, gray or black.
    func testGreenHasNoGreenGrounds() {
        Theme.current = .green
        let grounds: [(String, Color)] = pages + [("bubble", .bubble), ("well", .well), ("pale glass", Palette.chosen),
                                                  ("pale ground", .accentPale), ("count", Palette.count), ("held row", Palette.press)]
        for style in [UIUserInterfaceStyle.light, .dark] {
            for (name, ground) in grounds {
                let color = RGB(ground, UITraitCollection(userInterfaceStyle: style))
                let parts = [color.red, color.green, color.blue]
                XCTAssertLessThanOrEqual((parts.max()! - parts.min()!) * color.alpha * 255, 3, "\(name), \(style == .dark ? "dark" : "light")")
            }
        }
    }

    private func assertContrast(_ ink: Color, on grounds: [Color], _ least: Double, _ what: String, line: UInt = #line) {
        for theme in Theme.allCases {
            Theme.current = theme
            for style in [UIUserInterfaceStyle.light, .dark] {
                let traits = UITraitCollection(userInterfaceStyle: style)
                let ground = grounds.map { RGB($0, traits) }.reduce(RGB(0, 0, 0)) { $1.over($0) }
                let text = RGB(ink, traits).over(ground)
                let bright = max(text.luminance, ground.luminance), dim = min(text.luminance, ground.luminance)
                let contrast = (bright + 0.05) / (dim + 0.05)
                XCTAssertGreaterThanOrEqual(contrast, least, "\(what), \(theme), \(style == .dark ? "dark" : "light")", line: line)
            }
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

    var hex: String { "#" + [red, green, blue].map { String(format: "%02X", Int(($0 * 255).rounded())) }.joined() }

    /// WCAG's relative luminance
    var luminance: Double {
        func linear(_ part: Double) -> Double { part <= 0.04045 ? part / 12.92 : pow((part + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }
}
