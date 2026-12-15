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
  targets: [
    .target(
      name: "ArenaArt",
      resources: [
        .process("Gerald.metal"),
        .copy("Assets"),
      ]
    ),
  ]
)
