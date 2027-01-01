/// What a hit would do to one of a unit's
/// layers.
public struct Loss: Sendable, Equatable {
  /// Which layer, outermost 0.
  public let layer: Int
  /// The points it would lose.
  public let lost: Int
  /// The points it would have left.
  public let left: Int
}

/// What a heal would do to one of a
/// unit's layers.
public struct Gain: Sendable, Equatable {
  /// Which layer, outermost 0.
  public let layer: Int
  /// The points it would gain.
  public let gained: Int
  /// The points it would have after.
  public let now: Int
}

/// What a hit, or a heal, would do.
public struct Strike: Sendable, Equatable {
  /// Who takes it: the target, or the
  /// bodyguard who steps in for it.
  public let hit: Int
  /// What its layers would lose,
  /// outermost first.
  public let losses: [Loss]
  /// What a heal would mend.
  public let gains: [Gain]
  /// Whether it would be left with no
  /// layers.
  public let exposes: Bool
  /// Whether it would be knocked out.
  public let knocksOut: Bool
  /// Whether it would do nothing (an
  /// immunity).
  public let immune: Bool
  /// Whether it would be dodged.
  public let dodged: Bool
  /// Whether a foe would counter it.
  public let countered: Bool
  /// The hits left in the unit's ward,
  /// if the ward soaks it (a hit, or a
  /// hex: 0.0.91, Dot's review).
  public let warded: Int?
  /// The statuses it takes off the
  /// unit, newest first (0.0.92).
  public let strips: [Status]
  /// The status it leaves on the unit
  /// hit, if it lands.
  public let inflicts: Status?
  /// The status a layer stops, if one
  /// does.
  public let stopped: Status?
  /// The layer that stops it, by name.
  public let stopper: String?
  /// Where it knocks the unit back to,
  /// if it moves it.
  public let pushed: Point?
  /// What it drains from the unit's
  /// pools, at most, if it lands and
  /// leaves it up; not how much the unit
  /// has to lose.
  public let drains: Drain?
}

/// What a turn would do, worked out on a
/// copy of the battle before it's taken.
/// Nothing is random, so this is exactly
/// what happens if it is.
public struct Forecast: Sendable, Equatable {
  /// What its action would do; none if it
  /// only moves or waits.
  public let strike: Strike?
  /// What its area would do to each
  /// other unit it catches, in the
  /// battle's order.
  public let splashes: [Strike]
  /// The turn order after: where the actor
  /// lands. Empty if the battle would end.
  public let queue: [Int]
  /// The side that would win, if this ends
  /// it.
  public let winner: Side?
  /// Where the commander's turn falls in
  /// `queue`, with one.
  public let commanderSlot: Int?
}

public extension Battle {
  /// What using `ability` on `target`
  /// from where the unit stands would do.
  func forecast(
    _ ability: Int,
    on target: Int
  ) throws(Mistake) -> Forecast {
    try forecast(Turn(
      action: Action(ability, on: target)
    ))
  }

  /// What `act(turn)` would do, without
  /// doing it. A unit that falls on its
  /// way uses nothing, so there's none
  /// for its action (`Mistake.falls`), or
  /// why it couldn't be used at all
  /// (Dot's review).
  func forecast(
    _ turn: Turn
  ) throws(Mistake) -> Forecast {
    var after = self
    try after.act(turn)
    if let action = turn.action,
      let spot = turn.before,
      falls(walkingTo: spot) {
      _ = try check(
        action, by: ready(), at: spot
      )
      throw .falls
    }
    return forecast(turn, after: after)
  }

  /// What `turn` did, as `after` (the
  /// battle once it's played) shows.
  internal func forecast(
    _ turn: Turn,
    after: Self
  ) -> Forecast {
    Forecast(
      strike: turn.action.map { action in
        wall(of: action.target).map {
          chip($0, after: after)
        } ?? strike(
          action, after: after, in: turn
        )
      },
      splashes: after.log
        .dropFirst(log.count)
        .compactMap(\.splashed)
        .map {
          outcome(of: $0, after: after)
        },
      queue: after.queue,
      winner: after.winner,
      commanderSlot: after.commanderSlot(
        in: after.queue
      )
    )
  }

  /// What a hit on wall `index` did, as
  /// `after` shows: its loss, as a layer's,
  /// and whether it broke.
  private func chip(
    _ index: Int,
    after: Self
  ) -> Strike {
    let before = arena.walls[index].left
    let now = after.arena.walls[index].left
    return Strike(
      hit: target(wall: index),
      losses: [
        Loss(
          layer: 0,
          lost: before - now,
          left: now
        ),
      ],
      gains: [],
      exposes: false,
      knocksOut: now == 0,
      immune: before == now,
      dodged: false,
      countered: false,
      warded: nil,
      strips: [],
      inflicts: nil,
      stopped: nil,
      stopper: nil,
      pushed: nil,
      drains: nil
    )
  }

