/// Walking into reach: straight, or
/// round what's in the way.
extension Battle {
  /// `mover`'s turn for using `ability` on
  /// `target`: straight there, just far
  /// enough to reach, then the ability if
  /// it reaches by then; round what's in
  /// the way (`detour`) if the straight
  /// way or the spot isn't clear, crosses
  /// rough ground or comes onto burning
  /// ground, a wall would hide the target
  /// there, or a difference in height
  /// keeps it out of reach, the way there
  /// looked up in `ways`.
  func approach(
    _ ability: Int,
    on target: Int,
    by mover: BattleUnit,
    ways: Ways = Ways()
  ) -> Turn {
    let foe = units[target]
    let chosen = mover.unit
      .abilities[ability]
    let action = Action(ability, on: target)
    let start = mover.place
    if reaches(
      chosen, from: start, by: mover, to: foe
    ) {
      return Turn(action: action)
    }
    let limit = chosen.reach.limit(
      from: mover.unit.size.radius,
      to: foe.unit.size.radius
    )
    // 2 more than the gap, so the rounding
    // in `toward` still ends in reach.
    let gap = Geometry.rootUp(
      start.squared(to: foe.place)
    ) - limit + 2
    let movement = mover.spendable(
      in: .movement
    )
    let spot = start.toward(
      foe.place, by: min(gap, movement)
    )
    let near = reaches(
      chosen, from: spot, by: mover, to: foe
    )
    // In range there but behind a wall (or
    // already in range here): no use
    // walking straight in.
    let hidden = !near && inRange(
      chosen, from: spot, by: mover, to: foe
    )
    let affords = arena.walk(
      from: start, to: spot
    ) <= movement
    // Walked the whole gap yet out of
    // reach: height in the way.
    let short = !near && gap <= movement
    let clear = isClear(
      from: start, to: spot, for: mover
    )
    guard gap > 0, !hidden, !short, affords,
      clear, fits(mover, at: spot),
      !arena.burns(spot),
      arena.fires(from: start, to: spot)
        .isEmpty
    else {
      return detour(
        action, by: mover, ways: ways
      )
    }
    return Turn(
      before: spot,
      action: near ? action : nil
    )
  }
}

extension Battle {
  /// `mover`'s turn for `action` round
  /// what's in the way (`walk`): through
  /// allies, unless only the way round
  /// them reaches (from 0.0.46: a way
  /// through an ally right in front of
  /// the target reached only from on top
  /// of it), or only it moves at all
  /// (Dot's review: with no way round,
  /// the walk through was dropped).
  private func detour(
    _ action: Action,
    by mover: BattleUnit,
    ways: Ways
  ) -> Turn {
    let through = walk(
      action, by: mover, ways: ways
    )
    guard through.action == nil else {
      return through
    }
    let round = walk(
      action,
      by: mover,
      ways: ways,
      round: true
    )
    return round.action == nil
      && through.before != nil
      ? through : round
  }

  /// `mover`'s turn for `action` along its
  /// way to the target (round allies if
  /// `round`):
  /// toward the target, to the first spot
  /// (every 5 cm) it fits and reaches
  /// from, off burning ground if it can,
  /// then the action; else as far as it
  /// can go and fits, off burning ground,
  /// without it; else it stays put. It
  /// walks through fire only if its way
  /// to the target does.
  private func walk(
    _ action: Action,
    by mover: BattleUnit,
    ways: Ways,
    round: Bool = false
  ) -> Turn {
    let foe = units[action.target]
    let chosen = mover.unit
      .abilities[action.ability]
    let movement = mover.spendable(
      in: .movement
    )
    guard let legs = ways.path(
      to: foe.id,
      by: mover,
      in: self,
      round: round
    ) else { return Turn() }
    let most = min(
      length(of: legs, for: mover), movement
    )
    let burns = isHot(legs, by: mover)
    let walkable = { (spot: Point) in
      guard fits(mover, at: spot),
        let way = path(for: mover, to: spot)
      else { return false }
      return length(of: way, for: mover)
        <= movement
        && (burns || !isHot(way, by: mover))
    }
    let spots = stride(
      from: 5, through: most, by: 5
    ).map {
      along(legs, for: mover, by: $0)
    }
    let reaching = spots.lazy.filter {
      reaches(
        chosen, from: $0, by: mover, to: foe
      ) && walkable($0)
    }
    let cool = reaching.first {
      !arena.burns($0)
    }
    if let spot = cool ?? reaching.first {
      return Turn(
        before: spot, action: action
      )
    }
    let spot = spots.reversed().first {
      !arena.burns($0) && walkable($0)
    }
    return Turn(before: spot)
  }
}
