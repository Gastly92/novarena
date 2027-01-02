/// What a turn does beyond wearing
/// layers away, weighed in points of
/// damage, so the tactical mind can
/// choose by it (0.0.76).
extension Effect {
  /// What leaving it on a foe for
  /// `turns` is worth: a burn its power
  /// a turn (Burning, 300); a tax 4 a
  /// percent a turn (Shocked, 200); a
  /// hobble 1 a percent a turn (Chilled,
  /// 100); a stun 5 a tick (Stunned,
  /// 150); a shelter over 100 (a hex: it
  /// takes more) 4 a percent a turn
  /// (Condemned, 200); a lock 50 a turn
  /// (on a unit with that pool:
  /// `idle`). A tax under 100 (a haste)
  /// counts against. Nothing for one
  /// that helps. A harm counts by the
  /// battle's `intensity`, in percent,
  /// as it lands by it.
  func worth(
    for turns: Int,
    at intensity: Int
  ) -> Int {
    switch self {
    case let .harm(power, _):
      power * intensity / 100 * turns

    case let .tax(percent):
      (percent - 100) * 4 * turns

    case let .hobble(percent):
      (100 - percent) * turns

    case let .stun(ticks):
      ticks * 5

    case let .shelter(percent):
      max(0, percent - 100) * 4 * turns

    case .lock:
      50 * turns

    case .might, .mend:
      0
    }
  }

  /// What taking it off a unit with
  /// `turns` of it left is worth
  /// (0.0.92), to a foe's loss or an
  /// ally's gain: what it's worth to
  /// leave (`worth`); a might, a
  /// shelter or a tax 4 a percent a
  /// turn either way (Shrouded, 100 a
  /// turn); a mend its power a turn; a
  /// stun nothing, its wait already
  /// served.
  func relief(
    for turns: Int,
    at intensity: Int
  ) -> Int {
    switch self {
    case .stun:
      0

    case let .might(percent),
      let .shelter(percent),
      let .tax(percent):
      abs(percent - 100) * 4 * turns

    case let .mend(power):
      power * turns

    case .harm, .hobble, .lock:
      worth(for: turns, at: intensity)
    }
  }
}

extension Effect {
  /// Whether it's a might.
  var isMight: Bool {
    if case .might = self {
      return true
    }
    return false
  }

  /// Whether it's a mend.
  var isMend: Bool {
    if case .mend = self {
      return true
    }
    return false
  }
}

public extension Effect {
  /// Whether it does nothing to `unit`:
  /// a lock on a pool it hasn't.
  func idle(
    on unit: BattleUnit
  ) -> Bool {
    guard case let .lock(kind) = self
    else { return false }
    return !unit.unit.pools.contains {
      $0.kind == kind
    }
  }
}

extension Status {
  /// What leaving it on foe `unit` for
  /// its full turns is worth: each of
  /// its effects that does something to
  /// it (`Effect.worth`).
  func worth(
    at intensity: Int,
    on unit: BattleUnit
  ) -> Int {
    effects.filter { !$0.idle(on: unit) }
      .map {
        $0.worth(for: turns, at: intensity)
      }
      .reduce(0, +)
  }
}

extension Ground {
  /// Its power if it burns; else 0.
  var power: Int {
    if case let .burning(power) = footing {
      return power
    }
    return 0
  }
}

extension Arena {
  /// The power of the burning ground at
  /// `point`; 0 on any other.
  func heat(at point: Point) -> Int {
    ground(at: point)?.power ?? 0
  }
}

extension Battle {
  /// What the fire `mover` comes onto
  /// walking to `spot` would do to it on
  /// its turn, before layers.
  func toll(
    of spot: Point,
    to mover: BattleUnit
  ) -> Int {
    let legs = path(for: mover, to: spot)
    let powers = [legs].compactMap(\.self)
      .flatMap {
        arena.fires(
          from: mover.place, along: $0
        )
      }
      .map(\.ground.power)
    return powers.reduce(0, +) * intensity(
      at: max(tick, mover.nextTurn)
    ) / 100
  }
}

public extension Forecast {
  /// Everyone it lands on: the strike's
  /// unit or wall, then each its area
  /// catches.
  var hits: [Strike] {
    [strike].compactMap(\.self) + splashes
  }
}

extension Battle {
  /// What `forecast`, of a turn by
  /// `mover` that left the battle as
  /// `after`, is worth besides damage:
  /// each status it takes off (a foe's
  /// that helps it, an ally's that
  /// harms: `relief`),
  /// each status it leaves on a foe, 5 a
  /// point it drains of what the foe
  /// holds in that pool, and the heat of
  /// the ground each unit up now stands
  /// on: a foe's more than before, where
  /// it stood (the reeds lit under it),
  /// counts for (pushed onto fire, it has
  /// burned already, as damage), an ally's
  /// against, and all of `mover`'s own
  /// against, even if it knocked it out
  /// (`score` counts that too). Burns
  /// and heat count by the intensity on
  /// `mover`'s turn.
  func worth(
    of forecast: Forecast,
    after: Self,
    by mover: BattleUnit
  ) -> Int {
    var worth = 0
    let intensity = intensity(
      at: max(tick, mover.nextTurn)
    )
    for hit in forecast.hits
    where units.indices.contains(hit.hit) {
      let foe = units[hit.hit]
      worth += relief(
        of: hit.strips,
        on: foe,
        at: intensity
      )
      guard foe.side != mover.side else {
        continue
      }
      worth += hit.inflicts.map {
        $0.worth(at: intensity, on: foe)
      } ?? 0
      worth += hit.drains.map {
        5 * min(
          $0.amount, foe.amount(in: $0.kind)
        )
      } ?? 0
    }
    for unit in after.units
    where unit.isUp || unit.id == mover.id {
      let now = after.arena.heat(
        at: unit.place
      ) * intensity / 100
      let more = now - arena.heat(
        at: units[unit.id].place
      ) * intensity / 100
      if unit.id == mover.id {
        worth -= now
      } else if unit.place
        == units[unit.id].place {
        worth += unit.side == mover.side
          ? -more : more
      }
    }
    return worth
  }

  /// `turns`, each also with the stances
  /// `mover` can take first that make
  /// its hits harder (one that can't be
  /// played scores nothing, so the turn
  /// without them stands).
  func primed(
    _ turns: [Turn],
    by mover: BattleUnit
  ) -> [Turn] {
    let all = mover.unit.abilities
    let opens = all.indices.filter {
      all[$0].bonus != nil
        && all[$0].grants?.effects
        .contains(where: \.isMight) == true
    }
    .map { Action($0, on: mover.id) }
    guard !opens.isEmpty else {
      return turns
    }
    return turns.flatMap { turn in
      var first = turn
      first.opens = opens
      return [first, turn]
    }
  }
}
