# ui-kit-ios

SwiftUI parts for iPhone apps, in the colors of [ui-kit](https://github.com/aloong-planet/ui-kit): its themes purple and
green, light and dark. They need iOS 16.4 or later.

## Parts

| Part | In code |
|---|---|
| Colors, named after what they are for | `.ink`, `.inkSecondary`, `.accent`, `.card`, `.groupedPage`, … and `TileColor` for the tiles behind icons |
| Pale glass, for what is the person's own, what is chosen and the main action: pale violet in purple; in green a green line around white or gray, and solid green for the main action | `.paleGlass(in:)`, `.paleGlass(.main, in:)`, `.bubble(isMine:)` for the outline of a message |
| Clear glass, for what floats over content | `.clearGlass(in:)` |
| Group of rows on a card | `CardGroup`, `CardGroupMetrics` for the distances around it |
| Rows | `LinkRow`, `ToggleRow`, `ActionRow`, `ValueRow`, each with a `RowIcon` or without |
| Round button | `RoundButton`, `.buttonStyle(.round(.clear))`, `.buttonStyle(.round(.pale))` |
| Wide button | `WideButton`, `.buttonStyle(.main)`, `.buttonStyle(.gray)` |
| One of several choices | `Chip` |

## Use

Add the package to an app in Xcode (File › Add Package Dependencies…) or to a `Package.swift`. It has no released versions
yet, so depend on a commit:

```swift
.package(url: "https://github.com/aloong-planet/ui-kit-ios", revision: "…")
```

```swift
import AloongPlanetUI

ScrollView {
    VStack(spacing: CardGroupMetrics.spacing) {
        CardGroup("Notes", note: "They are kept on this phone too.") {
            LinkRow("Approvals", icon: RowIcon(Image("shield"), .orange), count: 2, countName: "2 waiting", to: Page.approvals)
            ToggleRow("Sync", icon: RowIcon(Image("sync"), .green), isOn: $syncs)
            ActionRow("Sync now") { sync() }
        }
        WideButton("Add a computer", icon: Image("plus")) { add() }
    }
    .padding(.horizontal, CardGroupMetrics.margin)
}
.background(.groupedPage)
```

Titles are localized keys; values are shown as they are. Icons are the app's own: template images, best as vectors.

An app is purple unless its first view names another theme. The theme holds for the whole app, sheets included:

```swift
WindowGroup { HomePage().theme(.green) }
```

## Demo

`Demo/Demo.xcodeproj` is an app that shows every part in each of its states, and three samples of whole screens. To run it
on a phone, choose your team under Signing & Capabilities, or pass it on:

```sh
xcodebuild -project Demo/Demo.xcodeproj -scheme Demo -destination 'generic/platform=iOS' DEVELOPMENT_TEAM=… build
```

`-page rows` as a launch argument opens one page at once, for screenshots; the names are in `DemoPage`. `-theme green`
does so in green.

## Preview page

`scripts/preview-page.py` makes a web page that shows the kit without a phone: the parts in their states with their code, the
colors with their values, and three whole screens, in both themes, light and dark. Open `.build/preview-page/index.html` in a
browser. SwiftUI does not run there, so the page is made of pictures, which the demo draws in an iPhone 17 Pro simulator
that the script creates and deletes. That takes about a minute. The page shows the kit as it was then: run the script again
after a change.

`Demo/App/PreviewPage/Examples.swift` has what is drawn, and the code beside a picture is cut out of it. The page and its words
are in `scripts/preview-page.html`, with a line for each example and each color. The script fails when one of the two has
something that the other lacks.

## Development

| Command | What it does |
|---|---|
| `xcodebuild test -scheme ui-kit-ios -destination 'platform=iOS Simulator,name=…'` | Tests contrast, sizes and the even color of the buttons |
| `scripts/theme-colors.py <checkout of ui-kit>` | Takes the shared colors from ui-kit's themes again; with `--check` it only says whether they differ |
| `scripts/preview-page.py` | Makes the preview page |

A new part, or a new look of one:

- serves no particular app. What only one app needs stays in that app.
- is drawn first, and built once the drawing is confirmed. Its issue names the drawing and the confirmed version.
- has a page in the demo, and is done once its look is confirmed there, on a phone.

Buttons are seen from straight above: one even color with one even line. A color that gets darker or lighter downwards makes
a button look tilted or hollow.

A switch that is on is green in every theme, as the iPhone's own is.

## Licenses

MIT, see [LICENSE](LICENSE). The arrow of the rows and the demo's icons are from [Lucide](https://lucide.dev), see
[LICENSE-LUCIDE](LICENSE-LUCIDE).
