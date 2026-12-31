/// Walks round what's in the way: walls,
/// and everyone else up.
public extension Battle {
  /// The legs of the unit on turn's walk
  /// to `spot`, each ending at a turn and
  /// the last at `spot`: straight there if
  /// nothing is in the way, else round it
  /// (`path(for:to:)`). None if nobody is
  /// on turn or there's no way.
  func path(to spot: Point) -> [Point]? {
    next.flatMap {
      path(for: units[$0], to: spot)
    }
  }
}

public extension Battle {
  /// The spots the unit on turn could walk
  /// to and stop at with what's left of
  /// its movement, a spot every
  /// `Battle.areaCell` cm: where it fits,
  /// the walk there straight if clear
  /// (exact), else along the hidden grid
  /// (a little long, so the area errs
  /// small), rough ground costing more.
  /// None once it's over.
  var moveArea: [Point] {
    guard let mover = try? ready() else {
      return []
    }
    let budget = moveLeft
    let way = Obstacles(in: self, for: mover)
    let start = mover.place
    // Room for the grid's longer walks to
    // spots straight in reach.
    let wider = budget * 11 / 10
      + Grid.cell
    return Grid.field(
      width: arena.width,
      height: arena.height,
      from: start,
      budget: wider,
      pace: way.pace
    )
    .filter { spot, walk in
      let straight = way.isClear(
        from: start, to: spot
      ) ? arena.walk(from: start, to: spot)
        : walk
      return way.fits(spot)
        && min(straight, walk) <= budget
    }
    .map(\.0)
  }

  /// How far apart the spots of
  /// `moveArea` are, in centimetres.
  static let areaCell = Grid.cell
}

extension Battle {
  /// The legs of `mover`'s walk to `spot`:
  /// the shortest (`way`), or, if that
  /// comes onto burning ground on the way
  /// (not where it ends), the shortest
  /// round it, if there is one it has the
  /// movement for (walking up to a unit,
  /// `through` it, any). None if there's
  /// no way.
  func path(
    for mover: BattleUnit,
    to spot: Point,
    through target: Int? = nil,
    round: Bool = false
  ) -> [Point]? {
    guard let short = way(
      for: mover,
      to: spot,
      through: target,
      round: round
    ) else { return nil }
    guard isHot(short, by: mover),
      let cool = way(
        for: mover,
        to: spot,
        through: target,
        round: round,
        dodging: arena.grounds.filter {
          $0.power > 0 && !$0.contains(spot)
            && !$0.contains(mover.place)
        }
      ),
      !isHot(cool, by: mover)
    else { return short }
    let affords = length(
      of: cool, for: mover
    ) <= moveLeft
    return target != nil || affords
      ? cool : short
  }

  /// Whether `mover` walking `legs` comes
  /// onto burning ground, but for where
  /// they end.
  func isHot(
    _ legs: [Point],
    by mover: BattleUnit
  ) -> Bool {
    arena.fires(
      from: mover.place, along: legs
    )
    .map(\.ground)
    .contains { fire in
      !legs.suffix(1).contains(
        where: fire.contains
      )
    }
  }

  /// The legs of `mover`'s shortest walk
  /// to `spot`, round `fires`:
  /// straight if clear (`isClear`) and
  /// not across rough ground, else along
  /// the hidden grid (`Grid`), then
  /// straightened: from each corner, on to
  /// the furthest spot after it in clear
  /// view that costs no more to walk
  /// straight; straight after all if
  /// that's clear and costs no more. Unit
  /// `through` (a target walked up to)
  /// doesn't count as in the way; allies
  /// do only if `round`. None if there's
  /// no way.
  private func way(
    for mover: BattleUnit,
    to spot: Point,
    through target: Int?,
    round: Bool,
    dodging fires: [Ground] = []
  ) -> [Point]? {
    let start = mover.place
    let way = Obstacles(
      in: self,
      for: mover,
      besides: target,
      round: round,
      dodging: fires
    )
    let clear = way.isClear(
      from: start, to: spot
    )
    let straight = arena.walk(
      from: start, to: spot
    )
    let distance = Geometry.rootUp(
      start.squared(to: spot)
    )
    if clear, straight == distance {
      return [spot]
    }
    guard let route = Grid.route(
      width: arena.width,
      height: arena.height,
      from: start,
      to: spot,
      pace: way.pace
    ) else { return clear ? [spot] : nil }
    let legs = straightened(
      [start] + route.dropLast() + [spot],
      by: way
    )
    let walked = cost(of: legs, from: start)
    return clear && straight <= walked
      ? [spot] : legs
  }

