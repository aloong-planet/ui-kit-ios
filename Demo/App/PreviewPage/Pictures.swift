import AloongPlanetUI
import SwiftUI

/// Draws the pictures of the preview page: every example and three whole screens, in both themes, light and dark.
///
/// Only when the app is started with `-pictures <folder>` in a simulator, as scripts/preview-page.py does. It writes the
/// pictures and what the page has to know about them into that folder, and then ends the app.
@MainActor final class Pictures {
    static func drawIfAsked() async {
        guard let folder = UserDefaults.standard.string(forKey: "pictures") else { return }
        do {
            try await Pictures(folder: URL(fileURLWithPath: folder)).draw()
        } catch {
            fatalError("\(error)")
        }
        exit(0)
    }

    private struct Facts: Encodable {
        let system: String
        /// The values of the colors by look and by name, as `Color.hex` writes them
        var colors: [String: [String: String]] = [:]
        /// How high each example is, in points
        var heights: [String: CGFloat] = [:]
        /// Where the choices of an example stand in its picture, in points
        var choices: [String: [CGRect]] = [:]
    }

    private struct Failure: Error { let reason: String }

    private let folder: URL
    private let window: UIWindow
    private let screen: CGSize
    private var facts = Facts(system: UIDevice.current.systemVersion)

    private init(folder: URL) {
        self.folder = folder
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first!
        screen = scene.screen.bounds.size
        window = UIWindow(windowScene: scene)
        window.windowLevel = .statusBar + 1
        UIView.setAnimationsEnabled(false)
    }

    private func draw() async throws {
        for theme in Theme.allCases {
            for appearance in [Appearance.light, .dark] {
                let look = Look(theme: theme, appearance: appearance)
                window.overrideUserInterfaceStyle = look.style
                // The kit's colors are those of the theme that a view was last given.
                _ = EmptyView().theme(theme)
                facts.colors[look.name] = Dictionary(uniqueKeysWithValues: Self.colors.map { ($0, $1.hex(look.style)) })
                for example in Example.all { try await draw(example, in: look) }
                for screen in WholeScreen.allCases { try await draw(screen, in: look) }
            }
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(facts).write(to: folder.appendingPathComponent("facts.json"))
    }

    private func draw(_ example: Example, in look: Look) async throws {
        var plain: Drawing?
        for (number, state) in example.states.enumerated() {
            // As on a screen: within its margins, with some of its ground above and below
            let view = state.padding(.horizontal, CardGroupMetrics.margin).padding(.vertical, 20)
            let fitting = CGSize(width: screen.width, height: .greatestFiniteMagnitude)
            let height = UIHostingController(rootView: view.theme(look.theme)).sizeThatFits(in: fitting).height.rounded(.up)
            guard facts.heights[example.name, default: height] == height else {
                throw Failure(reason: "\(example.name) is not equally high in every look and state")
            }
            facts.heights[example.name] = height

            // Outside of a stack a row that leads somewhere is switched off.
            let host = UIHostingController(rootView: NavigationStack {
                view.frame(height: height, alignment: .top).background(.groupedPage).ignoresSafeArea()
                    .toolbar(.hidden, for: .navigationBar)
            }.theme(look.theme))
            host.safeAreaRegions = []
            let drawing = try await drawing(of: host, size: CGSize(width: screen.width, height: height), scale: 3)
            try write(drawing, number == 0 ? example.name : "\(example.name)-\(number)", look)

            guard drawing.hex(0, 0) == facts.colors[look.name]!["groupedPage"] else {
                throw Failure(reason: "\(example.name) was not drawn in \(look.name)")
            }
            guard let plain else {
                plain = drawing
                continue
            }
            let place = plain.difference(from: drawing)
            if example.name == "chips", number == 1 {
                // The page's own switches look like a chip. What a chosen one looks like, the kit keeps to itself, so it is
                // read off the chip's left end: a point of line, and then the ground.
                facts.colors[look.name]!["chosenLine"] = drawing.hex(Int(place.minX) + 1, Int(place.midY))
                facts.colors[look.name]!["chosen"] = drawing.hex(Int(place.minX) + 15, Int(place.midY))
            }
            let points = place.applying(CGAffineTransform(scaleX: 1 / 3, y: 1 / 3))
            var places = facts.choices[example.name, default: []]
            if places.count < number {
                places.append(points)
            } else {
                places[number - 1] = places[number - 1].union(points)
            }
            facts.choices[example.name] = places
        }
    }

    private func draw(_ whole: WholeScreen, in look: Look) async throws {
        let host = UIHostingController(rootView: whole.view(in: look).theme(look.theme))
        let bar = ImageRenderer(content: StatusBar(width: screen.width).foregroundStyle(look.appearance == .dark ? .white : .black))
        bar.scale = 2
        let drawing = try await drawing(of: host, size: screen, scale: 2) { bar.uiImage!.draw(at: .zero) }
        guard whole != .offer || host.presentedViewController != nil else { throw Failure(reason: "the offer did not open") }
        try write(drawing, whole.rawValue, look)
    }

    /// What the window shows with this view in it, and something over it. Clear glass has its blur only in a window.
    private func drawing(of host: UIViewController, size: CGSize, scale: CGFloat, over: () -> Void = {}) async throws -> Drawing {
        window.frame = CGRect(origin: .zero, size: size)
        window.rootViewController = host
        window.isHidden = false
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        format.preferredRange = .standard
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        var before: Drawing?
        for _ in 0..<40 {
            try await Task.sleep(for: .milliseconds(50))
            let drawing = Drawing(renderer.image { context in
                context.cgContext.interpolationQuality = .high
                window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
                over()
            })
            // Two drawings that are the same: everything has come to its place.
            if drawing == before { return drawing }
            before = drawing
        }
        throw Failure(reason: "a picture does not come to rest")
    }

    private func write(_ drawing: Drawing, _ name: String, _ look: Look) throws {
        try drawing.picture.pngData()!.write(to: folder.appendingPathComponent("\(name)-\(look.name).png"))
    }

    /// The colors an app can use, under their names in code; a tile's with "tile-" before it.
    private static let colors: [(name: String, color: Color)] = [
        ("ink", .ink), ("inkSecondary", .inkSecondary), ("inkFaint", .inkFaint), ("line", .line),
        ("accent", .accent), ("danger", .danger), ("accentSolid", .accentSolid), ("onAccentSolid", .onAccentSolid),
        ("accentPale", .accentPale), ("groupedPage", .groupedPage), ("plainPage", .plainPage), ("card", .card),
        ("bubble", .bubble), ("well", .well),
    ] + TileColor.allCases.map { ("tile-\($0)", $0.color) }
}

private struct Look {
    let theme: Theme
    let appearance: Appearance

