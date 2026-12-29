import SwiftUI

extension View {
    /// Puts clear glass behind the view, for a control that floats over what scrolls under it: blurred content, a light
    /// along the rim and a shadow around it. The kit draws it itself, so that it looks the same on every version of iOS.
    public func clearGlass(in shape: some InsettableShape) -> some View {
        background {
            ZStack {
                // The system's blur washes colors out: they get back what they had.
                shape.fill(.ultraThinMaterial).saturation(1.9)
                shape.fill(LinearGradient(colors: [Glass.top, Glass.bottom], startPoint: .top, endPoint: .bottom)
                    .shadow(.inner(color: Glass.rimFaint, radius: 7, y: -8)))
                GlassRim(shape: shape)
            }
        }
        .background { GlassShadow(shape: shape) }
    }
}

private enum Glass {
    // Where purple's glass and its shadow have a touch of violet, green's are gray and as light.
    static let top = Color(purple: ColorPair(light: RGBA(0xFFFFFF, 0.72), dark: RGBA(0x80819A, 0.19)),
                           green: ColorPair(light: RGBA(0xFFFFFF, 0.72), dark: RGBA(0x848484, 0.19)))
    static let bottom = Color(purple: ColorPair(light: RGBA(0xFFFFFF, 0.42), dark: RGBA(0x2C2D3A, 0.28)),
                              green: ColorPair(light: RGBA(0xFFFFFF, 0.42), dark: RGBA(0x2E2E2E, 0.28)))
    static let rimBright = Color(ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0xFFFFFF, 0.42)))
    static let rimFaint = Color(ColorPair(light: RGBA(0xFFFFFF, 0.30), dark: RGBA(0xFFFFFF, 0.05)))
    static let hairline = Color(purple: ColorPair(light: RGBA(0x322E46, 0.12), dark: RGBA(0xFFFFFF, 0.09)),
                                green: ColorPair(light: RGBA(0x323232, 0.12), dark: RGBA(0xFFFFFF, 0.09)))
    static let shadowFar = Color(purple: ColorPair(light: RGBA(0x322C4A, 0.16), dark: RGBA(0x000000, 0.50)),
                                 green: ColorPair(light: RGBA(0x313131, 0.16), dark: RGBA(0x000000, 0.50)))
    static let shadowNear = Color(purple: ColorPair(light: RGBA(0x322C4A, 0.08), dark: RGBA(0x000000, 0.35)),
                                  green: ColorPair(light: RGBA(0x313131, 0.08), dark: RGBA(0x000000, 0.35)))
}

/// The light along the rim, brightest at the upper left and the lower right.
private struct GlassRim<S: InsettableShape>: View {
    let shape: S

    var body: some View {
        GeometryReader { place in
            // The gradient's line runs at 150 degrees, clockwise from straight up, from one corner of the frame to the other.
            let width = max(place.size.width, 1), height = max(place.size.height, 1)
            let x = sin(150 * Double.pi / 180), y = -cos(150 * Double.pi / 180)
            let half = (abs(width * x) + abs(height * y)) / 2
            shape.strokeBorder(
                LinearGradient(stops: [.init(color: Glass.rimBright, location: 0), .init(color: Glass.rimFaint, location: 0.32),
                                       .init(color: Glass.rimFaint, location: 0.66), .init(color: Glass.rimBright, location: 1)],
                               startPoint: UnitPoint(x: 0.5 - x * half / width, y: 0.5 - y * half / height),
                               endPoint: UnitPoint(x: 0.5 + x * half / width, y: 0.5 + y * half / height)),
                lineWidth: 1.2)
        }
    }
}

/// The shadow and the hairline, only around the pane: what is seen through the pane is not darkened by them.
private struct GlassShadow<S: InsettableShape>: View {
    let shape: S

    var body: some View {
        shape.fill(.black)
            .shadow(color: Glass.shadowNear, radius: 1, y: 1)
            .shadow(color: Glass.shadowFar, radius: 14, y: 10)
            .overlay { shape.inset(by: -0.25).stroke(Glass.hairline, lineWidth: 0.5) }
            .mask { Rectangle().padding(-60).overlay { shape.blendMode(.destinationOut) }.compositingGroup() }
            .allowsHitTesting(false)
    }
}
