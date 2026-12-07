import CoreGraphics

/// How big the arena is drawn: one fixed
/// scale, so units are big enough to tap
/// and the camera pans rather than zooms.
/// Also compiled into the UI tests, which
/// turn arena spots into screen points.
enum ArenaScale {
  /// What the arena tells UI tests: the
  /// spot in its clear area's middle, and
  /// that area (`says`).
  typealias Probe = (
    centre: (x: Int, y: Int),
    area: CGRect
  )

  /// Points per centimetre: a small unit
  /// (50 cm across) is 30 points.
  static let points = 0.6

  /// Where spot `x`, `y` (centimetres) is
  /// drawn in an area `size` points big
  /// whose middle shows `centre`, from the
  /// area's top left corner. The arena is
  /// turned a quarter turn
  /// counter-clockwise: its x runs up the
  /// screen, its y to the right.
  static func location(
    x: Int,
    y: Int,
    centre: (x: Int, y: Int),
    size: CGSize
  ) -> CGPoint {
    CGPoint(
      x: size.width / 2
        + Double(y - centre.y) * points,
      y: size.height / 2
        - Double(x - centre.x) * points
    )
  }

  /// What the arena tells UI tests: the
  /// spot in the middle of its clear area
  /// (what the turn order and turn card
  /// leave uncovered), and that area in
  /// points from the arena's top left
  /// corner: "x y left top width height".
  static func says(
    centre: (x: Int, y: Int),
    area: CGRect
  ) -> String {
    let box = [
      area.minX, area.minY,
      area.width, area.height,
    ]
    .map { Int($0.rounded()) }
    return ([centre.x, centre.y] + box)
      .map(String.init)
      .joined(separator: " ")
  }

  /// The centre and clear area `says`
  /// gave; none for anything else.
  static func probe(
    from said: String
  ) -> Probe? {
    let parts = said.split(separator: " ")
      .compactMap { Int($0) }
    guard parts.count == 6 else {
      return nil
    }
    let area = CGRect(
      x: parts[2],
      y: parts[3],
      width: parts[4],
      height: parts[5]
    )
    return ((parts[0], parts[1]), area)
  }
}
