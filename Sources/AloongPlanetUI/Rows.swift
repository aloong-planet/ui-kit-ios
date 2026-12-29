import SwiftUI

/// The icon of a row: white, on a tile of its color.
public struct RowIcon {
    let image: Image
    let tile: TileColor

    /// - Parameter image: Drawn in one color and at any size: a template image from an asset catalog, best as a vector.
    public init(_ image: Image, _ tile: TileColor) {
        self.image = image
        self.tile = tile
    }
}

/// A row that leads to another screen. It can say what is set there, or how many things wait there.
public struct LinkRow<Page: Hashable>: View {
    private enum Target {
        case page(Page)
        case action(() -> Void)
    }

    private let label: RowLabel<RowArrow>
    private let target: Target

    /// A row that goes to a value of the `NavigationStack` around it.
    public init(_ title: LocalizedStringKey, note: LocalizedStringKey? = nil, icon: RowIcon? = nil, value: String? = nil,
                count: Int = 0, countName: LocalizedStringKey? = nil, to page: Page) {
        label = RowLabel(title: title, note: note, icon: icon, value: value) { RowArrow(count: count, countName: countName) }
        target = .page(page)
    }

    public var body: some View {
        let label = label.rowFrame(hasIcon: label.icon != nil)
        Group {
            switch target {
            case .page(let page): NavigationLink(value: page) { label }
            case .action(let action): Button(action: action) { label }
            }
        }
        .buttonStyle(RowButtonStyle())
    }
}

extension LinkRow where Page == Never {
    /// A row that opens something in a way of the app's own.
    /// - Parameters:
    ///   - count: Things that wait there. Zero is not shown.
    ///   - countName: What VoiceOver says for the count, such as "2 waiting".
    public init(_ title: LocalizedStringKey, note: LocalizedStringKey? = nil, icon: RowIcon? = nil, value: String? = nil,
                count: Int = 0, countName: LocalizedStringKey? = nil, action: @escaping () -> Void) {
        label = RowLabel(title: title, note: note, icon: icon, value: value) { RowArrow(count: count, countName: countName) }
        target = .action(action)
    }
}

/// A row that does something at once. With the role `.destructive` its words are red.
public struct ActionRow: View {
    private let label: RowLabel<EmptyView>
    private let role: ButtonRole?
    private let action: () -> Void

    public init(_ title: LocalizedStringKey, icon: RowIcon? = nil, role: ButtonRole? = nil, action: @escaping () -> Void) {
        label = RowLabel(title: title, titleColor: role == .destructive ? .danger : .accent, icon: icon) { EmptyView() }
        self.role = role
        self.action = action
    }

    public var body: some View {
        Button(role: role, action: action) { label.rowFrame(hasIcon: label.icon != nil) }.buttonStyle(RowButtonStyle())
    }
}

/// A row with a switch.
public struct ToggleRow: View {
    private let label: RowLabel<EmptyView>
    @Binding private var isOn: Bool

    public init(_ title: LocalizedStringKey, note: LocalizedStringKey? = nil, icon: RowIcon? = nil, isOn: Binding<Bool>) {
        label = RowLabel(title: title, note: note, icon: icon) { EmptyView() }
        _isOn = isOn
    }

    public var body: some View {
        Toggle(isOn: $isOn) { label.padding(.trailing, 6) }
            .tint(Palette.switchedOn)
            .rowFrame(hasIcon: label.icon != nil)
    }
}

/// A row that only says something: its name, and what it is. They stand on one line if there is room.
public struct ValueRow: View {
    private let label: RowLabel<EmptyView>

    public init(_ title: LocalizedStringKey, note: LocalizedStringKey? = nil, icon: RowIcon? = nil, value: String) {
        label = RowLabel(title: title, note: note, icon: icon, value: value) { EmptyView() }
    }

    public var body: some View {
        label.rowFrame(hasIcon: label.icon != nil).accessibilityElement(children: .combine)
    }
}

// MARK: What the rows are made of

/// The icon, the words and what stands at the end of a row.
struct RowLabel<End: View>: View {
    let title: LocalizedStringKey
    let note: LocalizedStringKey?
    let titleColor: Color
    let icon: RowIcon?
    let value: String?
    let end: End
    @ScaledMetric(relativeTo: .largeTitle) private var scale = 1.0
    @Environment(\.isEnabled) private var isEnabled

