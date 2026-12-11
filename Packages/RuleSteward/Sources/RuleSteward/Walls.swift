/// A wall: a rectangle no unit can stand
/// in, walk through or see past, in whole
/// centimetres from its top left corner,
/// until it's broken. Like a layer, it has
/// a material and points, so the matchup
/// table says what wears it down (crush
/// breaks stone; slash barely marks it).
public struct Wall: Sendable, Equatable {
  /// Its left side.
  public let x: Int
  /// Its top side.
  public let y: Int
  /// Left to right.
  public let width: Int
  /// Top to bottom.
  public let height: Int
  /// What the log calls it.
  public let name: String
  /// What it's made of.
  public let material: Material
  /// Its points when whole.
  public let points: Int
  /// Its points left; broken at 0.
  public internal(set) var left: Int

  /// A wall, whole: by default a stone
  /// one of 3000 points.
  public init(
    x: Int,
    y: Int,
    width: Int,
    height: Int,
    name: String = "Wall",
    material: Material = .stone,
    points: Int = 3000
  ) {
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.name = name
    self.material = material
    self.points = points
    left = points
  }

  /// Whether it still stands.
  public var isStanding: Bool {
    left > 0
  }

  /// Its four corners.
  var corners: [Point] {
    [
      Point(x: x, y: y),
      Point(x: x + width, y: y),
      Point(x: x, y: y + height),
      Point(x: x + width, y: y + height),
    ]
  }

  /// Whether `point` is on or in it.
  public func contains(
    _ point: Point
  ) -> Bool {
    nearest(to: point) == point
  }

  /// The spot on or in it nearest `point`,
  /// at its height.
  func nearest(to point: Point) -> Point {
    Point(
      x: min(max(point.x, x), x + width),
      y: min(max(point.y, y), y + height),
      z: point.z
    )
  }

  /// Whether a circle of `radius` at
  /// `point` overlaps it.
  func overlaps(
    _ point: Point,
    radius: Int
  ) -> Bool {
    nearest(to: point).squared(to: point)
      < radius * radius
  }

  /// Whether a circle of `radius` walking
  /// straight from `start` to `end` would
  /// touch it on the way.
  func blocks(
    from start: Point,
    to end: Point,
    radius: Int
  ) -> Bool {
    overlaps(start, radius: radius)
      || overlaps(end, radius: radius)
      || crosses(from: start, to: end)
      || corners.contains {
        Geometry.isNear(
          $0,
          from: start,
          to: end,
          within: radius
        )
      }
  }

  /// Whether the straight line from
  /// `start` to `end` passes through it:
  /// their boxes overlap, and its corners
  /// aren't all on one side of the line.
  private func crosses(
    from start: Point,
    to end: Point
  ) -> Bool {
    guard max(start.x, end.x) >= x,
      min(start.x, end.x) <= x + width,
      max(start.y, end.y) >= y,
      min(start.y, end.y) <= y + height
    else { return false }
    let sides = corners.map {
      Geometry.side(
        of: $0, from: start, to: end
      )
    }
    return sides.contains { $0 <= 0 }
      && sides.contains { $0 >= 0 }
  }

  /// `point` pushed just clear of it for a
  /// circle of `radius`: straight away
  /// from its nearest spot, or, with its
  /// middle inside, out the nearest side.
  func pushed(
    _ point: Point,
    radius: Int
  ) -> Point {
    let near = nearest(to: point)
    if let out = point.away(
      from: near, by: radius
    ) {
      return out
    }
    let west = point.x - x
    let east = x + width - point.x
    let north = point.y - y
    let south = y + height - point.y
    var out = point
    if min(west, east) <= min(north, south) {
      out.x = west <= east
        ? x - radius : x + width + radius
    } else {
      out.y = north <= south
        ? y - radius : y + height + radius
    }
    return out
  }
}
