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
  /// small). None once it's over.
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
      fits: way.fits
    )
    .filter { spot, walk in
      let straight = way.isClear(
        from: start, to: spot
      ) ? Geometry.rootUp(
        start.squared(to: spot)
      ) : walk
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
  /// straight if clear (`isClear`), else
  /// along the hidden grid (`Grid`), then
  /// straightened: from each corner, on to
  /// the furthest spot after it in clear
  /// view. Unit `through` (a target walked
  /// up to) doesn't count as in the way.
  /// None if there's no way.
  func path(
    for mover: BattleUnit,
    to spot: Point,
    through target: Int? = nil
  ) -> [Point]? {
    let start = mover.place
    let way = Obstacles(
      in: self, for: mover, besides: target
    )
    if way.isClear(from: start, to: spot) {
      return [spot]
    }
    guard let route = Grid.route(
      width: arena.width,
      height: arena.height,
      from: start,
      to: spot,
      fits: way.fits
    ) else { return nil }
    let corners = [start] + route.dropLast()
      + [spot]
    var legs: [Point] = []
    var here = 0
    while here < corners.count - 1 {
      var next = here + 1
      while next + 1 < corners.count,
        way.isClear(
          from: corners[here],
          to: corners[next + 1]
        ) {
        next += 1
      }
      legs.append(corners[next])
      here = next
    }
    return legs
  }

  /// How far `mover` walks along `legs`.
  func length(
    of legs: [Point],
    for mover: BattleUnit
  ) -> Int {
    var from = mover.place
    var total = 0
    for end in legs {
      total += Geometry.rootUp(
        from.squared(to: end)
      )
      from = end
    }
    return total
  }

  /// The spot `distance` along `legs` from
  /// where `mover` stands (their end, if
  /// they're shorter).
  func along(
    _ legs: [Point],
    for mover: BattleUnit,
    by distance: Int
  ) -> Point {
    var from = mover.place
    var left = distance
    for end in legs {
      let leg = Geometry.rootUp(
        from.squared(to: end)
      )
      guard left > leg else {
        return from.toward(end, by: left)
      }
      left -= leg
      from = end
    }
    return from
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
/// the two middles must stay.
struct Obstacles {
  private let arena: Arena
  private let radius: Int
  private let circles: [(Point, Int)]

  /// What's in `mover`'s way in `battle`,
  /// but for unit `target`.
  init(
    in battle: Battle,
    for mover: BattleUnit,
    besides target: Int? = nil
  ) {
    arena = battle.arena
    radius = mover.unit.size.radius
    let size = radius
    circles = battle.units.filter {
      $0.id != mover.id && $0.isUp
        && $0.id != target
    }
    .map {
      ($0.place, size + $0.unit.size.radius)
    }
  }

  /// Whether the unit fits at `spot`:
  /// inside the arena, clear of its walls
  /// and everyone.
  func fits(_ spot: Point) -> Bool {
    arena.holds(spot, radius: radius)
      && !circles.contains {
        $0.0.squared(to: spot) < $0.1 * $0.1
      }
  }

  /// Whether the unit could walk straight
  /// from `start` to `end`: clear of the
  /// walls, and of everyone else up but by
  /// 2 cm, so a walk hugging a unit goes
  /// straight. The arena's outer walls
  /// need no check: a straight walk
  /// between two spots inside stays
  /// inside.
  func isClear(
    from start: Point,
    to end: Point
  ) -> Bool {
    let walled = arena.standing.contains {
      $0.blocks(
        from: start, to: end, radius: radius
      )
    }
    return !walled && !circles.contains {
      Geometry.isNear(
        $0.0,
        from: start,
        to: end,
        within: $0.1 - 2
      )
    }
  }
}

/// The ways one unit has found to walk up
/// to targets, so a choice weighing many
/// abilities looks for each way once.
final class Ways {
  /// Each target's way, or none if there
  /// is no way.
  private var found: [Int: [Point]?] = [:]

  /// `mover`'s way in `battle` up to unit
  /// `target`, through it
  /// (`Battle.path(for:to:through:)`).
  func path(
    to target: Int,
    by mover: BattleUnit,
    in battle: Battle
  ) -> [Point]? {
    if let known = found[target] {
      return known
    }
    let way = battle.path(
      for: mover,
      to: battle.units[target].place,
      through: target
    )
    found.updateValue(way, forKey: target)
    return way
  }
}
