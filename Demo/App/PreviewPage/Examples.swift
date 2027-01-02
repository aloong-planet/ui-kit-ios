// <first-theme>
import AloongPlanetUI
// </first-theme>
import SwiftUI

/// A picture on the preview page, which scripts/preview-page.py makes.
///
/// The page prints the lines between `// <name>` and `// </name>` beside the picture of that name, as they stand here.
@MainActor struct Example {
    let name: String
    /// More than one where the page can be clicked: first with nothing chosen, then with each choice made alone.
    let states: [AnyView]

    init(_ name: String, _ states: any View...) {
        self.name = name
        self.states = states.map { AnyView($0) }
    }

    static let all = [
        Example("wide-main", WideMain()),
        Example("wide-gray", WideGray()),
        Example("round-pale", RoundPale()),
        Example("round-clear", RoundClear()),
        Example("message-bar", OnPlainPage { VStack(spacing: 12) { MessageBar(); MessageBar(message: "我到了") } }),
        Example("chips", Chips(), Chips(chosen: .all), Chips(chosen: .media), Chips(chosen: .documents)),
        Example("card", Card()),
        Example("rows-link", LinkRows()),
        Example("rows-toggle", ToggleRows(), ToggleRows(receives: true), ToggleRows(notifies: true)),
        Example("rows-plain", PlainRows()),
        Example("rows-long", LongRow()),
        Example("rows-states", RowStates()),
        Example("pale-glass", OwnPhone()),
        Example("bubbles", Bubbles()),
        Example("clear-glass", OverPicture()),
    ]
}

/// A piece of a screen whose content lies on it directly. Unlike `PlainPiece`, it is as high in dark as in light.
private struct OnPlainPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(.plainPage, in: RoundedRectangle(cornerRadius: CardGroupMetrics.corner, style: .continuous))
    }
}

// What the buttons of the examples would do
private func add() {}
private func attach() {}
private func dismiss() {}
private func reload() {}
private func remove() {}
private func send() {}
private func sync() {}

private struct WideMain: View {
    var body: some View {
        OnPlainPage {
            VStack(spacing: 14) {
                // <wide-main>
                WideButton("添加电脑", icon: Image("plus")) { add() }
                // </wide-main>
                HStack(spacing: 12) {
                    Captioned("按住") { WideButton("添加电脑") { add() }.showsPressed() }
                    Captioned("停用") {
                        // <wide-main>
                        WideButton("添加电脑") { add() }
                            .disabled(true)
                        // </wide-main>
                    }
                }
            }
        }
    }
}

private struct WideGray: View {
    var body: some View {
        OnPlainPage {
            VStack(spacing: 14) {
                // <wide-gray>
                WideButton("以后再说", style: .gray) { dismiss() }
                // </wide-gray>
                HStack(spacing: 12) {
                    Captioned("按住") { WideButton("以后再说", style: .gray) { dismiss() }.showsPressed() }
                    Captioned("停用") { WideButton("以后再说", style: .gray) { dismiss() }.disabled(true) }
                }
            }
        }
    }
}

private struct RoundPale: View {
    var body: some View {
        OnPlainPage {
            HStack(spacing: 18) {
                Captioned("平时") {
                    // <round-pale>
                    RoundButton("添加", icon: Image("plus"), .pale) { add() }
                    // </round-pale>
                }
                .frame(width: 72)
                Captioned("按住") { button.showsPressed() }.frame(width: 72)
                Captioned("停用") { button.disabled(true) }.frame(width: 72)
            }
        }
    }

    private var button: some View {
        RoundButton("添加", icon: Image("plus"), .pale) { add() }
    }
}

private struct RoundClear: View {
    var body: some View {
        HStack(spacing: 18) {
            Captioned("平时") {
                // <round-clear>
                RoundButton("返回", icon: Image("chevron-left"), .clear,
                            iconSize: 24) { dismiss() }
                // </round-clear>
            }
            .frame(width: 72)
            Captioned("按住") { button.showsPressed() }.frame(width: 72)
            Captioned("停用") { button.disabled(true) }.frame(width: 72)
        }
        .padding(.horizontal, 16).padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var button: some View {
        RoundButton("返回", icon: Image("chevron-left"), .clear, iconSize: 24) { dismiss() }
    }
}

private struct MessageBar: View {
    @State var message = ""

    var body: some View {
        // <message-bar>
        HStack(spacing: 8) {
            RoundButton("照片和文件", icon: Image("plus"), .pale) { attach() }
            HStack(spacing: 8) {
                TextField("输入消息", text: $message,
                          prompt: Text("输入消息").foregroundColor(.inkSecondary))
                    .foregroundStyle(.ink).tint(.accent)
                RoundButton("发送", icon: Image("send"), .pale,
                            iconSize: 20) { send() }
                    .disabled(message.isEmpty)
            }
            .padding(.leading, 16).padding(.trailing, 1)
            .frame(minHeight: 46)
            .background(.bubble, in: Capsule())
        }
        // </message-bar>
    }
}

private struct Chips: View {
    enum Kind: CaseIterable {
        case all, media, documents

        var name: LocalizedStringKey {
            switch self {
            case .all: "全部"
            case .media: "图片与视频"
            case .documents: "文档"
            }
        }
    }

    @State var chosen: Kind?