    var name: String { "\(theme.rawValue)-\(appearance.rawValue)" }
    var style: UIUserInterfaceStyle { appearance == .dark ? .dark : .light }
}

private enum WholeScreen: String, CaseIterable {
    case deviceSettings, helperSettings, offer

    @MainActor @ViewBuilder func view(in look: Look) -> some View {
        switch self {
        case .deviceSettings: NavigationStack { DeviceSettingsPage() }
        case .helperSettings: NavigationStack { HelperSettingsPage() }
        case .offer:
            NavigationStack { HomePage(theme: .constant(look.theme), appearance: .constant(look.appearance)) }
                .sheet(isPresented: .constant(true)) { OfferSheet() }
        }
    }
}

/// The time, the signal and the battery. The system draws them outside of the app, where the pictures do not reach.
private struct StatusBar: View {
    let width: CGFloat

    var body: some View {
        HStack(spacing: 7) {
            Text(verbatim: "9:41").font(.system(size: 17, weight: .semibold))
            Spacer()
            Image(systemName: "cellularbars").font(.system(size: 15, weight: .semibold))
            Image(systemName: "wifi").font(.system(size: 16, weight: .semibold))
            Image(systemName: "battery.100percent").font(.system(size: 18))
        }
        .padding(.leading, 56).padding(.trailing, 35)
        .frame(width: width, height: 66)
    }
}

/// A picture and its pixels: red, green, blue and alpha, a byte each.
private struct Drawing: Equatable {
    let picture: UIImage
    private let width: Int
    private let height: Int
    private var bytes: [UInt8]

    init(_ picture: UIImage) {
        let image = picture.cgImage!, width = image.width, height = image.height
        self.picture = picture
        self.width = width
        self.height = height
        bytes = Array(repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes {
            CGContext(data: $0.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                .draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    static func == (one: Drawing, other: Drawing) -> Bool { one.bytes == other.bytes }

    func hex(_ x: Int, _ y: Int) -> String {
        let start = (y * width + x) * 4
        return String(format: "#%02X%02X%02X", bytes[start], bytes[start + 1], bytes[start + 2])
    }

    /// The smallest rectangle around every pixel that is different in another drawing of the same size.
    func difference(from other: Drawing) -> CGRect {
        var left = width, top = height, right = 0, foot = 0
        bytes.withUnsafeBufferPointer { one in
            other.bytes.withUnsafeBufferPointer { two in
                for at in one.indices where abs(Int(one[at]) - Int(two[at])) > 2 {
                    let x = at / 4 % width, y = at / 4 / width
                    left = min(left, x)
                    right = max(right, x + 1)
                    top = min(top, y)
                    foot = max(foot, y + 1)
                }
            }
        }
        return CGRect(x: left, y: top, width: max(0, right - left), height: max(0, foot - top))
    }
}
