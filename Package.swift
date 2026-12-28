// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ui-kit-ios",
    platforms: [.iOS("16.4")],
    products: [.library(name: "AloongPlanetUI", targets: ["AloongPlanetUI"])],
    targets: [
        .target(name: "AloongPlanetUI"),
        .testTarget(name: "AloongPlanetUITests", dependencies: ["AloongPlanetUI"]),
    ]
)
