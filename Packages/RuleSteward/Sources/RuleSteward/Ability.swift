/// How long an action holds a unit up: its
/// next turn comes later after a heavy one,
/// sooner after a light one.
public enum Weight: Sendable {
  /// 75% of the usual wait.
  case light
  /// The usual wait.
  case normal
  /// 150% of the usual wait.
  case heavy

  /// The wait, in percent of the usual.
  public var percent: Int {
    switch self {
    case .light:
      75
    case .normal:
      100
    case .heavy:
      150
    }
  }
}

/// How far an ability reaches.
public enum Reach: Sendable {
  /// Up close: this far from the unit's
  /// edge to the target's, so a big unit
  /// reaches further.
  case melee(Int)
  /// From afar: this far from the unit's
  /// middle to the target's edge, so a big
  /// target is easier to hit.
  case ranged(Int)

  /// The furthest apart the middles of a
  /// unit and its target can be, given
  /// their radii.
  public func limit(
    from radius: Int,
    to target: Int
  ) -> Int {
    switch self {
    case let .melee(reach):
      radius + reach + target
    case let .ranged(reach):
      reach + target
    }
  }
}

/// Something a unit can do on its turn. For
/// now, attacks on one foe.
public struct Ability: Sendable {
  /// The name shown to players.
  public let name: String
  /// Stable content ID across renames.
  public let contentID: String?
  /// Base damage, before intensity.
  public let power: Int
  /// What kind of damage it does.
  public let kind: Kind
  /// The skill it takes.
  public let discipline: Discipline
  /// What it takes from the unit's pools.
  public let costs: [PoolKind: Int]
  /// Its group, if it's a bonus action
  /// rather than the turn's main one.
  public let bonus: Bonus?
  /// How long it holds the unit up.
  public let weight: Weight
  /// How far it reaches.
  public let reach: Reach
  /// How a screen says its reach.
  public let measure: Measure
  /// Whether what's left of a hit that
  /// breaks a layer always goes on to the
  /// next.
  public let pierces: Bool
  /// Materials it passes straight through.
  public let ignores: Set<Material>
  /// How many layers under the outermost
  /// one left it lands on, missing those
  /// above (a blade slipped under plate):
  /// 0 for the outermost, as most do. Past
  /// the last, it lands on the last.
  public let depth: Int
  /// How where it lands on its target's
  /// circle changes it (D4); none if it
  /// doesn't care which way the target
  /// faces.
  public let angle: Angle?
  /// The status it leaves on a unit it
  /// wears a layer of, if any.
  public let inflicts: Status?
  /// The area round its target it also
  /// hits, if any.
  public let splash: Splash?
  /// How far it knocks its target back,
  /// in centimetres, if it does.
  public let push: Int?
  /// What it takes from its target's
  /// pools, if anything.
  public let drain: Drain?
  public let aim: Aim
  public let grants: Status?
  /// Whether it's a spell (0.0.94): a
  /// foe's counterspell answers it, and
  /// a dodge doesn't. Said of the skill
  /// itself, not read off its
  /// `measure`.
  public let spell: Bool
  /// How many statuses it takes off its
  /// target, if any (`Strip`).
  public let strips: Strip?
  /// The kind of status it does more
  /// against, if any (`Prey`).
  public let preys: Prey?

  /// An attack; melee, half a metre from
  /// edge to edge, unless `reach` says.
  public init(
    _ name: String,
    power: Int,
    kind: Kind,
    discipline: Discipline,
    contentID: String? = nil,
    costs: [PoolKind: Int] = [:],
    bonus: Bonus? = nil,
    weight: Weight = .normal,
    reach: Reach = .melee(50),
    measure: Measure = .reach,
    pierces: Bool = false,
    ignores: Set<Material> = [],
    depth: Int = 0,
    angle: Angle? = nil,
    inflicts: Status? = nil,
    splash: Splash? = nil,
    push: Int? = nil,
    drain: Drain? = nil,
    aim: Aim = .unit,
    grants: Status? = nil,
    strips: Strip? = nil,
    preys: Prey? = nil,
    spell: Bool = false
  ) {
    self.name = name
    self.contentID = contentID
    self.power = power
    self.kind = kind
    self.discipline = discipline
    self.costs = costs
    self.bonus = bonus
    self.weight = weight
    self.reach = reach
    self.measure = measure
    self.spell = spell
    self.pierces = pierces
    self.ignores = ignores
    self.depth = depth
    self.angle = angle
    self.inflicts = inflicts
    self.splash = splash
    self.push = push
    self.drain = drain
    self.aim = aim
    self.grants = grants
    self.strips = strips
    self.preys = preys
  }
}
