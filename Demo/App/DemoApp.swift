import AloongPlanetUI
import SwiftUI

@main
struct DemoApp: App {
    @AppStorage("theme") private var theme = Theme.purple
    @AppStorage("appearance") private var appearance = Appearance.system
    @State private var path = Self.start

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $path) {
                HomePage(theme: $theme, appearance: $appearance)
                    .navigationDestination(for: DemoPage.self) { $0.view }
            }
            .theme(theme)
            .environment(\.switchAppearance, SwitchAppearance { appearance = $0 == .dark ? .light : .dark })
            .preferredColorScheme(appearance.colorScheme)
            .task { await Pictures.drawIfAsked() }
        }
    }

    /// The page to begin at, for screenshots: `-page rows`
    private static var start: [DemoPage] {
        UserDefaults.standard.string(forKey: "page").flatMap(DemoPage.init).map { [$0] } ?? []
    }
}

enum DemoPage: String, Hashable {
    case colors, paleGlass, cardGroup, rows, roundButton
    case deviceSettings, helperSettings, plugins, name, empty

    @MainActor @ViewBuilder var view: some View {
        switch self {
        case .colors: ColorsPage()
        case .paleGlass: PaleGlassPage()
        case .cardGroup: CardGroupPage()
        case .rows: RowsPage()
        case .roundButton: RoundButtonPage()
        case .deviceSettings: DeviceSettingsPage()
        case .helperSettings: HelperSettingsPage()
        case .plugins: EmptyPage(title: "管理插件")
        case .name: NamePage()
        case .empty: EmptyPage(title: "下一页")
        }
    }
}

extension Theme {
    var name: LocalizedStringKey {
        switch self {
        case .purple: "紫色"
        case .green: "绿色"
        }
    }
}

enum Appearance: String, CaseIterable {
    case system, light, dark

    var name: LocalizedStringKey {
        switch self {
        case .system: "跟随系统"
        case .light: "浅色"
        case .dark: "深色"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Changes from the color scheme that is shown to the other one.
struct SwitchAppearance: Sendable {
    let from: @MainActor @Sendable (ColorScheme) -> Void

    init(from: @escaping @MainActor @Sendable (ColorScheme) -> Void = { _ in }) { self.from = from }
}

extension EnvironmentValues {
    @Entry var switchAppearance = SwitchAppearance()
}
