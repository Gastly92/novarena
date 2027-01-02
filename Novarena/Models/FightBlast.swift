import RuleSteward

/// Skills aimed at a spot (0.0.95): a
/// tap on the ground, or on a unit,
/// aims one there; its plan is on the
/// unit on turn, with the spot.
extension Fight {
  /// How far round its spot `skill`
  /// lands, in centimetres, if it's
  /// aimed at a spot; none for any
  /// other, or with nobody on turn.
  func blast(_ skill: Int?) -> Int? {
    let all = actor?.unit.abilities ?? []
    guard let skill,
      all.indices.contains(skill),
      case let .blast(radius) =
        all[skill].aim
    else { return nil }
    return radius
  }

  /// `skill`, as the unit on turn would
  /// use it on unit `id`: aimed at a
  /// spot, on itself and the spot
  /// planned (`aimed`), or with none
  /// planned, where `id` stands (another
  /// unit's place; no spot for itself
  /// or a wall, so it can't be used).
  func action(
    _ skill: Int,
    on id: Int
  ) -> Action {
    guard blast(skill) != nil, let actor
    else { return Action(skill, on: id) }
    let units = battle.units
    let there = units.indices.contains(id)
      && id != actor.id
      ? units[id].place : nil
    let spot = aimed?.ability == skill
      ? aimed?.spot : there
    return Action(
      skill, on: actor.id, at: spot
    )
  }

  /// Aims the picked skill, one aimed at
  /// a spot, at `spot`: planned there
  /// (`plan`), first planning the walk
  /// straight into reach if it doesn't
  /// reach from the planned spot
  /// (`Battle.approach(_:at:)`), as
  /// `aim(at:)` does for a unit. Nothing
  /// for a spot outside the arena, or
  /// any other skill.
  func aim(spot: Point) {
    guard let chosen, let actor,
      blast(chosen) != nil
    else { return }
    let action = Action(
      chosen, on: actor.id, at: spot
    )
    do {
      _ = try battle.forecast(
        Turn(before: ghost, action: action)
      )
    } catch .badTarget {
      return
    } catch {
      walkToward(spot, with: chosen)
    }
    plan(action)
  }

  /// Plans the walk straight into reach
  /// of `spot` for `skill`, or as far
  /// as the unit can go; the plan by
  /// hand is kept for Cancel
  /// (`aimMoves`).
  private func walkToward(
    _ spot: Point,
    with skill: Int
  ) {
    let turn = battle.approach(
      skill, at: spot
    )
    aimMoves()
    if let stop = turn?.before {
      place(stop)
    } else {
      undo()
    }
  }

  /// Where the planned skill lands, and
  /// how far round: the arena shades
  /// it. None unless one aimed at a
  /// spot is planned.
  var blastRing: ArenaDrawing.Ring? {
    guard let aimed, let spot = aimed.spot,
      let radius = blast(aimed.ability)
    else { return nil }
    return ArenaDrawing.Ring(
      center: spot, radius: radius
    )
  }

  /// The walk into reach for the planned
  /// skill `aimed`: toward its spot, or
  /// its target.
  func walkIn(_ aimed: Action) -> Turn? {
    aimed.spot.map {
      battle.approach(aimed.ability, at: $0)
    } ?? battle.approach(
      aimed.ability, on: aimed.target
    )
  }
}
