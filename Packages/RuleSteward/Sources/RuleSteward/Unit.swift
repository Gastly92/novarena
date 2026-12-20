/// A hand-made, named character: what it is
/// before a battle starts. `BattleUnit`
/// holds how it's doing during one.
public struct Unit: Sendable {
  /// Its name, e.g. "Gerald".
  public let name: String
  /// Stable content ID across renames.
  public let contentID: String?
  /// What it is, e.g. "mouse knight".
  public let kind: String
  /// Its numbers.
  public let stats: Stats
  /// What it wears, outermost first, down
  /// to its body, the last.
  public let layers: [Layer]
  /// What it can do on its turn. The first
  /// should cost nothing, so a unit with
  /// empty pools still has a move.
  public let abilities: [Ability]
  /// How big it is.
  public let size: Size
  /// What it spends: movement, stamina,
  /// mana… A unit without a movement pool
  /// can't move.
  public let pools: [Pool]
  /// Its always-on effects.
  public let passives: [Passive]
  /// What it does out of turn.
  public let reactions: [Reaction]

  /// A unit.
  public init(
    _ name: String,
    contentID: String? = nil,
    kind: String,
    stats: Stats,
    layers: [Layer],
    abilities: [Ability],
    size: Size = .medium,
    pools: [Pool] = [],
    passives: [Passive] = [],
    reactions: [Reaction] = []
  ) {
    self.name = name
    self.contentID = contentID
    self.kind = kind
    self.stats = stats
    self.layers = layers
    self.abilities = abilities
    self.size = size
    self.pools = pools
    self.passives = passives
    self.reactions = reactions
  }
}
