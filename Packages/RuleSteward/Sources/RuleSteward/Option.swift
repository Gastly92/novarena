/// A mind's option: one ability walked
/// toward one unit.
extension Battle {
  /// The turn that walks `mover` into
  /// reach of `target` and uses ability
  /// `index` (aimed around, on itself,
  /// catching `target`; aimed at a
  /// spot, on the spot that does the
  /// most, `blastOption`), or
  /// walks toward it; and how much that
  /// would wear away (`estimate`), on
  /// everyone caught.
  func option(
    _ index: Int,
    toward target: BattleUnit,
    by mover: BattleUnit,
    ways: Ways
  ) -> (turn: Turn, amount: Int) {
    let ability = mover.unit.abilities[index]
    var turn = approach(
      index,
      on: target.id,
      by: mover,
      ways: ways
    )
    let spot = turn.before ?? mover.place
    var hit = [target]
    if ability.aim == .around {
      turn.action = turn.action.map { _ in
        Action(index, on: mover.id)
      }
      hit = swept(
        ability, from: spot, by: mover
      )
    }
    if ability.aim.isShape {
      // Straight at the foe, catching
      // whoever else is in the way.
      turn.action = turn.action.map { _ in
        Action(
          index,
          on: mover.id,
          at: target.place
        )
      }
      hit = shaped(
        ability,
        toward: target.place,
        from: spot,
        by: mover
      )
    }
    if case let .blast(size) = ability.aim {
      return blastOption(
        index, within: size, by: mover, turn
      )
    }
    let total = hit.map {
      estimate(
        ability,
        by: mover,
        on: $0,
        from: spot
      )
    }
    .reduce(0, +)
    return (turn, total)
  }

  /// `turn`, a walk toward a foe, with
  /// ability `index`, a blast of
  /// `radius`, aimed at the spot that
  /// does the most (`blastSpot`): from
  /// where the walk ends, if that's in
  /// reach of the foe; else from where
  /// `mover` stands, with no walk, or
  /// failing that from where the walk
  /// ends, as a spot short of a foe
  /// can still catch it (Dot's review
  /// of 0.0.95). The walk alone, if no
  /// spot catches anyone.
  private func blastOption(
    _ index: Int,
    within radius: Int,
    by mover: BattleUnit,
    _ turn: Turn
  ) -> (turn: Turn, amount: Int) {
    var turn = turn
    let ability = mover.unit.abilities[index]
    let end = turn.before ?? mover.place
    let stands = turn.action == nil
      ? [mover.place, end] : [end]
    for stand in stands {
      let best = blastSpot(
        index,
        within: radius,
        by: mover,
        from: stand
      ) {
        estimate(
          ability,
          by: mover,
          on: $0,
          from: stand
        )
      }
      if let spot = best.spot {
        if stand == mover.place {
          turn.before = nil
        }
        turn.action = Action(
          index, on: mover.id, at: spot
        )
        return (turn, best.amount)
      }
    }
    turn.action = nil
    return (turn, 0)
  }
}
