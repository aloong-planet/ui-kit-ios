import SwiftUI
import XCTest
@testable import AloongPlanetUI

/// The sizes of the confirmed drawing, at the text size a phone comes with.
@MainActor
final class SizeTests: XCTestCase {
    private let icon = RowIcon(Image(systemName: "gear"), .gray)

    func testRows() {
        assertHeight(CardGroup { ValueRow("上次同步", value: "今天 09:12") }, 52)
        assertHeight(CardGroup { LinkRow("手机审批", icon: icon, value: "开", count: 2) {} }, 52)
        assertHeight(CardGroup { ActionRow("立即同步") {} }, 52)
        assertHeight(CardGroup { ToggleRow("通知", icon: icon, isOn: .constant(true)) }, 52)
        assertHeight(CardGroup { ToggleRow("自动接收文件", note: "每次都会先问你", icon: icon, isOn: .constant(true)) }, 62)
        assertHeight(CardGroup { ForEach(0..<3) { _ in ActionRow("立即同步") {} } }, 156)
    }

    func testLongValueGoesToALineOfItsOwn() {
        let long = "iCloud 云盘/文稿/项目资料/会议笔记"
        XCTAssertGreaterThan(height(CardGroup { ValueRow("笔记位置", value: long) }), 60)
        assertHeight(CardGroup { ValueRow("笔记位置", value: long) }, 52, width: 700)
    }

    func testButtons() {
        assertHeight(WideButton("添加电脑", icon: Image(systemName: "plus")) {}, 50)
        assertHeight(WideButton("以后再说", style: .gray) {}, 50)
        assertHeight(RoundButton("添加", icon: Image(systemName: "plus"), .pale) {}, 44)
        assertHeight(RoundButton("返回", icon: Image(systemName: "chevron.left"), .clear) {}, 44)
        assertHeight(Chip("全部", isChosen: true) {}, 44)
    }

    func testEverythingGrowsWithTheText() {
        for view in [AnyView(ActionRow("立即同步") {}), AnyView(WideButton("添加电脑") {}), AnyView(Chip("全部", isChosen: false) {})] {
            XCTAssertGreaterThan(height(view.dynamicTypeSize(.accessibility3)), height(view) + 10)
        }
    }

    private func height(_ view: some View, width: CGFloat = 361) -> CGFloat {
        UIHostingController(rootView: view.dynamicTypeSize(.large)).sizeThatFits(in: CGSize(width: width, height: 2000)).height
    }

    private func assertHeight(_ view: some View, _ wanted: CGFloat, width: CGFloat = 361, line: UInt = #line) {
        XCTAssertEqual(height(view, width: width), wanted, accuracy: 0.5, line: line)
    }
}

/// A button is seen from straight above: its color is the same from its upper edge to its lower one, and so is its line.
/// A main button that got darker downwards looked tilted in light, and hollow in dark.
@MainActor
final class EvenGroundTests: XCTestCase {
    override func tearDown() async throws { Theme.current = .purple }

    func testMainButton() throws { try assertEven { WideButton("") {} } }
    func testGrayButton() throws { try assertEven { WideButton("", style: .gray) {} } }
    func testPaleRoundButton() throws { try assertEven { Color.clear.frame(width: 200, height: 50).paleGlass(in: Capsule()) } }

    private func assertEven(@ViewBuilder _ view: () -> some View, line: UInt = #line) throws {
        for (theme, scheme) in Theme.allCases.flatMap({ [($0, ColorScheme.light), ($0, .dark)] }) {
            Theme.current = theme
            let renderer = ImageRenderer(content: view().frame(width: 200).background(.card).environment(\.colorScheme, scheme))
            renderer.scale = 3
            let image = try XCTUnwrap(renderer.cgImage, line: line)
            var pixels = [UInt8](repeating: 0, count: image.width * image.height * 4)
            let context = try XCTUnwrap(CGContext(data: &pixels, width: image.width, height: image.height, bitsPerComponent: 8,
                                                  bytesPerRow: image.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), line: line)
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            // Down the middle, where no word stands
            let column = (0..<image.height).map { y in (0..<3).map { Int(pixels[(y * image.width + image.width / 2) * 4 + $0]) } }
            func assertSame(_ rows: some Sequence<Int>, _ what: String) {
                let colors = Set(rows.map { column[$0] })
                let spread = (0..<3).map { part in colors.map { $0[part] }.max()! - colors.map { $0[part] }.min()! }.max()!
                XCTAssertLessThanOrEqual(spread, 1, "\(what), \(theme), \(scheme)", line: line)
            }
            assertSame(6..<(image.height - 6), "the ground")
            assertSame([1, image.height - 2], "the line")
        }
    }
}
