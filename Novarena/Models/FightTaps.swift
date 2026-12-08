import RuleSteward

/// Taps on the arena, by what's selected:
/// a skill, the zones, the move; outside
/// those, a tap shows what's there.
extension Fight {
  /// A touch on the arena at `point`: a
  /// drag (once it has `moved`) moves the
  /// plan there, with Move on or a skill
  /// picked (into reach, or not: the
  /// plan's line says); a tap counts once
  /// `lifted`.
  func touch(
    _ point: Point,
    moved: Bool,
    lifted: Bool
  ) {
    if moved {
      if moving || chosen != nil {
        place(point)
      }
    } else if lifted {
      tap(point)
    }
  }

  /// A tap on the arena at `point`. On a
  /// unit (or within 30 cm of another: the
  /// unit on turn's own circle is exact,
  /// so a tap just beside it plans a short
  /// move), it's picked (`select`). On a
  /// wall, a skill picked that can be used
  /// on it aims at it; else it's shown
  /// (`note`). Anywhere else, with the
  /// move open, it's planned; without, the
  /// ground there is shown. Any tap drops
  /// the foe picked to walk toward and
  /// what the last showed.
  func tap(_ point: Point) {
    approached = nil
    note = nil
    guard let actor else {
      return
    }
    let other = battle.units.first {
      $0.isUp && $0.id != actor.id
        && Self.covers($0, point, by: 30)
    }
    let mine = Self.covers(
      actor, point, by: 0
    )
    let unit = other ?? (mine ? actor : nil)
    if let unit {
      select(unit.id)
    } else if let wall = wall(at: point) {
      if canAim(at: wall) {
        aim(at: wall)
      } else {
        note = says(wall: wall)
      }
    } else if moving {
      place(point)
    } else {
      note = says(ground: point)
    }
  }

  /// A tap where unit `id` stands, at
  /// `place`: it's picked (`select`),
  /// though another unit's circle is
  /// nearer. A knocked-out unit's, or one
  /// with no unit on turn, is a tap on
  /// the floor it stands on (`tap`).
  func tap(unit id: Int, at place: Point) {
    guard battle.units[id].isUp,
      actor != nil else {
      tap(place)
      return
    }
    select(id)
  }

  /// Unit `id` picked, by a tap on it in
  /// the arena or on its portrait: on the
  /// commander's turn, the order picked is
  /// aimed at it (`aimOrder`); with a
  /// skill picked that can be used on it,
  /// aims it (`aim(at:)`); the unit on
  /// turn, with the move open, clears the
  /// plan; with zones on, turns its zone
  /// on or off; with the move open, a foe
  /// is picked to walk toward
  /// (`approach`), an ally walked to; else
  /// it's shown (`note`). Either way it's
  /// the unit Info opens (`inspected`).
  func select(_ id: Int) {
    approached = nil
    note = nil
    inspected = id
    guard let actor else {
      return
    }
    guard !isCommanding else {
      aimOrder(at: id)
      return
    }
    let unit = battle.units[id]
    if canAim(at: id) {
      aim(at: id)
    } else if id == actor.id, moving {
      undo()
    } else if zoning {
      watch(id)
    } else if moving {
      approach(unit, from: actor)
    } else {
      note = String(localized: """
        \(unit.unit.name), \
        \(unit.unit.kind)
        """)
    }
  }

  /// The target id of the standing wall
  /// `point` is on; none if it's on none.
  private func wall(
    at point: Point
  ) -> Int? {
    let walls = battle.arena.walls
    return walls.indices.first {
      walls[$0].isStanding
        && walls[$0].contains(point)
    }
    .map { battle.target(wall: $0) }
  }

  /// Plans the picked skill on unit `id`
  /// (`target(_:)`), first planning the
  /// move just into reach if it doesn't
  /// reach from the planned spot (or as
  /// far toward it as the unit can go this
  /// turn), or no move if it reaches from
  /// where the unit stands.
  func aim(at id: Int) {
    if !inReach(id), let chosen,
      let turn = battle.approach(
        chosen, on: id
      ) {
      aimMoves()
      if let spot = turn.before {
        place(spot)
      } else {
        undo()
      }
    }
    target(id)
  }

  /// With the move open, a tapped foe is
  /// picked to walk toward (`approached`),
  /// up close at first; "In range" changes
  /// that. An ally is walked to, just
  /// touching. Nothing on a foe's or the
  /// commander's turn.
  func approach(
    _ unit: BattleUnit,
    from actor: BattleUnit
  ) {
    guard !isFoesTurn, !isCommanding else {
      return
    }
    if unit.side == actor.side {
      walk(to: unit, from: actor)
    } else {
      approached = unit.id
      upClose()
    }
  }

