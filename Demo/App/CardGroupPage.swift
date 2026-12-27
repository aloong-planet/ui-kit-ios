import AloongPlanetUI
import SwiftUI

struct CardGroupPage: View {
    @State private var lastSync = "今天 09:12"

    var body: some View {
        Page(title: "分组卡片", basis: "圆角和左右边距照 iPhone“设置”。") {
            Item("名称、卡片和说明") {
                CardGroup("笔记同步", note: "笔记也存在这部手机上，电脑关着也能看、能写。") {
                    ValueRow("上次同步", value: lastSync)
                    ActionRow("立即同步") { lastSync = "刚刚" }
                }
                .padding(.top, -8)
            }
            Item("只有一行") {
                CardGroup { LinkRow("通用", icon: RowIcon(Image("settings"), .gray), to: DemoPage.empty) }
            }
            Item("两组相邻") {
                VStack(spacing: CardGroupMetrics.spacing) {
                    CardGroup {
                        LinkRow("通知", icon: RowIcon(Image("bell"), .red), to: DemoPage.empty)
                        LinkRow("声音", icon: RowIcon(Image("volume-2"), .rose), to: DemoPage.empty)
                    }
                    CardGroup { LinkRow("关于", icon: RowIcon(Image("info"), .teal), to: DemoPage.empty) }
                }
            }
        }
    }
}
