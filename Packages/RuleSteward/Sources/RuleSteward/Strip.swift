/// How many statuses a skill takes off
/// its target (0.0.92), of the kinds it
/// can (`Ability.takes`).
public enum Strip: Sendable {
  /// The newest one on it.
  case newest
  /// Every one.
  case all
}

/// More damage against a target with a
/// status of one kind (0.0.92): a blow
/// that lands harder on the hexed.
public struct Prey: Sendable, Equatable {
  /// The kind of status it looks for.
  public let kind: Status.Kind
  /// How much more it does, in percent.
  public let percent: Int

  /// This much more against a target
  /// with a status of `kind`.
  public init(
    on kind: Status.Kind,
    percent: Int
  ) {
    self.kind = kind
    self.percent = percent
  }
}

extension Ability {
  /// The kinds of status its strip takes
  /// off: a heal cleanses an ally of
  /// hexes and conditions; an attack
  /// dispels a foe's enchantments and
  /// stances.
  var takes: Set<Status.Kind> {
    kind.heals
      ? [.hex, .condition]
      : [.enchantment, .stance]
  }
}

extension Battle {
  /// The statuses `ability` would take
  /// off `target`, newest first: none
  /// without a strip.
  func strippable(
    _ ability: Ability,
    from target: BattleUnit
  ) -> [Status] {
    guard let strip = ability.strips else {
      return []
    }
    let all = target.statuses
      .map(\.status)
      .filter {
        ability.takes.contains($0.kind)
      }
    return strip == .all
      ? all.reversed() : all.suffix(1)
  }

  /// Takes off unit `target` what
  /// `ability` strips, each logged. A
  /// stun taken off gives back none of
  /// the wait already served, and the
  /// unit still can't be stunned again
  /// before it acts (`delayed` stays).
  mutating func strip(
    _ target: Int,
    with ability: Ability
  ) {
    let gone = strippable(
      ability, from: units[target]
    )
    units[target].statuses.removeAll {
      gone.contains($0.status)
    }
    for status in gone {
      log.append(.strips(
        units[target].unit.name, status
      ))
    }
  }

  /// A hit's strip (a dispel): only if
  /// the hit wore a layer of unit
  /// `target` (its layers were `before`;
  /// not through a ward, nor if immune)
  /// and left it up, as a drain.
  mutating func dispel(
    _ target: Int,
    with ability: Ability,
    worn before: [Int]
  ) {
    guard units[target].isUp,
      units[target].layers != before
    else { return }
    strip(target, with: ability)
  }

  /// The status on `target` that
  /// `ability` preys on, by name, and
  /// how much more it then does, in
  /// percent; none if it doesn't, or
  /// `target` has none of that kind.
  func prey(
    of ability: Ability,
    on target: BattleUnit
  ) -> (name: String, extra: Int)? {
    guard let prey = ability.preys,
      let found = target.statuses.first(
        where: {
          $0.status.kind == prey.kind
        }
      )
    else { return nil }
    return (found.status.name, prey.percent)
  }

  /// What taking `statuses` off `unit`
  /// is worth to a mind, for the turns
  /// each has left (`Effect.relief`).
  func relief(
    of statuses: [Status],
    on unit: BattleUnit,
    at intensity: Int
  ) -> Int {
    unit.statuses
      .filter {
        statuses.contains($0.status)
      }
      .flatMap { afflicted in
        afflicted.status.effects.filter {
          !$0.idle(on: unit)
        }
        .map {
          $0.relief(
            for: afflicted.turns,
            at: intensity
          )
        }
      }
      .reduce(0, +)
  }
}
