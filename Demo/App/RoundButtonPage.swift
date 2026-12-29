import AloongPlanetUI
import SwiftUI

struct RoundButtonPage: View {
    @State private var message = ""

    var body: some View {
        Page(title: "圆形按钮", basis: "44×44，是 Apple 界面指南里 iOS 控件的默认大小。透明玻璃浮在内容上，另一种放在页面上。") {
            Item("透明玻璃，浮在内容上") {
                Color.clear.frame(height: 172)
                    .background { Image("sunset").resizable().scaledToFill().accessibilityLabel("海边日落") }
                    .clipShape(RoundedRectangle(cornerRadius: CardGroupMetrics.corner, style: .continuous))
                    .overlay(alignment: .top) {
                        HStack {
                            RoundButton("返回", icon: Image("chevron-left"), .clear, iconSize: 24) {}
                            Spacer()
                            RoundButton("更多", icon: Image("ellipsis"), .clear) {}
                        }
                        .padding(14)
                    }
            }
            Item("透明玻璃") { states("打字", icon: "keyboard", .clear) }
            Item("放在页面上") { PlainPiece { states("添加", icon: "plus", .pale) } }
            Item("用在页头") {
                HStack(spacing: 8) {
                    RoundButton("返回", icon: Image("chevron-left"), .clear, iconSize: 24) {}
                    Text("管理插件").font(.headline).foregroundStyle(.ink).frame(maxWidth: .infinity)
                    Color.clear.frame(width: 44, height: 44)
                }
            }
            Item("用在输入栏") { PlainPiece { messageBar } }
        }
    }

    /// One button as it is, held down, and switched off.
    private func states(_ name: LocalizedStringKey, icon: String, _ ground: RoundButtonStyle.Ground) -> some View {
        HStack(spacing: 18) {
            Captioned("平时") { RoundButton(name, icon: Image(icon), ground) {} }.frame(width: 72)
            Captioned("按住") { RoundButton(name, icon: Image(icon), ground) {}.showsPressed() }.frame(width: 72)
            Captioned("停用") { RoundButton(name, icon: Image(icon), ground) {}.disabled(true) }.frame(width: 72)
        }
    }

    private var messageBar: some View {
        HStack(spacing: 8) {
            RoundButton("照片和文件", icon: Image("plus"), .pale) {}
            HStack(spacing: 8) {
                TextField("输入消息", text: $message, prompt: Text("输入消息").foregroundColor(.inkSecondary))
                    .foregroundStyle(.ink).tint(.accent)
                RoundButton("发送", icon: Image("send"), .pale, iconSize: 20) { message = "" }.disabled(message.isEmpty)
            }
            .padding(.leading, 16).padding(.trailing, 1).frame(minHeight: 46)
            .background(.bubble, in: Capsule(style: .circular))
        }
    }
}
