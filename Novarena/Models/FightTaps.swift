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
    lifted: Bool,
    feet: [Int: Point] = [:]
  ) {
    if moved {
      if moving || chosen != nil {
        place(point)
      }
    } else if lifted {
      tap(point, feet: feet)
    }
  }

  /// A tap on the arena at `point`. On a
  /// unit (or within 30 cm of another: the
  /// unit on turn's own circle is exact,
  /// so a tap just beside it plans a short
  /// move), it's picked (`select`).
  /// Anywhere else drops the unit picked,
  /// and the skill planned (from
  /// 0.0.40: nothing could clear a pick);
  /// then on a wall, a skill picked that
  /// can be used on it aims at it, else
  /// it's shown (`note`); but with a
  /// skill aimed at a spot picked, a
  /// tap off the walls aims it there
  /// (`aim(spot:)`); with the move
  /// open, the spot is planned; without,
  /// the ground there is shown. Any tap
  /// drops what the last showed. While
  /// Wait chooses which way to face, a
  /// tap anywhere is the spot to face.
  func tap(
    _ point: Point,
    feet: [Int: Point] = [:]
  ) {
    note = nil
    guard let actor else {
      return
    }
    guard !facing else {
      faced = point
      return
    }
    let other = battle.units.first {
      $0.isUp && $0.id != actor.id
        && Self.covers(
          $0, point, by: 30, feet: feet
        )
    }
    let mine = Self.covers(
      actor, point, by: 0, feet: feet
    )
    let unit = other ?? (mine ? actor : nil)
    if let unit {
      select(unit.id)
      return
    }
    if spotted(chosen),
      wall(at: point) == nil {
      inspected = nil
      aim(spot: point)
      return
    }
    unpick()
    if let wall = wall(at: point) {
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

  /// Drops the unit picked, the skill
  /// planned (as Cancel does) and the ally
  /// an order is aimed at.
  func unpick() {
    inspected = nil
    orderTarget = nil
    cancel()
  }

  /// A tap where unit `id` stands, at
  /// `place`: it's picked (`select`),
  /// though another unit's circle is
  /// nearer. A knocked-out unit's, or one
  /// with no unit on turn, is a tap on
  /// the floor it stands on (`tap`).
  func tap(
    unit id: Int,
    at place: Point,
    feet: [Int: Point] = [:]
  ) {
    guard battle.units[id].isUp,
      actor != nil, !facing else {
      tap(place, feet: feet)
      return
    }
    select(id)
  }

  /// Unit `id` picked, by a tap on it in
  /// the arena or on its portrait: on the
  /// commander's turn, the order picked is
  /// aimed at it, an ally centred
  /// (`pickAlly`); with a
  /// skill picked that can be used on it,
  /// aims it (`aim(at:)`), else a plan
  /// on another unit goes; the unit on
  /// turn, with the move open, clears the
  /// plan; with zones on, turns its zone
  /// on or off; with the move open, it's
  /// walked to, up close (`upClose`).
  /// Either way it's the unit picked
  /// (`inspected`): Status opens its
  /// card, and the move walks toward
  /// another (from 0.0.47, no note: the
  /// card says it all). The unit picked,
  /// tapped again, is dropped (`unpick`,
  /// from 0.0.48), its zone still turned
  /// on or off with zones on.
  func select(_ id: Int) {
    note = nil
    guard id != inspected else {
      unpick()
      if zoning, !isCommanding {
        watch(id)
      }
      return
    }
    inspected = id
    guard let actor else {
      return
    }
    guard !isCommanding else {
      pickAlly(id)
      return
    }
    guard !canAim(at: id) else {
      aim(at: id)
      return
    }
    // A plan on another unit goes, as
    // the picker's arrows drop it
    // (`pick`): the unit picked and the
    // plan agree.
    unplan()
    if id == actor.id, moving {
      undo()
    } else if zoning {
      watch(id)
    } else if moving {
      upClose()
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
  /// where the unit stands. A skill
  /// aimed with a spot aims where the
  /// unit stands (`aim(spot:)`), but
  /// not at the unit on turn's own
  /// feet: its plan stays.
  func aim(at id: Int) {
    guard !spotted(chosen) else {
      if id != actor?.id {
        aim(
          spot: battle.units[id].place,
          on: id
        )
      }
      return
    }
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

  /// Walks straight toward the unit
  /// picked, stopping just touching it
  /// (or at the edge of the range).
  func upClose() {
    guard let closeSpot else {
      return
    }
    place(closeSpot)
  }

  /// Where `upClose()` goes: just touching
  /// the unit picked, or as near as the
  /// unit on turn can go; none without
  /// one, or on a foe's or the
  /// commander's turn.
  var closeSpot: Point? {
    guard let unit = approached,
      let actor,
      !isPlayed, !isCommanding
    else { return nil }
    return battle.reachable(
      toward: Self.touching(
        unit, from: actor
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
    by slack: Int,
    feet: [Int: Point] = [:]
  ) -> Bool {
    let radius = unit.unit.size.radius
      + slack
    let foot = feet[unit.id] ?? unit.place
    let across = point.x - foot.x
    let down = point.y - foot.y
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

  /// Whether Get in reach can go: the
  /// planned skill is out of reach, and
  /// a walk this turn gets it there,
  /// however short (Dot's review: a
  /// centimetre counts here, as it
  /// makes the skill usable).
  var canGetInReach: Bool {
    reachSpot != nil
  }

  /// Where getting in reach goes: just
  /// into the planned skill's reach, the
  /// walk `Battle.approach` plans (where
  /// the unit stands, if it reaches from
  /// there). None without a plan, in
  /// reach (so it's never the planned
  /// spot), or out of reach this turn.
  private var reachSpot: Point? {
    guard let aimed, let actor, !canUse,
      let turn = walkIn(aimed),
      turn.action != nil
    else { return nil }
    return turn.before ?? actor.place
  }

  /// Moves the planned spot just into
  /// the planned skill's reach
  /// (`reachSpot`), the skill still
  /// planned (from 0.0.48: the move
  /// listed every skill's reach). The
  /// walk is the aim's, as `aim(at:)`'s:
  /// Cancel puts the planned spot back
  /// (Dot's review).
  func getInReach() {
    guard let reachSpot else {
      return
    }
    aimMoves()
    place(reachSpot)
  }
}