  /// Walks straight toward the approached
  /// foe, stopping just touching it (or at
  /// the edge of the range).
  func upClose() {
    guard let closeSpot else {
      return
    }
    place(closeSpot)
  }

  /// Where `upClose()` goes: just touching
  /// the approached foe, or as near as
  /// the unit can go; none without one.
  var closeSpot: Point? {
    guard let id = approached, let actor
    else { return nil }
    return battle.reachable(
      toward: Self.touching(
        battle.units[id], from: actor
      )
    )
  }

  /// Whether going to `spot` would move
  /// the plan by at least a tenth of the
  /// unit's measure, the least the screen
  /// shows (no spot, no change).
  func changes(to spot: Point?) -> Bool {
    guard let spot, let actor else {
      return false
    }
    let now = ghost ?? actor.place
    let measure = actor.unit.pools.first {
      $0.kind == .movement
    }?.measure ?? .step
    let least = measure.centimetres / 10
    let across = spot.x - now.x
    let down = spot.y - now.y
    return across * across + down * down
      >= least * least
  }

  /// Walks to the edge of the picked
  /// skill's reach on the approached foe,
  /// or with none, the longest reach;
  /// backing away if nearer
  /// (`Battle.standoff`).
  func inRange() {
    guard let spot = rangeSpot else {
      return
    }
    place(spot)
  }

  /// Where `inRange()` goes
  /// (`Battle.standoff`); none without a
  /// foe approached, or if the unit can't
  /// get it in reach this turn (so the
  /// button doesn't promise what it can't
  /// do).
  var rangeSpot: Point? {
    guard let id = approached,
      let spot = battle.standoff(
        on: id, with: chosen
      ),
      let actor
    else { return nil }
    let skills = chosen.map { [$0] }
      ?? Array(actor.unit.abilities.indices)
    let reaches = skills.contains {
      let turn = Turn(
        before: spot,
        action: Action($0, on: id)
      )
      return (try? battle.forecast(turn))
        != nil
    }
    return reaches ? spot : nil
  }

  /// Plans a straight walk from `actor`
  /// toward `unit`, stopping just touching
  /// it (or at the edge of the range).
  private func walk(
    to unit: BattleUnit,
    from actor: BattleUnit
  ) {
    place(Self.touching(unit, from: actor))
  }

  /// Where `actor` would stand just
  /// touching `unit`, on the straight line
  /// between them.
  private static func touching(
    _ unit: BattleUnit,
    from actor: BattleUnit
  ) -> Point {
    let apart = actor.unit.size.radius
      + unit.unit.size.radius
    return unit.place.toward(
      actor.place, by: apart
    )
  }

  /// Whether `point` is on `unit`'s circle,
  /// or within `slack` cm of it.
  static func covers(
    _ unit: BattleUnit,
    _ point: Point,
    by slack: Int
  ) -> Bool {
    let radius = unit.unit.size.radius
      + slack
    let across = point.x - unit.place.x
    let down = point.y - unit.place.y
    return across * across + down * down
      <= radius * radius
  }

  /// Whether backing away would move the
  /// planned spot (`changes(to:)`): a
  /// skill is planned, and there's a spot
  /// further off it can go to.
  var canBackAway: Bool {
    changes(to: backSpot)
  }

  /// Where backing away goes: the edge of
  /// the planned skill's reach on its
  /// target, on the line from it through
  /// the planned spot (`Battle.standoff`;
  /// from 0.0.32: through where the unit
  /// stood, it went sideways), only if
  /// that's further from it than the plan
  /// (never closer: the edge on the
  /// straight line can be nearer, when the
  /// plan walked round someone). None
  /// without a plan.
  private var backSpot: Point? {
    guard let aimed, let actor,
      let spot = battle.standoff(
        on: aimed.target,
        with: aimed.ability,
        from: ghost
      )
    else { return nil }
    let foe = battle.units[aimed.target]
      .place
    let now = ghost ?? actor.place
    return spot.squared(to: foe)
      > now.squared(to: foe) ? spot : nil
  }

  /// Moves the planned spot back to the
  /// edge of the planned skill's reach
  /// (`backSpot`), the skill still
  /// planned. Nothing if it can't.
  func backAway() {
    guard let backSpot else {
      return
    }
    place(backSpot)
  }
}
