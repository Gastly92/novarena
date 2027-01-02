/// Something a unit wears, or is, that
/// hits wear down: plate, a shield, its
/// own hide. A unit's last layer is its
/// body.
public struct Layer: Sendable {
  /// What it's called, for display.
  public let name: String
  /// What it's made of.
  public let material: Material
  /// Its points when whole.
  public let points: Int
  /// What it refills at the start of the
  /// unit's turn if the unit wasn't hit
  /// since its last turn, even when
  /// broken, like the shields in Halo.
  public let recharge: Int
  /// What it grows back at the start of
  /// each of the unit's turns, unless it's
  /// broken.
  public let regrows: Int
  /// How kinds of damage meet it, where it
  /// differs from its material.
  public let matchups: [Kind: Matchup]

  /// A layer.
  public init(
    _ name: String,
    material: Material,
    points: Int,
    recharge: Int = 0,
    regrows: Int = 0,
    matchups: [Kind: Matchup] = [:]
  ) {
    self.name = name
    self.material = material
    self.points = points
    self.recharge = recharge
    self.regrows = regrows
    self.matchups = matchups
  }

  /// How `kind` meets it.
  func matchup(_ kind: Kind) -> Matchup {
    matchups[kind]
      ?? Rules.matchup(kind, material)
  }
}

/// Something a unit does out of turn when
/// something happens, for a price from
/// one of its pools. A unit reacts at
/// most once a round (a bodyguard stepping
/// in counts), and only while up and able
/// to pay (not from a locked pool).
/// Paying counts as spending the pool, so
/// it doesn't rest that turn (R1, 0.0.94).
public struct Reaction: Sendable, Equatable {
  /// What a reaction answers.
  public enum Trigger: Sendable, Equatable {
    /// An attack aimed at it that isn't a
    /// spell: it misses whole. The unit
    /// reacts by itself.
    case attack
    /// A foe's spell from within this
    /// many centimetres of it, edge to
    /// edge: it does nothing (the caster
    /// still spends its action and
    /// pools). Its side is asked.
    case spell(within: Int)
  }

  /// What it answers.
  public let trigger: Trigger
  /// The pool it's paid from.
  public let pool: PoolKind
  /// What it costs.
  public let cost: Int

  /// A reaction.
  public init(
    to trigger: Trigger,
    pool: PoolKind,
    cost: Int
  ) {
    self.trigger = trigger
    self.pool = pool
    self.cost = cost
  }

  /// A dodge: 40 stamina.
  public static let dodge = Self(
    to: .attack, pool: .stamina, cost: 40
  )
  /// A counterspell: 50 mana, within 3 m.
  public static let counterspell = Self(
    to: .spell(within: 300),
    pool: .mana,
    cost: 50
  )

  /// Whether it answers `ability` used
  /// on its unit (an attack that isn't
  /// a spell), or by a foe (a spell).
  func answers(_ ability: Ability) -> Bool {
    (trigger == .attack) != ability.spell
  }
}

/// An always-on effect a unit carries.
public enum Passive: Sendable, Equatable {
  /// The first attack each round on an ally
  /// is taken by this unit instead.
  case bodyguard
  /// At the start of each of its turns, it
  /// repairs this many points of its most
  /// worn layer (by share left, the outer
  /// on a tie): one worn but not broken
  /// (an android's nano swarm).
  case repairs(Int)
  /// Its ranged hits do this many percent
  /// more if it hasn't moved this turn.
  case steadyAim(Int)
  /// Its body broken, it isn't knocked
  /// out yet but exposed: the next hit
  /// that does any damage knocks it out
  /// (D3: every unit was, until 0.0.49).
  case lastStand
  /// As each of its turns ends, with it
  /// still up, the battle's intensity
  /// rises by this much, for good
  /// (`Intensity.skills`).
  case stokes(Int)
}

public extension Unit {
  /// Whether it holds on, exposed, once
  /// its body breaks (`Passive.lastStand`).
  var holdsOn: Bool {
    passives.contains(.lastStand)
  }

  /// What its passives repair each turn.
  var repairs: Int {
    passives.reduce(0) {
      guard case let .repairs(amount) = $1
      else { return $0 }
      return $0 + amount
    }
  }

  /// How much its passives raise the
  /// battle's intensity as its turn ends.
  var stokes: Int {
    passives.reduce(0) {
      guard case let .stokes(amount) = $1
      else { return $0 }
      return $0 + amount
    }
  }

  /// How many percent more its ranged hits
  /// do when it hasn't moved.
  var steadyAim: Int {
    passives.reduce(0) {
      guard case let .steadyAim(percent) = $1
      else { return $0 }
      return $0 + percent
    }
  }
}
