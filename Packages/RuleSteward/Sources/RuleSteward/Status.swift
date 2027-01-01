/// What a status does to the unit that
/// has it.
public enum Effect: Sendable, Hashable {
  /// A tax: its waits after a turn are
  /// this many percent of the usual.
  case tax(Int)
  /// Its movement refills to this many
  /// percent of the usual.
  case hobble(Int)
  /// It takes this much burn, scaled by
  /// intensity, as each of its turns
  /// ends.
  case burn(Int)
  /// Its next turn comes this many ticks
  /// later, once, as the status lands. No
  /// stun lands on a unit whose turn was
  /// pushed back since it last acted
  /// (`BattleUnit.delayed`), so a unit is
  /// never locked out.
  case stun(Int)
  /// Its hits do this many percent of
  /// the usual (0.0.74).
  case might(Int)
  /// It takes this many percent of every
  /// hit, burn and scorch (0.0.74): less
  /// under 100, more over (a hex).
  case shelter(Int)
}

/// Something a hit leaves on its target
/// for a while. No dice: it lands when
/// the hit wears a layer and that layer
/// isn't of a material that stops it. It
/// lasts a fixed count of the unit's own
/// turns; landing again starts the count
/// afresh, never stacks. Those four are
/// conditions (physical states). From
/// 0.0.74 a status has a kind, and an
/// ability can give one that helps to
/// an ally or its own unit (`grants`).
public struct Status: Sendable, Hashable {
  /// What sort of status it is, which
  /// decides how it's given and stacks.
  public enum Kind: Sendable {
    /// A physical state a hit leaves.
    case condition
    /// Magic (or a machine's field) laid
    /// on an ally or oneself. Different
    /// ones stack.
    case enchantment
    /// A way of fighting a unit takes
    /// up itself: one at a time, a new
    /// one ending the last.
    case stance
    /// Magic laid on a foe by a skill
    /// that does no damage (0.0.91).
    /// Different ones stack; the same
    /// one starts afresh (`curse`).
    case hex
  }

  /// The name shown to players.
  public let name: String
  /// What it does.
  public let effect: Effect
  /// How many of the unit's own turns it
  /// lasts.
  public let turns: Int
  /// A hit landing on a layer of one of
  /// these doesn't leave it.
  public let stoppedBy: Set<Material>
  /// Its kind.
  public let kind: Kind

  /// A status.
  public init(
    _ name: String,
    effect: Effect,
    turns: Int,
    stoppedBy: Set<Material> = [],
    kind: Kind = .condition
  ) {
    self.name = name
    self.effect = effect
    self.turns = turns
    self.stoppedBy = stoppedBy
    self.kind = kind
  }

  /// How long it lasts, in words.
  public var lasts: String {
    turns == 1 ? "1 turn" : "\(turns) turns"
  }

  /// Muscles lock: every wait a quarter
  /// longer. Wood, stone and an energy
  /// shield don't carry the charge.
  public static let shocked = Self(
    "Shocked",
    effect: .tax(125),
    turns: 2,
    stoppedBy: [.wood, .stone, .energy]
  )

  /// On fire: 150 burn as each turn ends.
  /// Only what burns catches: not metal,
  /// stone, ember or an energy shield.
  public static let burning = Self(
    "Burning",
    effect: .burn(150),
    turns: 2,
    stoppedBy: [
      .metal, .stone, .ember, .energy,
    ]
  )

  /// Knocked off balance: the next turn
  /// comes 30 ticks later. Plate, a
  /// shield or stone takes the blow.
  public static let stunned = Self(
    "Stunned",
    effect: .stun(30),
    turns: 1,
    stoppedBy: [
      .metal, .wood, .stone, .energy,
    ]
  )

  /// Numb with cold: half the movement.
  /// Ember and an energy shield shrug it
  /// off.
  public static let chilled = Self(
    "Chilled",
    effect: .hobble(50),
    turns: 2,
    stoppedBy: [.ember, .energy]
  )
}

/// A status on a unit, with the turns of
/// its own it still lasts.
public struct Afflicted: Sendable,
  Equatable {
  /// The status.
  public let status: Status
  /// The unit's own turns left.
  public internal(set) var turns: Int
  /// Whether the unit gave it to itself
  /// this turn, which then doesn't count
  /// (`grant`).
  var fresh = false
}

extension BattleUnit {
  /// Whether it has `status` now.
  func has(_ status: Status) -> Bool {
    statuses.contains { $0.status == status }
  }

  /// Its waits, in percent of the usual:
  /// every tax on it, one on another.
  var taxed: Int {
    statuses.reduce(100) {
      guard case let .tax(percent) =
        $1.status.effect
      else { return $0 }
      return $0 * percent / 100
    }
  }

  /// Its movement, in percent of the
  /// usual: every hobble on it.
  var hobbled: Int {
    statuses.reduce(100) {
      guard case let .hobble(percent) =
        $1.status.effect
      else { return $0 }
      return $0 * percent / 100
    }
  }

  /// One of its own turns passes: each
  /// status has one fewer left. Returns
  /// those that ran out, now gone.
  mutating func wearOff() -> [Status] {
    for index in statuses.indices {
      if !statuses[index].fresh {
        statuses[index].turns -= 1
      }
      statuses[index].fresh = false
    }
    let gone = statuses
      .filter { $0.turns <= 0 }
      .map(\.status)
    statuses.removeAll { $0.turns <= 0 }
    return gone
  }
}

extension Battle {
  /// Leaves `status` on unit `target`,
  /// hit on its layer at `layer` (none
  /// for a hex on a unit with no layer
  /// left), unless that layer's material
  /// stops it, or it's a stun on a unit
  /// whose turn was pushed back since it
  /// last acted (held off, logged: no
  /// locks, whichever stun came first
  /// and whether or not it's still on
  /// it). Landing again starts its turns
  /// afresh.
  mutating func afflict(
    _ target: Int,
    with status: Status,
    through layer: Int?
  ) {
    let unit = units[target]
    let name = unit.unit.name
    let hit = layer.map {
      unit.unit.layers[$0]
    }
    if let hit, status.stoppedBy
      .contains(hit.material) {
      log.append(.stops(
        Struck(name: name, id: target),
        layer: hit.name,
        status
      ))
      return
    }
    if case let .stun(ticks) =
      status.effect {
      guard !unit.delayed else {
        log.append(.holdsOff(name, status))
        return
      }
      units[target].nextTurn += ticks
      units[target].delayed = true
    }
    units[target].statuses.removeAll {
      $0.status == status
    }
    units[target].statuses.append(
      Afflicted(
        status: status, turns: status.turns
      )
    )
    log.append(.afflicted(name, status))
  }

  /// The end of unit `id`'s turn for its
  /// statuses: each burn on it burns,
  /// past any ward
  /// (which can knock it out, and so end
  /// the battle), then each has one turn
  /// fewer, those run out logged.
  mutating func suffer(_ id: Int) {
    let name = units[id].unit.name
    for afflicted in units[id].statuses {
      let status = afflicted.status
      guard case let .burn(power) =
        status.effect
      else { continue }
      log.append(.suffers(
        name, status: status.name
      ))
      let fire = Ability(
        status.name,
        power: power,
        kind: .burn,
        discipline: .fire
      )
      strike(
        id,
        by: Rules.damage(
          fire,
          intensity: intensity.percent
        ),
        with: fire,
        soaks: false
      )
    }
    guard units[id].isUp else {
      if let side = winner {
        log.append(.wins(side))
      }
      return
    }
    for status in units[id].wearOff() {
      log.append(.wearsOff(
        name, status: status.name
      ))
    }
  }
}