  /// `corners` (the first where the walk
  /// starts) cut short: from each, on to
  /// the furthest after it in clear view
  /// that costs no more to walk straight.
  private func straightened(
    _ corners: [Point],
    by way: Obstacles
  ) -> [Point] {
    var legs: [Point] = []
    var here = 0
    while here < corners.count - 1 {
      var next = here + 1
      var around = arena.walk(
        from: corners[here],
        to: corners[next]
      )
      while next + 1 < corners.count {
        let first = corners[here]
        let last = corners[next + 1]
        around += arena.walk(
          from: corners[next], to: last
        )
        let direct = arena.walk(
          from: first, to: last
        )
        guard direct <= around,
          way.isClear(from: first, to: last)
        else { break }
        around = direct
        next += 1
      }
      legs.append(corners[next])
      here = next
    }
    return legs
  }

  /// What walking `legs` from `start`
  /// costs (`Arena.walk`).
  private func cost(
    of legs: [Point],
    from start: Point
  ) -> Int {
    var from = start
    var total = 0
    for end in legs {
      total += arena.walk(
        from: from, to: end
      )
      from = end
    }
    return total
  }

  /// What `mover` spends walking `legs`:
  /// their length, and more across rough
  /// ground.
  func length(
    of legs: [Point],
    for mover: BattleUnit
  ) -> Int {
    cost(of: legs, from: mover.place)
  }

  /// The furthest spot along `legs` from
  /// where `mover` stands that `distance`
  /// of its movement walks it to (their
  /// end, if they cost less).
  func along(
    _ legs: [Point],
    for mover: BattleUnit,
    by distance: Int
  ) -> Point {
    var from = mover.place
    var left = distance
    for end in legs {
      let leg = arena.walk(
        from: from, to: end
      )
      guard left > leg else {
        return partway(
          from: from, to: end, costing: left
        )
      }
      left -= leg
      from = end
    }
    return from
  }

  /// The furthest spot on the straight
  /// line from `start` toward `end` that
  /// walking there costs at most `budget`:
  /// `budget` along it on plain ground,
  /// else found by halves.
  private func partway(
    from start: Point,
    to end: Point,
    costing budget: Int
  ) -> Point {
    let spot = start.toward(end, by: budget)
    guard arena.walk(from: start, to: spot)
      > budget
    else { return spot }
    // The most of `budget` that walks no
    // further than `budget` costs.
    var low = 0
    var high = budget
    while high - low > 1 {
      let middle = (low + high) / 2
      let there = start.toward(
        end, by: middle
      )
      if arena.walk(from: start, to: there)
        <= budget {
        low = middle
      } else {
        high = middle
      }
    }
    return start.toward(end, by: low)
  }

  /// As far as `distance` toward `spot`
  /// along `mover`'s walk there, or
  /// straight toward it if there's no way.
  func toward(
    _ spot: Point,
    for mover: BattleUnit,
    by distance: Int
  ) -> Point {
    along(
      path(for: mover, to: spot) ?? [spot],
      for: mover,
      by: distance
    )
  }

  /// Whether `mover` could walk straight
  /// from `start` to `end`
  /// (`Obstacles.isClear`).
  func isClear(
    from start: Point,
    to end: Point,
    for mover: BattleUnit
  ) -> Bool {
    Obstacles(in: self, for: mover)
      .isClear(from: start, to: end)
  }
}
