import AloongPlanetUI
import SwiftUI

struct PaleGlassPage: View {
    @AppStorage("theme") private var theme = Theme.purple
    private let kinds: [LocalizedStringKey] = ["全部", "图片与视频", "文档"]
    @State private var kind = 0

    var body: some View {
        Page(title: "主题色的用法", basis: theme == .green
            ? "底色不带绿：自己的和选中的用一圈绿线表示。实心绿只用在主要操作和开关上。"
            : "淡紫表示自己的、选中的和主要操作。实心紫只用在小面积上，比如计数和开关。") {
            Item("自己发的") {
                PlainPiece {
                    VStack(spacing: 8) {
                        Text("合同放在共享文件夹了").messageText().background(.bubble, in: .bubble(isMine: false))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("收到，晚上打印").messageText().paleGlass(in: .bubble(isMine: true))
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
            }
            Item("选中的") {
                PlainPiece { Choices(choices: Array(kinds.indices), name: { kinds[$0] }, chosen: $kind) }
            }
            Item("自己的设备") { OwnDevice(name: "小林的 iPhone", note: "这台手机") }
            Item("主要操作") {
                PlainPiece {
                    VStack(spacing: 14) {
                        WideButton("添加电脑", icon: Image("plus")) {}
                        HStack(spacing: 12) {
                            Captioned("按住") { WideButton("添加电脑") {}.showsPressed() }
                            Captioned("停用") { WideButton("添加电脑") {}.disabled(true) }
                        }
                    }
                }
            }
            Item("主要操作旁边的灰按钮") {
                PlainPiece { WideButton("以后再说", style: .gray) {} }
            }
        }
    }
}

/// This phone, on a card of its own.
struct OwnDevice: View {
    let name: String
    let note: LocalizedStringKey

    var body: some View {
        CardGroup {
            HStack(spacing: 16) {
                Image("smartphone").resizable().frame(width: 30, height: 30).foregroundStyle(.accent)
                    .frame(width: 64, height: 64)
                    .paleGlass(in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: name).font(.title3.bold()).foregroundStyle(.ink)
                    Text(note).font(.subheadline).foregroundStyle(.inkSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(18)
            .accessibilityElement(children: .combine)
        }
    }
}

/// Something with a word under it.
struct Captioned<Content: View>: View {
    private let caption: LocalizedStringKey
    private let content: Content

    init(_ caption: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.caption = caption
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 8) {
            content
            Text(caption).font(.footnote).foregroundStyle(.inkSecondary)
        }
    }
}

private extension Text {
    func messageText() -> some View {
        font(.body).foregroundStyle(.ink).padding(.horizontal, 16).padding(.vertical, 12).frame(minHeight: 44)
    }
}
