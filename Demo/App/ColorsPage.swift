import AloongPlanetUI
import SwiftUI

struct ColorsPage: View {
    @AppStorage("theme") private var theme = Theme.purple

    var body: some View {
        let isGreen = theme == .green
        Page(title: "颜色", basis: isGreen ? "都取自 ui-kit 的绿色主题。" : "字和紫色取自 ui-kit，底色由手机自己定。") {
            Item("字和主题色，左浅右深") {
                Swatches([("字", .ink), ("次要字", .inkSecondary), ("箭头、停用", .inkFaint), ("分隔线", .line),
                          ("强调字", .accent), ("危险", .danger), (isGreen ? "实心绿" : "实心紫", .accentSolid),
                          (isGreen ? "圆形按钮" : "淡紫", .accentPale)])
            }
            Item("底色") {
                Swatches([("页面", .groupedPage), ("卡片", .card), ("对方气泡", .bubble), ("灰按钮", .well)])
            }
            Item("图标底色") {
                Swatches([("紫", TileColor.violet), ("蓝", .blue), ("绿", .green), ("橙", .orange), ("红", .red), ("灰", .gray),
                          ("玫红", .rose), ("青", .teal)].map { ($0.0, $0.1.color) })
            }
        }
    }
}

/// Colors in fours, or in twos at large text sizes: the light value on the left and the dark one on the right, on the card of each.
private struct Swatches: View {
    private let colors: [(name: String, color: Color)]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(_ colors: [(name: String, color: Color)]) { self.colors = colors }

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(spacing: 8), count: dynamicTypeSize > .xLarge ? 2 : 4), alignment: .leading, spacing: 16) {
            ForEach(colors, id: \.name) { name, color in
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
                            Rectangle().fill(color).background(.card).environment(\.colorScheme, scheme)
                        }
                    }
                    .frame(height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay { RoundedRectangle(cornerRadius: 14, style: .continuous).inset(by: -0.5).stroke(.line) }
                    .accessibilityHidden(true)
                    Text(verbatim: name).font(.footnote.weight(.semibold)).foregroundStyle(.ink).padding(.top, 8)
                    Group {
                        Text(verbatim: color.hex(.light))
                        Text(verbatim: color.hex(.dark))
                    }
                    .font(.caption).foregroundStyle(.inkSecondary).lineLimit(1).minimumScaleFactor(0.7)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

private extension Color {
    /// As a design tool writes it: #8B67C9, and how much of it there is when it is not all.
    func hex(_ style: UIUserInterfaceStyle) -> String {
        var red = CGFloat(0), green = CGFloat(0), blue = CGFloat(0), alpha = CGFloat(0)
        UIColor(self).resolvedColor(with: UITraitCollection(userInterfaceStyle: style)).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let code = "#" + [red, green, blue].map { String(format: "%02X", Int(($0 * 255).rounded())) }.joined()
        return alpha < 1 ? "\(code) \(Int((alpha * 100).rounded()))%" : code
    }
}
