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
      to: target
    )
    return measured.apart
      <= measured.limit * measured.limit
  }

  /// What `inRange` compares: the
  /// distance between the two, squared,
  /// with the height that counts, and how
  /// far `ability` reaches.
  private func span(
    _ ability: Ability,
    from spot: Point,
    by mover: BattleUnit,
    to target: BattleUnit
  ) -> (apart: Int, limit: Int) {
    let rise = arena.rise(at: spot)
      - arena.rise(at: target.place)
    var limit = ability.reach.limit(
      from: mover.unit.size.radius,
      to: target.unit.size.radius
    )
    var height = abs(rise)
    if case .ranged = ability.reach {
      limit += max(rise, 0)
    } else {
      height = max(height - Self.stretch, 0)
    }
    let level = spot.squared(
      to: target.place
    )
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
    let measured = span(
      mover.unit.abilities[ability],
      from: spot,
      by: mover,
      to: units[target]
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

/// Circling round another unit, for
/// planning a move that hugs it.
public extension Battle {
  /// Everyone up the unit on turn would
  /// touch (within 2 cm) standing at
  /// `spot`; none if nobody is on turn.
  func touched(
    _ spot: Point
  ) -> [BattleUnit] {
    guard let mover = try? ready() else {
      return []
    }
    let radius = mover.unit.size.radius
    return units.filter {
      let apart = radius
        + $0.unit.size.radius + 2
      return $0.id != mover.id && $0.isUp
        && $0.place.squared(to: spot)
          <= apart * apart
    }
  }

  /// Whether a straight move from `spot`
  /// toward `next` heads into a unit
  /// `spot` touches (nearer its middle):
  /// a nudge that shouldn't go, as
  /// circling goes round it instead.
  func heads(
    from spot: Point,
    into next: Point
  ) -> Bool {
    touched(spot).contains {
      next.squared(to: $0.place)
        < spot.squared(to: $0.place)
    }
  }

  /// Where a nudge of `step` centimetres
  /// from `spot` toward `next` lands: as
  /// near `next` as the unit on turn can go
  /// (`reachable`), sliding along an edge,
  /// but never further than the step from
  /// `spot` (2 cm spare for rounding), so it
  /// can't jump (pulled back into range
  /// onto a unit, then pushed out of it far
  /// off). None if it would, or if it heads
  /// into a unit `spot` touches.
  func nudged(
    from spot: Point,
    to next: Point,
    by step: Int
  ) -> Point? {
    guard !heads(from: spot, into: next),
      let landing = reachable(toward: next)
    else { return nil }
    let most = step + 2
    return landing.squared(to: spot)
      <= most * most ? landing : nil
  }

  /// The first unit `touched(spot)` lists.
  func touching(
    _ spot: Point
  ) -> BattleUnit? {
    touched(spot).first
  }

  /// The spot `step` centimetres (or as
  /// near that as it can go) round a unit
  /// the planned `spot` touches, clockwise
  /// on screen or not, kept just clear of
  /// it. Where two units meet, it goes
  /// round whichever lets it go on, so a
  /// group is circled round its outside.
  /// None if it can't go: nothing touched,
  /// or every step would overlap someone,
  /// leave the arena or go out of range.
  func circle(
    from spot: Point,
    clockwise: Bool,
    by step: Int
  ) -> Point? {
    var length = step
    while length > 0 {
      if let next = around(
        spot,
        clockwise: clockwise,
        by: length
      ) {
        return next
      }
      length /= 2
    }
    return nil
  }
}

extension Battle {
  /// The first spot `step` centimetres
  /// round a unit `spot` touches that the
  /// unit on turn can reach and fits in.
  private func around(
    _ spot: Point,
    clockwise: Bool,
    by step: Int
  ) -> Point? {
    guard let mover = try? ready() else {
      return nil
    }
    let radius = mover.unit.size.radius
    return touched(spot).lazy
      .compactMap { other in
        let apart = radius
          + other.unit.size.radius
        let ahead = Self.ahead(
          of: spot,
          round: other.place,
          clockwise: clockwise,
          by: step
        )
        return ahead?.away(
          from: other.place, by: apart
        )
      }
      .first {
        fits(mover, at: $0)
          && cost(to: $0) <= moveLeft
      }
  }
}

extension Battle {
  /// `step` centimetres on from `spot`
  /// along the circle round `center`
  /// (clockwise on screen, or not), rounded
  /// outward so it always moves; none from
  /// `center` itself.
  static func ahead(
    of spot: Point,
    round center: Point,
    clockwise: Bool,
    by step: Int
  ) -> Point? {
    let across = spot.x - center.x
    let down = spot.y - center.y
    let length = Geometry.rootUp(
      center.squared(to: spot)
    )
    guard length > 0 else {
      return nil
    }
    let turn = clockwise
      ? (x: -down, y: across)
      : (x: down, y: -across)
    return Point(
      x: spot.x + Geometry.outward(
        turn.x * step, over: length
      ),
      y: spot.y + Geometry.outward(
        turn.y * step, over: length
      )
    )
  }
}
