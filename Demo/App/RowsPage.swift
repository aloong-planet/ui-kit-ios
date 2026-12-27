import AloongPlanetUI
import SwiftUI

struct RowsPage: View {
    @AppStorage("name") private var name = "小林的 iPhone"
    @State private var receives = true
    @State private var notifies = false

    var body: some View {
        Page(title: "带图标的行", basis: "行高和标题的位置照 iPhone“设置”。") {
            Item("进入下一页，可以带内容或计数") {
                CardGroup {
                    LinkRow("本机名称", icon: RowIcon(Image("pencil"), .violet), value: name, to: DemoPage.name)
                    LinkRow("手机审批", icon: RowIcon(Image("shield-check"), .orange), count: 2, countName: "2 件待确认", to: DemoPage.empty)
                    LinkRow("管理插件", icon: RowIcon(Image("blocks"), .blue), to: DemoPage.plugins)
                }
            }
            Item("开关，可以带一行说明") {
                CardGroup {
                    ToggleRow("自动接收文件", note: "关闭时，每次收文件前都会先问你", icon: RowIcon(Image("download"), .green), isOn: $receives)
                    ToggleRow("通知", icon: RowIcon(Image("bell"), .red), isOn: $notifies)
                }
            }
            Item("不带图标：内容、操作、危险操作") {
                CardGroup {
                    ValueRow("助手地址", value: "localhost")
                    ActionRow("重新载入聊天页") {}
                    ActionRow("移除这台电脑", role: .destructive) {}
                }
            }
            Item("内容太长，换到下一行") {
                CardGroup { ValueRow("笔记位置", value: "iCloud 云盘/文稿/项目资料/会议笔记") }
            }
            Item("按住的样子，停用的样子") {
                CardGroup {
                    LinkRow("管理插件", icon: RowIcon(Image("blocks"), .blue), to: DemoPage.plugins).showsPressed()
                    LinkRow("已接收的文件", icon: RowIcon(Image("folder-open"), .blue), to: DemoPage.empty).disabled(true)
                }
            }
        }
    }
}
