import SwiftUI

// MARK: Round

/// A round button of 44 points around an icon.
///
///     Button { … } label: { Image("plus").resizable().frame(width: 22, height: 22) }
///         .buttonStyle(.round(.pale))
///
/// `RoundButton` does the same and makes sure that the button has a name.
public struct RoundButtonStyle: ButtonStyle {
    public enum Ground: Sendable {
        /// Clear glass, for a button that floats over content, such as the way back at the head of a screen.
        case clear
        /// Pale violet, or gray in green, for a button that lies on the screen's ground.
        case pale
    }

    private let ground: Ground

    public init(_ ground: Ground) { self.ground = ground }

    public func makeBody(configuration: Configuration) -> some View {
        RoundFace(ground: ground, label: configuration.label, isPressed: configuration.isPressed)
    }
}

extension ButtonStyle where Self == RoundButtonStyle {
    public static func round(_ ground: RoundButtonStyle.Ground) -> RoundButtonStyle { RoundButtonStyle(ground) }
}

private struct RoundFace<Label: View>: View {
    let ground: RoundButtonStyle.Ground
    let label: Label
    let isPressed: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.showsPressed) private var showsPressed
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let isHeld = isPressed || showsPressed
        let face = label
            .foregroundStyle(!isEnabled ? .inkFaint : ground == .pale ? .accent : .ink)
            .frame(width: 44, height: 44)
            .background { if isHeld && reduceMotion { Circle().fill(.black.opacity(0.06)) } }
        Group {
            switch ground {
            case .clear: face.clearGlass(in: Circle())
            case .pale where isEnabled: face.evenGround(.accentPale, line: Palette.accentPaleLine, in: Circle())
            case .pale: face.background(.well, in: Circle())
            }
        }
        .contentShape(Circle())
        .scaleEffect(isHeld && !reduceMotion ? 1.07 : 1)
        .animation(.settling, value: isHeld)
    }
}

/// A round button of 44 points with an icon and a name, which VoiceOver says and which is shown large when a person who
/// reads at an accessibility size holds the button.
public struct RoundButton: View {
    private let name: LocalizedStringKey
    private let icon: Image
    private let ground: RoundButtonStyle.Ground
    private let iconSize: CGFloat
    private let action: () -> Void

    public init(_ name: LocalizedStringKey, icon: Image, _ ground: RoundButtonStyle.Ground, iconSize: CGFloat = 22,
                action: @escaping () -> Void) {
        self.name = name
        self.icon = icon
        self.ground = ground
        self.iconSize = iconSize
        self.action = action
    }

    public var body: some View {
        Button(action: action) { icon.resizable().frame(width: iconSize, height: iconSize) }
            .buttonStyle(.round(ground))
            .accessibilityLabel(name)
            .accessibilityShowsLargeContentViewer { Label { Text(name) } icon: { icon } }
    }
}

// MARK: Wide

/// A button as wide as its place, 50 points high: the main action of a screen, or the gray one beside it.
public struct WideButtonStyle: ButtonStyle {
    enum Kind { case main, gray }

    let kind: Kind

    public func makeBody(configuration: Configuration) -> some View {
        WideFace(kind: kind, label: configuration.label, isPressed: configuration.isPressed)
    }
}

extension ButtonStyle where Self == WideButtonStyle {
    /// The one main action of a screen, on the deeper pale violet or on solid green.
    public static var main: WideButtonStyle { WideButtonStyle(kind: .main) }
    /// Another action, beside the main one.
    public static var gray: WideButtonStyle { WideButtonStyle(kind: .gray) }
}

private struct WideFace<Label: View>: View {
    let kind: WideButtonStyle.Kind
    let label: Label
    let isPressed: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.showsPressed) private var showsPressed
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let isHeld = isPressed || showsPressed, isMain = kind == .main && isEnabled
        let shape = RoundedRectangle(cornerRadius: 25, style: .circular)
        let face = label
            .labelStyle(WideLabelStyle())
            .textSize(.body, .semibold)
            .multilineTextAlignment(.center)
            .foregroundStyle(!isEnabled ? Palette.inkFaint : isMain ? Palette.onMain : Palette.ink)
            .padding(.horizontal, 20).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 50)
        Group {
            if isMain { face.paleGlass(.main, in: shape) } else { face.background(.well, in: shape) }
        }
        .contentShape(shape)
        .colorMultiply(isHeld ? Color(white: 0.94) : .white)
        .scaleEffect(isHeld && !reduceMotion ? 1.015 : 1)
        .animation(.settling, value: isHeld)
    }
}

private struct WideLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.icon
            configuration.title
        }
    }
}

/// The main action of a screen, or the gray one beside it, with an icon before its words if it has one.
public struct WideButton: View {
    private let title: LocalizedStringKey
    private let icon: Image?
    private let style: WideButtonStyle
    private let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var iconSize = 20.0

    public init(_ title: LocalizedStringKey, icon: Image? = nil, style: WideButtonStyle = .main, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.style = style
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            if let icon {
                Label { Text(title) } icon: { icon.resizable().frame(width: iconSize, height: iconSize) }
            } else {
                Text(title)
            }
        }
        .buttonStyle(style)
    }
}

// MARK: Choice

/// One of a row of choices, of which one is chosen.
public struct Chip: View {
    private let title: LocalizedStringKey
    private let isChosen: Bool
    private let action: () -> Void

    public init(_ title: LocalizedStringKey, isChosen: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isChosen = isChosen
        self.action = action
    }

    public var body: some View {
        Button(action: action) { Text(title) }
            .buttonStyle(ChipStyle(isChosen: isChosen))
            .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

private struct ChipStyle: ButtonStyle {
    let isChosen: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .textSize(.subheadline, .semibold)
            .foregroundStyle(isChosen ? .accent : .ink)
            .padding(.horizontal, 15).padding(.vertical, 8)
            .background {
                if isChosen {
                    Color.clear.paleGlass(in: Capsule(style: .circular)).background(.card, in: Capsule(style: .circular))
                } else {
                    Capsule(style: .circular).fill(configuration.isPressed ? .line : .well)
                }
            }
            // 36 points high to the eye, 44 to the finger
            .padding(.vertical, 4)
            .contentShape(Rectangle())
            .animation(.easeOut(duration: 0.2), value: isChosen)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

// MARK: Held down

extension View {
    /// Draws the kit's buttons and rows inside the view as if a finger held them down, for a preview or a screenshot.
    public func showsPressed(_ showsPressed: Bool = true) -> some View { environment(\.showsPressed, showsPressed) }
}

extension EnvironmentValues {
    @Entry var showsPressed = false
}

extension Animation {
    /// Quick at first and slow at the end, without going past it.
    static let settling = Animation.timingCurve(0.22, 1, 0.36, 1, duration: 0.26)
}
