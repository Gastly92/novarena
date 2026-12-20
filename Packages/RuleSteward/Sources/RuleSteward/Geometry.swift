/// A spot in the arena, in whole
/// centimetres from its top left corner,
/// and its height above the ground.
public struct Point: Sendable, Equatable {
  /// Across, left to right.
  public var x: Int
  /// Down, top to bottom.
  public var y: Int
  /// Up from the ground.
  public var z: Int

  /// A spot; on the ground unless `z`
  /// says.
  public init(x: Int, y: Int, z: Int = 0) {
    self.x = x
    self.y = y
    self.z = z
  }

  /// The distance to `other`, in three
  /// dimensions, squared, so it stays a
  /// whole number.
  public func squared(
    to other: Self
  ) -> Int {
    let across = other.x - x
    let down = other.y - y
    let rise = other.z - z
    return across * across + down * down
      + rise * rise
  }

  /// `steps` centimetres of the way to
  /// `goal` (or all of it, if that's
  /// nearer), rounded so it never goes
  /// further than `steps`.
  public func toward(
    _ goal: Self,
    by steps: Int
  ) -> Self {
    let length = Geometry.rootUp(
      squared(to: goal)
    )
    guard steps < length else {
      return goal
    }
    return Self(
      x: x + (goal.x - x) * steps / length,
      y: y + (goal.y - y) * steps / length,
      z: z + (goal.z - z) * steps / length
    )
  }
}

extension Point {
  /// The spot `distance` centimetres from
  /// `center` in this one's direction,
  /// rounded outward so it's never nearer;
  /// none if it is `center`.
  func away(
    from center: Self,
    by distance: Int
  ) -> Self? {
    let length = Geometry.rootUp(
      center.squared(to: self)
    )
    guard length > 0 else {
      return nil
    }
    let out = { (part: Int) in
      Geometry.outward(
        part * distance, over: length
      )
    }
    return Self(
      x: center.x + out(x - center.x),
      y: center.y + out(y - center.y),
      z: center.z + out(z - center.z)
    )
  }
}

extension Point: CustomStringConvertible {
  /// "(x, y)", or "(x, y, z)" off the
  /// ground, for the log.
  public var description: String {
    z == 0 ? "(\(x), \(y))"
      : "(\(x), \(y), \(z))"
  }
}

/// How big a unit is. Every unit is a
/// circle, and circles can't overlap.
public enum Size: Sendable {
  /// A mouse knight.
  case small
  /// A wizard.
  case medium
  /// A mech.
  case large
  /// A dragon.
  case huge

  /// The circle's radius, in centimetres.
  public var radius: Int {
    switch self {
    case .small:
      25
    case .medium:
      40
    case .large:
      70
    case .huge:
      120
    }
  }
}

/// Where a battle is fought: the shape of
/// a running track, walled all round. Its
/// long sides are straight and its short
/// ends half circles, so every spot inside
/// is within half the short side of the
/// straight line down its middle (the
/// spine). Walls may stand in it.
public struct Arena: Sendable {
  /// Left to right, in centimetres.
  public let width: Int
  /// Top to bottom, in centimetres.
  public let height: Int
  /// Its walls, standing or broken, in a
  /// fixed order.
  public internal(set) var walls: [Wall]
  /// Its patches of ground.
  public internal(set) var grounds: [Ground]

  /// Solid tower faces for each size.
  private let ledges: [Wall]
  private let bases: [Wall]

  /// An arena.
  public init(
    width: Int,
    height: Int,
    walls: [Wall] = [],
    grounds: [Ground] = []
  ) {
    self.width = width
    self.height = height
    self.walls = walls
    self.grounds = grounds
    ledges = grounds.flatMap {
      $0.barriers(climbs: true)
    }
    bases = grounds.flatMap {
      $0.barriers(climbs: false)
    }
  }

  /// 15 by 8 metres: a 7 m straight
  /// between ends 4 m round, with nothing
  /// in it.
  public static let open = Self(
    width: 1500, height: 800
  )

  /// The open arena with four stone
  /// pillars a metre square (4500 points
  /// each), mirrored both ways, between
  /// where the sides deploy.
  public static let pillars = Self(
    width: 1500,
    height: 800,
    walls: [550, 850].flatMap { x in
      [150, 550].map {
        Wall(
          x: x,
          y: $0,
          width: 100,
          height: 100,
          name: "Pillar"
        )
      }
    }
  )

  /// How far from the spine the walls
  /// are: half the short side.
  var bend: Int {
    min(width, height) / 2
  }

