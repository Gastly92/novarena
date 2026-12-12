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
  func path(
    for mover: BattleUnit,
    to spot: Point,
    through target: Int? = nil,
    round: Bool = false
  ) -> [Point]? {
    let start = mover.place
    let way = Obstacles(
      in: self,
      for: mover,
      besides: target,
      round: round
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

/// What stands in a unit's way: the
/// arena, its walls, and everyone else up,
/// each as its middle and how far apart
/// the two middles must stay. Foes block
/// the way; allies only where it stops,
/// as it walks through them (from 0.0.46,
/// owner's call: allies blocked each
/// other's walks).
struct Obstacles {
  private let arena: Arena
  private let radius: Int
  /// Whether the unit can climb onto
  /// raised ground.
  private let climbs: Bool
  private let barriers: [Wall]
  /// Foes up, which block the way (and
  /// allies, walking round them).
  private let blocking: [(Point, Int)]
  /// Allies up, walked through but not
  /// stopped on.
  private let allies: [(Point, Int)]

  /// What's in `mover`'s way in `battle`,
  /// but for unit `target`: allies too,
  /// if it walks `round` them.
  init(
    in battle: Battle,
    for mover: BattleUnit,
    besides target: Int? = nil,
    round: Bool = false
  ) {
    arena = battle.arena
    let size = mover.unit.size
    radius = size.radius
    climbs = size.climbs
    barriers = arena.barriers(for: size)
    let others = battle.units.filter {
      $0.id != mover.id && $0.isUp
        && $0.id != target
    }
    let circle = { (other: BattleUnit) in
      (
        other.place,
        size.radius + other.unit.size.radius
      )
    }
    let blocks = { (other: BattleUnit) in
      round || other.side != mover.side
    }
    blocking = others.filter(blocks)
      .map(circle)
    allies = others.filter { !blocks($0) }
      .map(circle)
  }

  /// Whether the unit can stop at `spot`:
  /// it passes there, clear of allies too.
  func fits(_ spot: Point) -> Bool {
    passes(spot) && !Self.near(spot, allies)
  }

  /// Whether the unit can walk over
  /// `spot`: inside the arena, clear of
  /// its walls and foes, and off raised
  /// ground if it can't climb.
  private func passes(
    _ spot: Point
  ) -> Bool {
    arena.encloses(spot, radius: radius)
      && !barriers.contains {
        $0.overlaps(spot, radius: radius)
      }
      && (climbs
        || arena.rise(at: spot) == 0)
      && !Self.near(spot, blocking)
  }

  /// Whether `spot` is too near any of
  /// `circles`.
  private static func near(
    _ spot: Point,
    _ circles: [(Point, Int)]
  ) -> Bool {
    circles.contains {
      $0.0.squared(to: spot) < $0.1 * $0.1
    }
  }

  /// What walking over `spot` costs the
  /// unit (`Arena.pace`, and its height to
  /// climb); none where it can't pass.
  func pace(_ spot: Point) -> Footstep? {
    guard passes(spot) else {
      return nil
    }
    return Footstep(
      pace: arena.pace(at: spot),
      rise: arena.rise(at: spot)
    )
  }

  /// Whether the unit could walk straight
  /// from `start` to `end`: clear of the
  /// walls, and of foes up but by 2 cm, so
  /// a walk hugging a unit goes straight.
  /// The arena's outer walls need no
  /// check: a straight walk between two
  /// spots inside stays inside.
  func isClear(
    from start: Point,
    to end: Point
  ) -> Bool {
    let walled = barriers.contains {
      $0.blocks(
        from: start, to: end, radius: radius
      )
    }
    return !walled && !blocking.contains {
      Geometry.isNear(
        $0.0,
        from: start,
        to: end,
        within: $0.1 - 2
      )
    }
  }
}
