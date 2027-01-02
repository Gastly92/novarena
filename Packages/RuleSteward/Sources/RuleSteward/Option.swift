/// A mind's option: one ability walked
/// toward one unit.
extension Battle {
  /// The turn that walks `mover` into
  /// reach of `target` and uses ability
  /// `index` (aimed around, on itself,
  /// catching `target`; aimed at a
  /// spot, on the spot that does the
  /// most from there, `blastSpot`), or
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
    let amount = { (unit: BattleUnit) in
      estimate(
        ability,
        by: mover,
        on: unit,
        from: spot
      )
    }
    if turn.action != nil,
      case let .blast(radius) = ability.aim {
      let best = blastSpot(
        index,
        within: radius,
        by: mover,
        from: spot,
        amount: amount
      )
      turn.action = best.spot.map {
        Action(
          index, on: mover.id, at: $0
        )
      }
      return (turn, best.amount)
    }
    return (
      turn, hit.map(amount).reduce(0, +)
    )
  }
}