    init(title: LocalizedStringKey, note: LocalizedStringKey? = nil, titleColor: Color = .ink, icon: RowIcon? = nil,
         value: String? = nil, @ViewBuilder end: () -> End) {
        self.title = title
        self.note = note
        self.titleColor = titleColor
        self.icon = icon
        self.value = value
        self.end = end()
    }

    var body: some View {
        HStack(spacing: 0) {
            if let icon {
                icon.image.resizable().frame(width: 18 * scale, height: 18 * scale)
                    .foregroundStyle(.onAccentSolid)
                    .frame(width: RowFrame.tile * scale, height: RowFrame.tile * scale)
                    .background(icon.tile.color, in: RoundedRectangle(cornerRadius: 9 * scale, style: .continuous))
                    .accessibilityHidden(true)
                    .padding(.trailing, RowFrame.gap)
            }
            words.frame(maxWidth: .infinity, alignment: .leading)
            end
        }
        .opacity(isEnabled ? 1 : 0.5)
    }

    @ViewBuilder private var words: some View {
        if let value {
            let said = Text(verbatim: value).textSize(.body).foregroundStyle(.inkSecondary)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    names.fixedSize()
                    Spacer(minLength: RowFrame.gap)
                    said.fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    names
                    said.fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            names
        }
    }

    private var names: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).textSize(.body).foregroundStyle(titleColor)
            if let note { Text(note).textSize(.footnote).foregroundStyle(.inkSecondary) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// The end of a row that leads on: how many things wait there, and an arrow.
struct RowArrow: View {
    let count: Int
    let countName: LocalizedStringKey?
    @ScaledMetric(relativeTo: .largeTitle) private var scale = 1.0
    @ScaledMetric(relativeTo: .footnote) private var badge = 22.0

    var body: some View {
        HStack(spacing: 6) {
            if count > 0 {
                Text(verbatim: "\(count)").font(.footnote.bold()).foregroundStyle(Palette.onCount)
                    .padding(.horizontal, 7).frame(minWidth: badge, minHeight: badge)
                    .background(Palette.count, in: Capsule(style: .circular))
                    .accessibilityLabel(countName.map { Text($0) } ?? Text(verbatim: "\(count)"))
            }
            ArrowShape()
                .stroke(.inkFaint, style: StrokeStyle(lineWidth: 2 * 19 / 24 * scale, lineCap: .round, lineJoin: .round))
                .frame(width: 19 * scale, height: 19 * scale)
                .flipsForRightToLeftLayoutDirection(true)
                .accessibilityHidden(true)
        }
        .padding(.leading, count > 0 ? RowFrame.gap : 6)
        // The arrow has some empty room of its own at its end.
        .padding(.trailing, -4)
    }
}

/// The arrow at the end of a row: Lucide's chevron-right, which is drawn on a square of 24.
private struct ArrowShape: Shape {
    func path(in rect: CGRect) -> Path {
        let unit = rect.width / 24
        return Path { path in
            path.move(to: CGPoint(x: 9 * unit, y: 6 * unit))
            path.addLine(to: CGPoint(x: 15 * unit, y: 12 * unit))
            path.addLine(to: CGPoint(x: 9 * unit, y: 18 * unit))
        }
    }
}

/// The height and the edges of a row, and the line over it, which begins where its words do.
struct RowFrame: ViewModifier {
    static let tile: CGFloat = 30, gap: CGFloat = 14
    let hasIcon: Bool
    @ScaledMetric(relativeTo: .largeTitle) private var scale = 1.0

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 16).padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52)
            .contentShape(Rectangle())
            .overlay(alignment: .top) {
                Rectangle().fill(.line).frame(height: 1)
                    .padding(.leading, 16 + (hasIcon ? Self.tile * scale + Self.gap : 0))
                    .offset(y: -1)
                    .allowsHitTesting(false)
            }
    }
}

extension View {
    func rowFrame(hasIcon: Bool) -> some View { modifier(RowFrame(hasIcon: hasIcon)) }
}

/// A row that can be pressed. While it is, its ground is darker than the page.
private struct RowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        RowFace(label: configuration.label, isPressed: configuration.isPressed)
    }
}

private struct RowFace<Label: View>: View {
    let label: Label
    let isPressed: Bool
    @Environment(\.showsPressed) private var showsPressed

    var body: some View {
        let isHeld = isPressed || showsPressed
        label
            .background(isHeld ? Palette.press : .clear)
            .animation(.easeOut(duration: 0.15), value: isHeld)
    }
}
