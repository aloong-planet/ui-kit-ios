#!/usr/bin/env python3
"""Takes the colors this package shares with ui-kit from ui-kit's theme stylesheet, and writes them as Swift.

    scripts/theme-colors.py <checkout of aloong-planet/ui-kit>           writes Sources/AloongPlanetUI/ThemeColors.swift
    scripts/theme-colors.py --check <checkout of aloong-planet/ui-kit>   changes nothing, fails when that file would differ

Reads the glass look as it stands in the checkout, each theme in light and in dark.
"""
import pathlib, re, subprocess, sys

# The name in Swift, and ui-kit's token
TOKENS = {
    "foreground": "--foreground",
    "mutedForeground": "--muted-foreground",
    "faintForeground": "--faint-foreground",
    "line": "--line",
    "accentForeground": "--accent-foreground",
    "errorBorder": "--error-border",
    "primary": "--primary",
    "primaryForeground": "--primary-foreground",
    "mark": "--mark",
    "badge": "--badge",
    "chosen": "--chosen",
    "chosenBorder": "--chosen-border",
    "tonalPrimary": "--tonal-primary",
    "tonalPrimaryForeground": "--tonal-primary-foreground",
    "background": "--background",
    "card": "--card",
    "muted": "--muted",
    "accent": "--accent",
    "accentStrong": "--accent-strong",
}
# Each theme, and the blocks of the stylesheet that hold in it, in light and in dark. A later block wins.
GREEN = ':root[data-theme="green"]'
THEMES = {
    "purple": ([":root"], [":root", ":root.dark"]),
    "green": ([":root", GREEN], [":root", ":root.dark", GREEN, ':root.dark[data-theme="green"]']),
}
TARGET = pathlib.Path(__file__).resolve().parent.parent / "Sources/AloongPlanetUI/ThemeColors.swift"


def declarations(css, selector):
    start = css.index(f"\n{selector} {{")
    return dict(re.findall(r"(--[\w-]+):\s*([^;]+);", css[start:css.index("\n}", start)]))


def parts(text):
    """The parts of a function's arguments, between the commas that are not inside brackets."""
    found, depth, current = [], 0, ""
    for character in text:
        if character == "," and depth == 0:
            found.append(current.strip())
            current = ""
            continue
        depth += (character == "(") - (character == ")")
        current += character
    return found + [current.strip()]


def color(value, tokens):
    """Red, green and blue from 0 to 255 and alpha from 0 to 1, of a hex, rgba(), var() or color-mix(in srgb, …) value."""
    value = value.strip()
    if value == "transparent":
        return 0, 0, 0, 0
    if match := re.fullmatch(r"#([0-9a-fA-F]{6})", value):
        return *(int(match[1][at:at + 2], 16) for at in (0, 2, 4)), 1
    if match := re.fullmatch(r"rgba\((.*)\)", value):
        return tuple(float(part) for part in match[1].split(","))
    if match := re.fullmatch(r"var\((--[\w-]+)(?:, (.*))?\)", value):
        return color(tokens[match[1]] if match[1] in tokens or not match[2] else match[2], tokens)
    if match := re.fullmatch(r"color-mix\(in srgb, (.*)\)", value):
        first, second = parts(match[1])
        first, share = first.rsplit(" ", 1)
        share = float(tokens.get(share[4:-1], share).rstrip("%")) / 100
        a, b = color(first, tokens), color(second, tokens)
        alpha = a[3] * share + b[3] * (1 - share)
        return *((a[at] * a[3] * share + b[at] * b[3] * (1 - share)) / alpha for at in range(3)), alpha
    raise ValueError(f"cannot read the color {value}")


def values(css, blocks):
    """The colors of TOKENS where these blocks of the stylesheet hold."""
    tokens = {}
    for block in blocks:
        tokens |= declarations(css, block)
    return [color(tokens[token], tokens) for token in TOKENS.values()]


def swift(value):
    red, green, blue, alpha = value
    return f"0x{round(red):02X}{round(green):02X}{round(blue):02X}" + (f", {round(alpha, 3):g}" if alpha != 1 else "")


def main():
    arguments = [argument for argument in sys.argv[1:] if argument != "--check"]
    if len(arguments) != 1:
        sys.exit(__doc__)
    kit = pathlib.Path(arguments[0])
    css = (kit / "packages/ui/src/theme.css").read_text()
    lines = [
        "// Written by scripts/theme-colors.py from ui-kit's packages/ui/src/theme.css. Do not edit: run the script again.",
        "",
        "/// The colors this package shares with ui-kit, under the names of ui-kit's tokens.",
        "struct ThemeColors: Sendable {",
        *(f"    let {name}: ColorPair" for name in TOKENS),
    ]
    for theme, (light, dark) in THEMES.items():
        pairs = [f"        {name}: ColorPair(light: RGBA({swift(a)}), dark: RGBA({swift(b)}))"
                 for name, a, b in zip(TOKENS, values(css, light), values(css, dark))]
        lines += ["", f"    static let {theme} = ThemeColors(", ",\n".join(pairs) + ")"]
    text = "\n".join([*lines, "}", ""])
    if "--check" in sys.argv:
        if TARGET.read_text() != text:
            sys.exit(f"{TARGET.name} differs from ui-kit's theme: run scripts/theme-colors.py {arguments[0]}")
        print(f"{TARGET.name} is up to date")
    else:
        TARGET.write_text(text)
        print(f"wrote {TARGET.name}")


main()