  /// The spot on the spine nearest
  /// `point`, at its height.
  private func spine(
    near point: Point
  ) -> Point {
    Point(
      x: min(
        max(point.x, bend), width - bend
      ),
      y: min(
        max(point.y, bend), height - bend
      ),
      z: point.z
    )
  }

  /// Whether a unit of this size fits at
  /// the point, clear of all solid faces.
  func holds(
    _ point: Point,
    size: Size
  ) -> Bool {
    encloses(point, radius: size.radius)
      && wall(at: point, size: size) == nil
  }

  /// The walls still standing.
  public var standing: [Wall] {
    walls.filter(\.isStanding)
  }

  /// Everything solid to a walking unit.
  /// Tower faces never block sight.
  func barriers(for size: Size) -> [Wall] {
    standing + (size.climbs ? ledges : bases)
  }

  /// The first solid face a unit of this
  /// size overlaps at the point.
  func wall(
    at point: Point,
    size: Size
  ) -> Wall? {
    barriers(for: size).first {
      $0.overlaps(point, radius: size.radius)
    }
  }

  /// Whether a circle of `radius` at
  /// `point` is wholly inside the outer
  /// walls.
  func encloses(
    _ point: Point,
    radius: Int
  ) -> Bool {
    let room = bend - radius
    return room >= 0
      && spine(near: point)
        .squared(to: point) <= room * room
  }

  /// The nearest spot to `point` where a
  /// circle of `radius` is wholly inside
  /// the outer walls (to the centimetre,
  /// rounded inward).
  func clamp(
    _ point: Point,
    radius: Int
  ) -> Point {
    guard !encloses(point, radius: radius)
    else {
      return point
    }
    return spine(near: point).toward(
      point, by: max(bend - radius, 0)
    )
  }

  /// Where the sides start: the party in a
  /// column where the left end's curve
  /// meets the straight, the foes where
  /// the right one's does, each spread
  /// evenly from top to bottom.
  func deploy(
    party: Int,
    foes: Int
  ) -> [Point] {
    column(party, at: bend)
      + column(foes, at: width - bend)
  }

  /// `count` spots spread down a column.
  private func column(
    _ count: Int,
    at x: Int
  ) -> [Point] {
    (0..<count).map {
      Point(
        x: x,
        y: height * (2 * $0 + 1)
          / (2 * count)
      )
    }
  }
}

/// Distances in whole numbers: no square
/// roots of non-squares, no floating point.
enum Geometry {
  /// The square root of `value`, rounded
  /// down. The search starts below the
  /// root of the largest Int, so no square
  /// it tries overflows.
  static func root(_ value: Int) -> Int {
    let most = 3_037_000_500
    var low = 0
    var high = value < most
      ? value + 1 : most
    // The largest whole number whose
    // square is at most `value`.
    while high - low > 1 {
      let middle = (low + high) / 2
      if middle * middle <= value {
        low = middle
      } else {
        high = middle
      }
    }
    return low
  }

  /// `value` ÷ `divisor` (positive),
  /// rounded away from zero.
  static func outward(
    _ value: Int,
    over divisor: Int
  ) -> Int {
    value < 0
      ? -((-value + divisor - 1) / divisor)
      : (value + divisor - 1) / divisor
  }

  /// Which side of the line from `start`
  /// to `end` `point` is on: positive one
  /// way, negative the other, 0 on it.
  static func side(
    of point: Point,
    from start: Point,
    to end: Point
  ) -> Int {
    let across = end.x - start.x
    let down = end.y - start.y
    return across * (point.y - start.y)
      - down * (point.x - start.x)
  }

  /// Whether `point` is less than `within`
  /// centimetres from the straight line
  /// from `start` to `end` (on the ground),
  /// in whole numbers: no square roots.
  static func isNear(
    _ point: Point,
    from start: Point,
    to end: Point,
    within: Int
  ) -> Bool {
    let across = end.x - start.x
    let down = end.y - start.y
    let along = (point.x - start.x) * across
      + (point.y - start.y) * down
    let length = across * across
      + down * down
    let limit = within * within
    if along <= 0 {
      return flat(point, start) < limit
    }
    if along >= length {
      return flat(point, end) < limit
    }
    let off = side(
      of: point, from: start, to: end
    )
    return off * off < limit * length
  }

  /// The distance from `one` to `other` on
  /// the ground, squared.
  static func flat(
    _ one: Point,
    _ other: Point
  ) -> Int {
    let across = other.x - one.x
    let down = other.y - one.y
    return across * across + down * down
  }

  /// The square root of `value`, rounded
  /// up.
  static func rootUp(_ value: Int) -> Int {
    let low = root(value)
    return low * low < value ? low + 1 : low
  }
}
