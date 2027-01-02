/// Where units can go, and what they
/// reach from there.
extension Battle {
  /// Whether `mover` fits at `spot`:
  /// inside the arena, off raised ground
  /// if it can't climb, clear of everyone
  /// else up.
  func fits(
    _ mover: BattleUnit,
    at spot: Point
  ) -> Bool {
    let size = mover.unit.size
    let room = arena.holds(spot, size: size)
    let climbs = size.climbs
      || arena.rise(at: spot) == 0
    return room && climbs
      && blocker(of: mover, at: spot) == nil
  }

  /// Someone up, other than `mover`, that
  /// a circle of `mover`'s size at `spot`
  /// would overlap.
  func blocker(
    of mover: BattleUnit,
    at spot: Point
  ) -> BattleUnit? {
    units.first {
      overlaps($0, mover, at: spot)
    }
  }

  /// Whether `other`, up and not `mover`,
  /// would overlap `mover`'s circle at
  /// `spot`.
  func overlaps(
    _ other: BattleUnit,
    _ mover: BattleUnit,
    at spot: Point
  ) -> Bool {
    let apart = mover.unit.size.radius
      + other.unit.size.radius
    return other.id != mover.id && other.isUp
      && other.place.squared(to: spot)
        < apart * apart
  }

  /// Whether `ability`, used by `mover`
  /// from `spot`, reaches `target`: in
  /// range, and in sight.
  func reaches(
    _ ability: Ability,
    from spot: Point,
    by mover: BattleUnit,
    to target: BattleUnit
  ) -> Bool {
    inRange(
      ability,
      from: spot,
      by: mover,
      to: target
    ) && sees(from: spot, to: target.place)
  }

  /// Whether `target` is within
  /// `ability`'s range, used by `mover`
  /// from `spot`, seen or not: measured
  /// between the two at their grounds'
  /// heights, a ranged skill reaching as
  /// much further as it's higher up, a
  /// melee one counting only the height
  /// past `Battle.stretch`.
  func inRange(
    _ ability: Ability,
    from spot: Point,
    by mover: BattleUnit,
    to target: BattleUnit
  ) -> Bool {
    let measured = span(
      ability,
      from: spot,
      by: mover,
      to: target.place,
      radius: target.unit.size.radius
    )
    return measured.apart
      <= measured.limit * measured.limit
  }

  /// The same for a spot, `aim`: as a
  /// unit of no size there.
  func inRange(
    _ ability: Ability,
    from spot: Point,
    by mover: BattleUnit,
    at aim: Point
  ) -> Bool {
    let measured = span(
      ability,
      from: spot,
      by: mover,
      to: aim,
      radius: 0
    )
    return measured.apart
      <= measured.limit * measured.limit
  }

  /// What `inRange` compares: the
  /// distance between `spot` and
  /// `place` (a target of `radius`),
  /// squared, with the height that
  /// counts, and how far `ability`
  /// reaches.
  private func span(
    _ ability: Ability,
    from spot: Point,
    by mover: BattleUnit,
    to place: Point,
    radius: Int
  ) -> (apart: Int, limit: Int) {
    let rise = arena.rise(at: spot)
      - arena.rise(at: place)
    var limit = ability.reach.limit(
      from: mover.unit.size.radius,
      to: radius
    )
    var height = abs(rise)
    if case .ranged = ability.reach {
      limit += max(rise, 0)
    } else {
      height = max(height - Self.stretch, 0)
    }
    let level = spot.squared(to: place)
    return (level + height * height, limit)
  }

  /// How many centimetres the unit on
  /// turn, standing at `spot`, is short of
  /// having unit `target` in range of its
  /// ability `ability` (as `inRange`
  /// measures, rounded up); 0 in range,
  /// seen or not. None if nobody is on
  /// turn, or `target` is no unit (a
  /// wall).
  public func shortfall(
    _ ability: Int,
    from spot: Point,
    to target: Int
  ) -> Int? {
    guard let mover = try? ready(),
      units.indices.contains(target)
    else { return nil }
    let foe = units[target]
    let measured = span(
      mover.unit.abilities[ability],
      from: spot,
      by: mover,
      to: foe.place,
      radius: foe.unit.size.radius
    )
    let apart = Geometry.rootUp(
      measured.apart
    )
    return max(apart - measured.limit, 0)
  }

  /// How far up or down, in centimetres,
  /// melee reaches as if on the level.
  static let stretch = 50

  /// Whether the straight line from `spot`
  /// to `other` (two units' middles, or a
  /// unit's and a spot on wall `target`)
  /// passes no standing wall but
  /// `target`. Units don't block sight.
  func sees(
    from spot: Point,
    to other: Point,
    besides target: Int? = nil
  ) -> Bool {
    !arena.walls.indices.contains {
      let wall = arena.walls[$0]
      return $0 != target && wall.isStanding
        && wall.blocks(
          from: spot, to: other, radius: 0
        )
    }
  }
}
