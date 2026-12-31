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
  /// Burning patches it keeps off.
  private let fires: [Ground]

  /// What's in `mover`'s way in `battle`,
  /// but for unit `target`: allies too,
  /// if it walks `round` them, and
  /// `fires`, to keep off.
  init(
    in battle: Battle,
    for mover: BattleUnit,
    besides target: Int? = nil,
    round: Bool = false,
    dodging fires: [Ground] = []
  ) {
    self.fires = fires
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
      && !fires.contains {
        $0.contains(spot)
      }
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
    let burns = fires.contains {
      $0.entry(from: start, to: end) != nil
    }
    if walled || burns {
      return false
    }
    return !blocking.contains {
      Geometry.isNear(
        $0.0,
        from: start,
        to: end,
        within: $0.1 - 2
      )
    }
  }
}
