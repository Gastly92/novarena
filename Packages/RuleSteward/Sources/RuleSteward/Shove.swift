extension Size {
  /// How far a knockback moves a unit
  /// this big, in percent of the skill's
  /// push: the small fly, the large
  /// barely budge, the huge don't.
  var shoved: Int {
    switch self {
    case .small:
      150
    case .medium:
      100
    case .large:
      50
    case .huge:
      0
    }
  }
}

extension Battle {
  /// How far apart the spots tried along
  /// a knockback are, in centimetres.
  static let shoveStep = 10

  /// Where a knockback of `distance`
  /// centimetres from `origin` leaves
  /// `unit`: straight away from it, by
  /// its size's share, a step at a time
  /// (the last one whatever is left),
  /// stopping before the first spot it
  /// doesn't fit (the arena's edge, a
  /// wall, someone else, raised ground
  /// it can't climb) or that lies higher
  /// than the spot before it (a ledge
  /// stops it; it can be knocked down
  /// off one). Where it stands, if it can't
  /// move, or stands on `origin`.
  func shoved(
    _ unit: BattleUnit,
    from origin: Point,
    by distance: Int
  ) -> Point {
    let start = unit.place
    let reach = distance
      * unit.unit.size.shoved / 100
    let gap = Geometry.rootUp(
      origin.squared(to: start)
    )
    guard let goal = start.away(
      from: origin, by: gap + reach
    ) else { return start }
    let steps = stride(
      from: Self.shoveStep,
      to: reach,
      by: Self.shoveStep
    )
    var spot = start
    for step in Array(steps) + [reach] {
      let next = start.toward(goal, by: step)
      guard fits(unit, at: next),
        arena.rise(at: next)
          <= arena.rise(at: spot)
      else { break }
      spot = next
    }
    return spot
  }

  /// Knocks unit `target` back from unit
  /// `actor` by `ability`'s push, if it
  /// has one, logged if it moves, burning
  /// ground on the way burning it. Only
  /// if the hit wore a layer (its layers
  /// were `before`; not through a ward,
  /// nor if immune) and left it up.
  mutating func shove(
    _ target: Int,
    from actor: Int,
    with ability: Ability,
    worn before: [Int]
  ) {
    guard let push = ability.push,
      units[target].isUp,
      units[target].layers != before
    else { return }
    let spot = shoved(
      units[target],
      from: units[actor].place,
      by: push
    )
    guard spot != units[target].place else {
      return
    }
    log.append(.shoved(
      units[target].unit.name, spot
    ))
    cross(target, along: [spot])
  }
}
