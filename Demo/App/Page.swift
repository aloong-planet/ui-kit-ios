import AloongPlanetUI
import SwiftUI

/// The name of a screen that was not opened from another one.
struct LargeTitle: View {
    private let title: LocalizedStringKey

    init(_ title: LocalizedStringKey) { self.title = title }

    var body: some View {
        Text(title).font(.largeTitle.bold()).foregroundStyle(.ink)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .padding(.leading, 4).padding(.top, 6)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A screen that was opened from another one: its name between the way back and the switch between light and dark, over
/// what scrolls under them. A sample of a screen that has a large title goes without the name.
struct Page<Content: View>: View {
    var title: LocalizedStringKey?
    /// The first line, about where the part's look comes from
    var basis: LocalizedStringKey?
    var spacing: CGFloat = 28
    @ViewBuilder let content: Content
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.switchAppearance) private var switchAppearance

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacing) {
                if let basis { Text(basis).font(.subheadline).foregroundStyle(.inkSecondary) }
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, CardGroupMetrics.margin).padding(.top, 12).padding(.bottom, 32)
        }
        .safeAreaInset(edge: .top, spacing: 0) { head }
        .scrollDismissesKeyboard(.interactively)
        .background(.groupedPage)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var head: some View {
        HStack(spacing: 8) {
            RoundButton("返回", icon: Image("chevron-left"), .clear, iconSize: 24) { dismiss() }
            if let title {
                Text(title).font(.headline).foregroundStyle(.ink).lineLimit(1).minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity)
                    .accessibilityAddTraits(.isHeader)
            } else {
                Spacer()
            }
            RoundButton("切换浅色和深色", icon: Image("sun-moon"), .clear) { switchAppearance.from(colorScheme) }
        }
        .padding(.horizontal, 16).padding(.bottom, 8)
        .background {
            // What scrolls goes out of sight under the head.
            LinearGradient(stops: [.init(color: .groupedPage, location: 0.7), .init(color: .groupedPage.opacity(0), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .padding(.bottom, -16).ignoresSafeArea(edges: .top).allowsHitTesting(false)
        }
    }
}

/// One thing on a page of the demo, with what it shows over it.
struct Item<Content: View>: View {
    private let caption: LocalizedStringKey
    private let content: Content

    init(_ caption: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.caption = caption
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(caption).font(.footnote).foregroundStyle(.inkSecondary).accessibilityAddTraits(.isHeader)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Choices beside each other. When they are wider than the screen, as with large text, they scroll sideways.
struct Choices<Choice: Hashable>: View {
    let choices: [Choice]
    let name: (Choice) -> LocalizedStringKey
    @Binding var chosen: Choice

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(choices, id: \.self) { choice in
                    Chip(name(choice), isChosen: choice == chosen) { chosen = choice }
                }
            }
        }
    }
}

/// A piece of a screen whose content lies on it directly: white in light. In dark it is as dark as the page around it.
struct PlainPiece<Content: View>: View {
    @ViewBuilder let content: Content
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(colorScheme == .dark ? 0 : 16)
            .background(.plainPage, in: RoundedRectangle(cornerRadius: CardGroupMetrics.corner, style: .continuous))
    }
}

/// Going back by a swipe, which the system takes away together with its own bar. Stands behind the first screen of a stack.
struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Host { Host() }
    func updateUIViewController(_ host: Host, context: Context) {}

    final class Host: UIViewController, UIGestureRecognizerDelegate {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            navigationController?.interactivePopGestureRecognizer?.delegate = self
        }

        func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
            (navigationController?.viewControllers.count ?? 0) > 1
        }

        /// A swipe that starts at the edge goes back; it does not scroll the page.
        func gestureRecognizer(_ gesture: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool { true }
    }
}
