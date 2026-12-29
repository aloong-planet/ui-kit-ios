// Written by scripts/theme-colors.py from ui-kit's packages/ui/src/theme.css. Do not edit: run the script again.

/// The colors this package shares with ui-kit, under the names of ui-kit's tokens.
struct ThemeColors: Sendable {
    let foreground: ColorPair
    let mutedForeground: ColorPair
    let faintForeground: ColorPair
    let line: ColorPair
    let accentForeground: ColorPair
    let errorBorder: ColorPair
    let primary: ColorPair
    let primaryForeground: ColorPair
    let mark: ColorPair
    let badge: ColorPair
    let chosen: ColorPair
    let chosenBorder: ColorPair
    let tonalPrimary: ColorPair
    let tonalPrimaryForeground: ColorPair
    let background: ColorPair
    let card: ColorPair
    let muted: ColorPair
    let accent: ColorPair
    let accentStrong: ColorPair

    static let purple = ThemeColors(
        foreground: ColorPair(light: RGBA(0x1B1726), dark: RGBA(0xF3F2F7)),
        mutedForeground: ColorPair(light: RGBA(0x5E5B69), dark: RGBA(0xAFACBA)),
        faintForeground: ColorPair(light: RGBA(0x827F8E), dark: RGBA(0x8B8897)),
        line: ColorPair(light: RGBA(0x3C384C, 0.13), dark: RGBA(0xFFFFFF, 0.11)),
        accentForeground: ColorPair(light: RGBA(0x684891), dark: RGBA(0xC6A8EE)),
        errorBorder: ColorPair(light: RGBA(0xBE2A21), dark: RGBA(0xFF8A81)),
        primary: ColorPair(light: RGBA(0x7C56BE), dark: RGBA(0xC6A8EE)),
        primaryForeground: ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0x1B1922)),
        mark: ColorPair(light: RGBA(0x8A63B8), dark: RGBA(0xB49AE0)),
        badge: ColorPair(light: RGBA(0x8B67C9, 0.15), dark: RGBA(0xA07DE1, 0.26)),
        chosen: ColorPair(light: RGBA(0xE1D8F1, 0.622), dark: RGBA(0xA07DE1, 0.28)),
        chosenBorder: ColorPair(light: RGBA(0x8B67C9, 0.32), dark: RGBA(0xA07DE1, 0.5)),
        tonalPrimary: ColorPair(light: RGBA(0xD5C8EB, 0.658), dark: RGBA(0xA07DE1, 0.4)),
        tonalPrimaryForeground: ColorPair(light: RGBA(0x432A68), dark: RGBA(0xF7F2FE)),
        background: ColorPair(light: RGBA(0xF2F2F7), dark: RGBA(0x17171B)),
        card: ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0x222228)),
        muted: ColorPair(light: RGBA(0xF1F1F4), dark: RGBA(0x2B2B32)),
        accent: ColorPair(light: RGBA(0xF5F1FA), dark: RGBA(0x373147)),
        accentStrong: ColorPair(light: RGBA(0xE5DEF3), dark: RGBA(0x4D4167)))

    static let green = ThemeColors(
        foreground: ColorPair(light: RGBA(0x262626), dark: RGBA(0xE2E2E2)),
        mutedForeground: ColorPair(light: RGBA(0x585A5A), dark: RGBA(0xB3B3B3)),
        faintForeground: ColorPair(light: RGBA(0x8A8F8D), dark: RGBA(0x848484)),
        line: ColorPair(light: RGBA(0x585A5A, 0.13), dark: RGBA(0xFFFFFF, 0.11)),
        accentForeground: ColorPair(light: RGBA(0x00663B), dark: RGBA(0x97D8BC)),
        errorBorder: ColorPair(light: RGBA(0xBE2A21), dark: RGBA(0xFF8A81)),
        primary: ColorPair(light: RGBA(0x007A47), dark: RGBA(0x6BD1A6)),
        primaryForeground: ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0x1B1922)),
        mark: ColorPair(light: RGBA(0x00B96B), dark: RGBA(0x2ED790)),
        badge: ColorPair(light: RGBA(0x000000, 0.06), dark: RGBA(0xFFFFFF, 0.12)),
        chosen: ColorPair(light: RGBA(0xFFFFFF, 0.622), dark: RGBA(0x848484, 0.24)),
        chosenBorder: ColorPair(light: RGBA(0x00B96B), dark: RGBA(0x29AD76)),
        tonalPrimary: ColorPair(light: RGBA(0x00874E), dark: RGBA(0x2ED790)),
        tonalPrimaryForeground: ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0x141414)),
        background: ColorPair(light: RGBA(0xF4F5F5), dark: RGBA(0x141414)),
        card: ColorPair(light: RGBA(0xFFFFFF), dark: RGBA(0x1F1F1F)),
        muted: ColorPair(light: RGBA(0xF4F5F5), dark: RGBA(0x292929)),
        accent: ColorPair(light: RGBA(0xEFF0F0), dark: RGBA(0x333333)),
        accentStrong: ColorPair(light: RGBA(0xE7E9E8), dark: RGBA(0x424242)))
}