    var body: some View {
        OnPlainPage {
            // <chips>
            HStack(spacing: 8) {
                ForEach(Kind.allCases, id: \.self) { kind in
                    Chip(kind.name, isChosen: kind == chosen) { chosen = kind }
                }
            }
            // </chips>
        }
    }
}

private struct Card: View {
    private let lastSync = "今天 09:12"

    var body: some View {
        // <card>
        CardGroup("笔记同步", note: "笔记也存在这部手机上，电脑关着也能看、能写。") {
            ValueRow("上次同步", value: lastSync)
            ActionRow("立即同步") { sync() }
        }
        // </card>
    }
}

private struct LinkRows: View {
    private enum Page: Hashable { case name, approvals, plugins }
    private let name = "小林的 iPhone"

    var body: some View {
        // <rows-link>
        CardGroup {
            LinkRow("本机名称", icon: RowIcon(Image("pencil"), .violet),
                    value: name, to: Page.name)
            LinkRow("手机审批", icon: RowIcon(Image("shield-check"), .orange),
                    count: 2, countName: "2 件待确认", to: Page.approvals)
            LinkRow("管理插件", icon: RowIcon(Image("blocks"), .blue),
                    to: Page.plugins)
        }
        // </rows-link>
    }
}

private struct ToggleRows: View {
    @State var receives = false
    @State var notifies = false

    var body: some View {
        // <rows-toggle>
        CardGroup {
            ToggleRow("自动接收文件", note: "关闭时，每次收文件前都会先问你",
                      icon: RowIcon(Image("download"), .green), isOn: $receives)
            ToggleRow("通知", icon: RowIcon(Image("bell"), .red),
                      isOn: $notifies)
        }
        // </rows-toggle>
    }
}

private struct PlainRows: View {
    var body: some View {
        // <rows-plain>
        CardGroup {
            ValueRow("助手地址", value: "localhost")
            ActionRow("重新载入聊天页") { reload() }
            ActionRow("移除这台电脑", role: .destructive) { remove() }
        }
        // </rows-plain>
    }
}

private struct LongRow: View {
    var body: some View {
        // <rows-long>
        CardGroup {
            ValueRow("笔记位置", value: "iCloud 云盘/文稿/项目资料/会议笔记")
        }
        // </rows-long>
    }
}

private struct RowStates: View {
    private enum Page: Hashable { case plugins, files }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                CardGroup { LinkRow("管理插件", icon: RowIcon(Image("blocks"), .blue), to: Page.plugins).showsPressed() }
                caption("按住")
            }
            VStack(alignment: .leading, spacing: 8) {
                // <rows-states>
                CardGroup {
                    LinkRow("已接收的文件", icon: RowIcon(Image("folder-open"), .blue),
                            to: Page.files)
                        .disabled(true)
                }
                // </rows-states>
                caption("停用")
            }
        }
    }

    private func caption(_ text: LocalizedStringKey) -> some View {
        Text(text).font(.footnote).foregroundStyle(.inkSecondary).padding(.leading, 16)
    }
}

private struct OwnPhone: View {
    var body: some View {
        // <pale-glass>
        CardGroup {
            HStack(spacing: 16) {
                Image("smartphone").resizable()
                    .frame(width: 30, height: 30)
                    .foregroundStyle(.accent)
                    .frame(width: 64, height: 64)
                    .paleGlass(in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text("小林的 iPhone").font(.title3.bold())
                        .foregroundStyle(.ink)
                    Text("这台手机").font(.subheadline)
                        .foregroundStyle(.inkSecondary)
                }
                Spacer()
            }
            .padding(18)
        }
        // </pale-glass>
    }
}

private struct Bubbles: View {
    var body: some View {
        OnPlainPage {
            // <bubbles>
            VStack(spacing: 8) {
                Text("合同放在共享文件夹了")
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .background(.bubble, in: .bubble(isMine: false))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("收到，晚上打印")
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .paleGlass(in: .bubble(isMine: true))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .foregroundStyle(.ink)
            // </bubbles>
        }
    }
}

private struct OverPicture: View {
    var body: some View {
        Color.clear.frame(height: 172)
            .background { Image("sunset").resizable().scaledToFill() }
            .clipShape(RoundedRectangle(cornerRadius: CardGroupMetrics.corner, style: .continuous))
            .overlay(alignment: .top) {
                // <clear-glass>
                HStack {
                    RoundButton("返回", icon: Image("chevron-left"), .clear,
                                iconSize: 24) { dismiss() }
                    Spacer()
                    Text("海边日落").font(.headline).foregroundStyle(.ink)
                        .padding(.horizontal, 18).frame(height: 44)
                        .clearGlass(in: Capsule())
                    Spacer()
                    RoundButton("添加", icon: Image("plus"), .clear) { add() }
                }
                .padding(14)
                // </clear-glass>
            }
    }
}

/// How an app begins with the kit. The page prints this code without a picture; it stands here so that it is compiled.
private struct FirstApp: App {
    private struct HomePage: View {
        var body: some View {
            // <first-page>
            ScrollView {
                VStack(spacing: CardGroupMetrics.spacing) {
                    CardGroup("笔记同步") {
                        ActionRow("立即同步") { sync() }
                    }
                    WideButton("添加电脑", icon: Image("plus")) { add() }
                }
                .padding(.horizontal, CardGroupMetrics.margin)
            }
            .background(.groupedPage)
            // </first-page>
        }
    }

    var body: some Scene {
        // <first-theme>
        WindowGroup { HomePage().theme(.green) }
        // </first-theme>
    }
}
