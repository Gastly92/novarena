/// Using an ability: the action of a
/// turn, or a bonus one.
public extension Battle {
  /// The unit on turn uses `ability` (its
  /// index in the unit's list) on `target`
  /// (an id: a unit's, or a wall's,
  /// `target(wall:)`): `use(_:reacting:)`.
  mutating func use(
    _ ability: Int,
    on target: Int,
    reacting: Bool = true
  ) throws(Mistake) {
    try use(
      Action(ability, on: target),
      reacting: reacting
    )
  }

  /// The unit on turn takes `action` (an
  /// ability on a unit, a wall or a
  /// spot), from where it stands: its
  /// main action, or a bonus one if its
  /// group has uses left this turn,
  /// turned to what it's used on
  /// (`look`). A foe who can counter it
  /// does, unless `reacting` is off (its
  /// side said no).
  mutating func use(
    _ action: Action,
    reacting: Bool = true
  ) throws(Mistake) {
    let mover = try ready()
    let chosen = try check(
      action, by: mover, at: mover.place
    )
    guard isFree(chosen) else {
      throw .acted
    }
    let counter = reacting
      ? countering(action) : nil
    begin(mover)
    if let spot = action.spot,
      chosen.aim != .unit {
      look(mover.id, toward: spot)
    } else if wall(
      of: action.target
    ) == nil {
      look(
        mover.id,
        toward: units[action.target].place
      )
    }
    count(chosen)
    units[mover.id].pay(for: chosen)
    units[mover.id].shown
      .insert(action.ability)
    log.append(.uses(
      mover.unit.name,
      chosen.name,
      target: aimName(chosen, action)
    ))
    if let counter {
      countered(counter)
    } else {
      resolve(chosen, action, by: mover.id)
    }
    if let side = winner {
      progress = nil
      log.append(.wins(side))
    }
  }

  /// What `chosen`, used as `action` by
  /// unit `actor` and not countered,
  /// does: wears a wall, lands on
  /// everyone round it or round its
  /// spot, gives its status, heals, or
  /// hits its target.
  private mutating func resolve(
    _ chosen: Ability,
    _ action: Action,
    by actor: Int
  ) {
    let target = action.target
    if let wall = wall(of: target) {
      chip(wall, with: chosen, from: actor)
    } else if chosen.aim == .around {
      sweep(chosen, from: actor)
    } else if let spot = action.spot,
      case let .blast(radius) = chosen.aim {
      blast(
        chosen,
        within: radius,
        of: spot,
        from: actor
      )
    } else if let spot = action.spot,
      chosen.aim.isShape {
      shape(
        chosen, toward: spot, from: actor
      )
    } else if let status = chosen.grants {
      grant(status, to: target)
    } else if chosen.kind.heals {
      heal(target, with: chosen)
    } else {
      hit(
        units[target],
        with: chosen,
        from: actor
      )
    }
  }

  /// Counts `chosen` against the turn: its
  /// main action's weight, or a use of
  /// its bonus group.
  private mutating func count(
    _ chosen: Ability
  ) {
    if let bonus = chosen.bonus {
      let group = bonus.group
      let used = progress?.bonuses[group]
        ?? 0
      progress?.bonuses[group] = used + 1
    } else {
      progress?.weight = chosen.weight
    }
  }
}
