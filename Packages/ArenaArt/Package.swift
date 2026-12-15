// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "ArenaArt",
  platforms: [.iOS(.v17)],
  products: [
    .library(
      name: "ArenaArt",
      targets: ["ArenaArt"]
    ),
  ],
  dependencies: [
    .package(path: "../RuleSteward"),
  ],
  targets: [
    .target(
      name: "ArenaArt",
      dependencies: ["RuleSteward"],
      resources: [
        .process("Gerald.metal"),
        .copy("Assets"),
      ]
    ),
  ]
)
