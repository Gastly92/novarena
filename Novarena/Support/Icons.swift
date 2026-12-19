import RuleSteward

/// A small symbol for what a layer is
/// made of, beside its bar, so every bar
/// starts at the same place (0.0.58's
/// notes: pools' names made rows uneven).
/// An SF Symbol's name; a plain disc for
/// a material without one yet.
extension Material {
  var icon: String {
    Self.icons[self] ?? "circle.fill"
  }

  private static let icons: [
    Self: String
  ] = [
    .metal: "shield.fill",
    .wood: "tree.fill",
    .flesh: "heart.fill",
    .energy: "bolt.shield.fill",
    .ember: "flame.fill",
    .cloth: "tshirt.fill",
    .leather: "pawprint.fill",
    .stone: "mountain.2.fill",
  ]
}

/// The same for what a pool holds.
extension PoolKind {
  var icon: String {
    Self.icons[self] ?? "circle.fill"
  }

  private static let icons: [
    Self: String
  ] = [
    .movement: "figure.walk",
    .stamina: "figure.run",
    .mana: "sparkles",
    .charge: "bolt.fill",
  ]
}
