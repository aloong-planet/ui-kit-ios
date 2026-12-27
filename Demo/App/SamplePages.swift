import AloongPlanetUI
import SwiftUI

/// The settings of an app that sends files between a person's devices.
struct DeviceSettingsPage: View {
    @AppStorage("name") private var name = "小林的 iPhone"
    @State private var receives = false

    var body: some View {
        Page(spacing: CardGroupMetrics.spacing) {
            LargeTitle("设置").padding(.vertical, -10)
            OwnDevice(name: name, note: "这台手机 · 192.168.1.23")
            CardGroup(note: "文本消息始终自动接收。只有打开 App 时才能接收，已经开始的传输，切到其他 App 后会继续。") {
                LinkRow("本机名称", icon: RowIcon(Image("pencil"), .violet), value: name, to: DemoPage.name)
                ToggleRow("自动接收文件", note: "关闭时，每次收文件前都会先问你", icon: RowIcon(Image("download"), .green), isOn: $receives)
                LinkRow("已接收的文件", icon: RowIcon(Image("folder-open"), .blue), value: "“文件”App", to: DemoPage.empty)
            }
        }
    }
}

/// The settings of an app that answers questions with the help of a computer.
struct HelperSettingsPage: View {
    var body: some View {
        Page(spacing: CardGroupMetrics.spacing) {
            LargeTitle("设置").padding(.vertical, -10)
            CardGroup(note: "需要你点头的操作，都在「手机审批」里等着，确认后才会做。") {
                LinkRow("手机审批", icon: RowIcon(Image("shield-check"), .violet), count: 1, countName: "1 件待确认", to: DemoPage.empty)
                LinkRow("管理插件", icon: RowIcon(Image("blocks"), .blue), to: DemoPage.plugins)
            }
            CardGroup("笔记同步", note: "笔记也存在这部手机上，电脑关着也能看、能写。改动经 iCloud 往来，在电脑的「设置 › 笔记同步」里可以关掉。") {
                ValueRow("上次同步", value: "今天 09:12")
            }
            CardGroup("连接", note: "重新载入会结束正在进行的对话。") {
                ValueRow("助手地址", value: "localhost")
                ActionRow("重新载入聊天页") {}
            }
        }
    }
}

/// What asks before files are taken in: the main action, and the gray one under it.
struct OfferSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Image("monitor").resizable().frame(width: 30, height: 30).foregroundStyle(.onAccentSolid)
                    .frame(width: 60, height: 60)
                    .background(TileColor.blue.color, in: Circle())
                    .accessibilityHidden(true)
                Text("办公室 PC 想发送 2 个文件").font(.headline).foregroundStyle(.ink).padding(.top, 13)
                Text("共 38.6 MB").font(.subheadline).foregroundStyle(.inkSecondary).padding(.top, 3)
                VStack(spacing: 0) {
                    file("报价单.pdf", "file-text", .red)
                    Rectangle().fill(.line).frame(height: 1).padding(.horizontal, 14)
                    file("平面图.zip", "file-archive", .orange)
                }
                .background(.well, in: RoundedRectangle(cornerRadius: CardGroupMetrics.corner, style: .continuous))
                .padding(.top, 16)
                WideButton("接收") { dismiss() }.padding(.top, 16)
                WideButton("拒绝", style: .gray) { dismiss() }.padding(.top, 10)
            }
            .padding(.horizontal, 20).padding(.top, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents(dynamicTypeSize > .xxxLarge ? [.large] : [.height(416)])
        .presentationBackground(.card)
    }

    private func file(_ name: String, _ icon: String, _ tile: TileColor) -> some View {
        HStack(spacing: 12) {
            Image(icon).resizable().frame(width: 22, height: 22).foregroundStyle(.onAccentSolid)
                .frame(width: 40, height: 40)
                .background(tile.color, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)
            Text(verbatim: name).font(.subheadline.weight(.semibold)).foregroundStyle(.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14).frame(minHeight: 60)
    }
}

/// Where the row with the phone's name leads: the row shows what is typed here, on a second line when it is long.
struct NamePage: View {
    @AppStorage("name") private var name = "小林的 iPhone"

    var body: some View {
        Page(title: "本机名称") {
            CardGroup(note: "改长一点再返回，可以看到那一行怎么换行。") {
                TextField("本机名称", text: $name).foregroundStyle(.ink).tint(.accent)
                    .padding(.horizontal, 16).frame(minHeight: 52)
            }
        }
    }
}

/// Where the other rows lead.
struct EmptyPage: View {
    let title: LocalizedStringKey

    var body: some View {
        Page(title: title, basis: "这一页只是用来看进入和返回，没有内容。") {}
    }
}
