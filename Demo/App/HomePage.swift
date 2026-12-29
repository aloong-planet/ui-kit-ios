import AloongPlanetUI
import SwiftUI

struct HomePage: View {
    @Binding var theme: Theme
    @Binding var appearance: Appearance
    @State private var showsOffer = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CardGroupMetrics.spacing) {
                LargeTitle("iPhone 组件")
                VStack(spacing: 0) {
                    Choices(choices: Theme.allCases, name: \.name, chosen: $theme)
                    Choices(choices: Appearance.allCases, name: \.name, chosen: $appearance)
                }
                .padding(.top, -14)
                CardGroup("组件", note: "每一页都能真的按、开关和输入。右上角的按钮切换浅色和深色。") {
                    LinkRow("颜色", icon: RowIcon(Image("palette"), .violet), to: DemoPage.colors)
                    LinkRow("主题色的用法", icon: RowIcon(Image("droplets"), .blue), to: DemoPage.paleGlass)
                    LinkRow("分组卡片", icon: RowIcon(Image("square-stack"), .gray), to: DemoPage.cardGroup)
                    LinkRow("带图标的行", icon: RowIcon(Image("layout-list"), .green), to: DemoPage.rows)
                    LinkRow("圆形按钮", icon: RowIcon(Image("circle-plus"), .orange), to: DemoPage.roundButton)
                }
                CardGroup("用在界面里", note: "内容都是编的。") {
                    LinkRow("设置页，有本机卡片", icon: RowIcon(Image("smartphone"), .violet), to: DemoPage.deviceSettings)
                    LinkRow("设置页，有计数和分组名", icon: RowIcon(Image("settings"), .gray), to: DemoPage.helperSettings)
                    LinkRow("收到文件时的弹窗", icon: RowIcon(Image("inbox"), .teal)) { showsOffer = true }
                }
            }
            .padding(.horizontal, CardGroupMetrics.margin).padding(.bottom, 32)
        }
        .background(.groupedPage)
        .background { SwipeBack() }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showsOffer) { OfferSheet() }
    }
}
