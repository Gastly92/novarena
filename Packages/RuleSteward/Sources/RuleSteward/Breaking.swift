/// Breaking walls: skills aimed at them,
/// by a target id after every unit's.
public extension Battle {
  /// The id a skill aims at wall `index`
  /// by: after every unit's.
  func target(wall index: Int) -> Int {
    units.count + index
  }

  /// The name of what target id `target`
  /// aims at: a wall's or a unit's.
  func name(of target: Int) -> String {
    wall(of: target).map {
      arena.walls[$0].name
    } ?? units[target].unit.name
  }

  /// The wall target id `target` aims at;
  /// none for a unit's.
  func wall(of target: Int) -> Int? {
    let index = target - units.count
    return arena.walls.indices
      .contains(index) ? index : nil
  }
}

extension Battle {
  /// `chosen`, if `mover` can use it on
  /// wall `index` from `spot`: an attack
  /// on a wall still standing, reaching
  /// its nearest spot, in sight of it.
  func check(
    _ chosen: Ability,
    wall index: Int,
    by mover: BattleUnit,
    at spot: Point
  ) throws(Mistake) -> Ability {
    let wall = arena.walls[index]
    guard wall.isStanding,
      !chosen.kind.heals
    else { throw .badTarget }
    guard mover.affords(chosen) else {
      throw .cantAfford
    }
    let near = wall.nearest(to: spot)
    let limit = chosen.reach.limit(
      from: mover.unit.size.radius, to: 0
    )
    guard spot.squared(to: near)
      <= limit * limit
    else { throw .outOfReach }
    guard sees(
      from: spot, to: near, besides: index
    ) else { throw .unseen }
    return chosen
  }

  /// `ability` from `actor` wears wall
  /// `index` down, by its matchup with the
  /// wall's material, breaking it at 0.
  mutating func chip(
    _ index: Int,
    with ability: Ability,
    from actor: Int
  ) {
    let wall = arena.walls[index]
    let amount = Rules.damage(
      ability,
      by: units[actor].unit,
      intensity: Rules.intensity(at: tick)
    )
    let matchup = Rules.matchup(
      ability.kind, wall.material
    )
    let lost = min(
      amount * matchup.percent / 100,
      wall.left
    )
    let left = wall.left - lost
    arena.walls[index].left = left
    log.append(.chips(
      wall.name, lost: lost, left: left
    ))
    if left == 0 {
      log.append(.breaks(wall.name))
    }
  }
}
