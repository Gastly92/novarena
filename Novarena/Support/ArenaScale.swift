import CoreGraphics

/// How the arena is drawn: seen from
/// above at a slant (isometric), its
/// floor turned an eighth of a turn
/// counter-clockwise and squashed to half
/// its height, so its length runs up and
/// to the right (the party's end at the
/// bottom left) and units stand upright
/// on it. Also compiled into the UI
/// tests, which turn arena spots into
/// screen points.
enum ArenaScale {
  /// What the arena tells UI tests
  /// (`says`).
  struct Probe {
    /// The spot in its clear area's
    /// middle.
    let centre: (x: Int, y: Int)
    /// That area, in points from the
    /// arena's top left corner.
    let area: CGRect
    /// How close it's seen.
    let zoom: Double
  }

  /// Points per centimetre at zoom 1: a
  /// small unit (50 cm across) is 50
  /// points.
  static let points = 1.0

  /// How much the floor is squashed: half
  /// as tall as wide, the usual isometric
  /// slant.
  static let tilt = 0.5

  /// Half the square root of two: how far
  /// a centimetre goes each way, turned an
  /// eighth of a turn.
  private static let slant = 0.5.squareRoot()

  /// How far across and down the screen
  /// (points) a step `x`, `y` across the
  /// floor (centimetres) goes at `zoom`.
  static func offset(
    x: Double,
    y: Double,
    zoom: Double
  ) -> CGVector {
    let step = points * zoom * slant
    return CGVector(
      dx: (x + y) * step,
      dy: (y - x) * step * tilt
    )
  }

  /// The step across the floor
  /// (centimetres) that goes `vector`
  /// points across and down the screen at
  /// `zoom`: `offset` undone.
  static func step(
    _ vector: CGVector,
    zoom: Double
  ) -> (x: Double, y: Double) {
    let step = points * zoom * slant
    let sum = vector.dx / step
    let difference = vector.dy / step / tilt
    return (
      (sum - difference) / 2,
      (sum + difference) / 2
    )
  }

  /// Where spot `x`, `y` (centimetres) is
  /// drawn in an area `size` points big
  /// whose middle shows `centre`, at
  /// `zoom`, from the area's top left
  /// corner.
  static func location(
    x: Int,
    y: Int,
    centre: (x: Int, y: Int),
    size: CGSize,
    zoom: Double
  ) -> CGPoint {
    let away = offset(
      x: Double(x - centre.x),
      y: Double(y - centre.y),
      zoom: zoom
    )
    return CGPoint(
      x: size.width / 2 + away.dx,
      y: size.height / 2 + away.dy
    )
  }

  /// What the arena tells UI tests: the
  /// spot in the middle of its clear area
  /// (what the panels leave uncovered),
  /// that area in points from the arena's
  /// top left corner, and the zoom in
  /// hundredths: "x y left top width
  /// height zoom".
  static func says(
    centre: (x: Int, y: Int),
    area: CGRect,
    zoom: Double
  ) -> String {
    let box = [
      area.minX, area.minY,
      area.width, area.height,
      zoom * 100,
    ]
    .map { Int($0.rounded()) }
    return ([centre.x, centre.y] + box)
      .map(String.init)
      .joined(separator: " ")
  }

  /// What `says` gave; none for anything
  /// else.
  static func probe(
    from said: String
  ) -> Probe? {
    let parts = said.split(separator: " ")
      .compactMap { Int($0) }
    guard parts.count == 7 else {
      return nil
    }
    let area = CGRect(
      x: parts[2],
      y: parts[3],
      width: parts[4],
      height: parts[5]
    )
    return Probe(
      centre: (parts[0], parts[1]),
      area: area,
      zoom: Double(parts[6]) / 100
    )
  }
}
