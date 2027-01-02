import RuleSteward

/// Skills aimed at a spot (0.0.95), or
/// toward one (a cone or a line,
/// 0.0.96): a tap on the ground, or on
/// a unit, aims one there; its plan is
/// on the unit on turn, with the spot.
extension Fight {
  /// Whether `skill` is aimed with a
  /// spot: at it, or as a cone or a
  /// line toward it. Not for any other,
  /// or with nobody on turn.
  func spotted(_ skill: Int?) -> Bool {
    let all = actor?.unit.abilities ?? []
    guard let skill,
      all.indices.contains(skill)
    else { return false }
    switch all[skill].aim {
    case .blast, .cone, .line:
      return true
    case .unit, .around:
      return false
    }
  }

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
  /// use it on unit `id`: aimed with a
  /// spot, on itself and the spot
  /// planned (`aimed`), or with none
  /// planned, where `id` stands (another
  /// unit's place; no spot for itself
  /// or a wall, so it can't be used).
  func action(
    _ skill: Int,
    on id: Int
  ) -> Action {
    guard spotted(skill), let actor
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

  /// Aims the picked skill, one aimed
  /// with a spot, at `spot`: planned
  /// there (`plan`), first planning the
  /// walk into reach if it can't be
  /// used from the planned spot, as
  /// `aim(at:)` does for a unit: for
  /// one aimed at the spot, straight
  /// toward it (`Battle.approach(_:at:)`);
  /// for a cone or a line, toward unit
  /// `id`, if the spot is where it
  /// stands (with a tap on the ground
  /// it only turns, and the unit moves
  /// by hand). Nothing for a spot
  /// outside the arena, or any other
  /// skill.
  func aim(
    spot: Point,
    on id: Int? = nil
  ) {
    guard let chosen, let actor,
      spotted(chosen)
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
      let turn = blast(chosen) == nil
        ? id.flatMap {
          battle.approach(chosen, on: $0)
        }
        : battle.approach(chosen, at: spot)
      planWalk(turn)
    }
    plan(action)
  }

  /// Plans the walk of `turn`, into
  /// reach or as far as the unit can
  /// go, or none if it has none; the
  /// plan by hand is kept for Cancel
  /// (`aimMoves`). With no turn (a cone
  /// or a line aimed at the ground),
  /// the plan stays.
  private func planWalk(_ turn: Turn?) {
    guard let turn else {
      return
    }
    aimMoves()
    if let stop = turn.before {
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
  /// its target; none for a cone or a
  /// line, which has no one spot to
  /// reach.
  func walkIn(_ aimed: Action) -> Turn? {
    guard let spot = aimed.spot else {
      return battle.approach(
        aimed.ability, on: aimed.target
      )
    }
    let skill = aimed.ability
    return blast(skill).flatMap { _ in
      battle.approach(skill, at: spot)
    }
  }

  /// The outline of the planned skill,
  /// a cone or a line, from the planned
  /// spot: the arena shades it. Empty
  /// for any other, or with no plan.
  var shapeOutline: [Point] {
    aimed.map {
      battle.outline(of: $0, from: ghost)
    } ?? []
  }
}