  /// What a hit aimed at `target` did, as
  /// `after` shows. On the unit itself
  /// (a heal, a status it gives itself,
  /// or one aimed around, where it's
  /// only a placeholder), what the skill
  /// did as it was used, not what the
  /// rest of `turn` does to the unit
  /// (ending on burning ground, say;
  /// Dot's reviews of 0.0.72 and 0.0.74).
  private func strike(
    _ action: Action,
    after: Self,
    in turn: Turn
  ) -> Strike {
    let chosen = next.map {
      units[$0].unit
        .abilities[action.ability]
    }
    if action.target == next {
      return outcome(
        of: action.target,
        after: partway(turn)
      )
    }
    let stepped = after.units.first {
      $0.guarded != units[$0.id].guarded
    }
    let drain = chosen?.drain
    return outcome(
      of: stepped?.id ?? action.target,
      after: after,
      drain: drain
    )
  }

  /// What the commander's `order` would
  /// mend, as a heal's strike on the
  /// unit; none for a ward or a pass, or
  /// if it can't be given.
  public func forecast(
    _ order: Order
  ) -> Strike? {
    var after = self
    guard case let .restore(id) = order,
      (try? after.command(order)) != nil
    else { return nil }
    return outcome(of: id, after: after)
  }

  /// What the turn did to unit `hit`, as
  /// `after` shows.
  private func outcome(
    of hit: Int,
    after: Self,
    drain: Drain? = nil
  ) -> Strike {
    let before = units[hit]
    let now = after.units[hit]
    let (losses, gains) = Self.changes(
      from: before, to: now
    )
    let added = after.log
      .dropFirst(log.count)
    let immune = added.contains(
      .immune(now.unit.name)
    )
    let stop = added.lazy.compactMap {
      $0.stopper(for: now.unit.name)
    }.first
    return Strike(
      hit: hit,
      losses: losses,
      gains: gains,
      exposes: now.isExposed
        && !before.isExposed,
      knocksOut: !now.isUp,
      immune: immune,
      dodged: added.contains(
        .dodges(now.unit.name)
      ),
      countered: added.contains(
        where: \.counters
      ),
      warded: added.lazy.compactMap {
        $0.wardLeft(of: now.unit.name)
      }.first,
      strips: added.compactMap {
        $0.stripped(from: now.unit.name)
      },
      inflicts: added.lazy.compactMap {
        $0.afflicts(now.unit.name)
      }.first,
      stopped: stop?.status,
      stopper: stop?.layer,
      pushed: now.place == before.place
        ? nil : now.place,
      drains: losses.isEmpty || !now.isUp
        ? nil : drain
    )
  }

  /// What changed in a unit's layers from
  /// `before` to `now`: losses, then
  /// gains.
  private static func changes(
    from before: BattleUnit,
    to now: BattleUnit
  ) -> ([Loss], [Gain]) {
    let changed = before.layers.indices
      .filter {
        before.layers[$0] != now.layers[$0]
      }
    let losses = changed
      .filter {
        before.layers[$0] > now.layers[$0]
      }
      .map {
        Loss(
          layer: $0,
          lost: before.layers[$0]
            - now.layers[$0],
          left: now.layers[$0]
        )
      }
    let gains = changed
      .filter {
        before.layers[$0] < now.layers[$0]
      }
      .map {
        Gain(
          layer: $0,
          gained: now.layers[$0]
            - before.layers[$0],
          now: now.layers[$0]
        )
      }
    return (losses, gains)
  }
}

private extension Event {
  /// The unit a hit's area catches, if
  /// it says so.
  var splashed: Int? {
    guard case let .splashes(unit) = self
    else { return nil }
    return unit.id
  }

  /// Whether it's a counterspell.
  var counters: Bool {
    if case .counters = self {
      return true
    }
    return false
  }

  /// The hits left in the ward of the
  /// unit named `name`, if it says that
  /// ward soaks something.
  func wardLeft(of name: String) -> Int? {
    guard case let .ward(unit, left) = self,
      unit == name
    else { return nil }
    return left
  }

  /// The status it takes off the unit
  /// named `name`, if it says so.
  func stripped(
    from name: String
  ) -> Status? {
    guard case let .strips(unit, status)
      = self, unit == name
    else { return nil }
    return status
  }

  /// The status it leaves on the unit
  /// named `name`, if it's one landing
  /// there.
  func afflicts(_ name: String) -> Status? {
    guard case let .afflicted(unit, status)
      = self, unit == name
    else { return nil }
    return status
  }

  /// The layer of the unit named `name`
  /// that stops a status, and the status,
  /// if it says so.
  func stopper(
    for name: String
  ) -> (layer: String, status: Status)? {
    guard case let .stops(
      unit, layer, status
    ) = self, unit.name == name
    else { return nil }
    return (layer, status)
  }
}
