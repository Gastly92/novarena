import CoreGraphics

/// How big the arena is drawn: one fixed
/// scale, so units are big enough to tap
/// and the camera pans rather than zooms.
/// Also compiled into the UI tests, which
/// turn arena spots into screen points.
enum ArenaScale {
  /// Points per centimetre: a small unit
  /// (50 cm across) is 30 points.
  static let points = 0.6

  /// Where spot `x`, `y` (centimetres) is
  /// drawn in an arena view `size` points
  /// big whose middle shows `centre`, from
  /// the view's top left corner.
  static func location(
    x: Int,
    y: Int,
    centre: (x: Int, y: Int),
    size: CGSize
  ) -> CGPoint {
    CGPoint(
      x: size.width / 2
        + Double(x - centre.x) * points,
      y: size.height / 2
        + Double(y - centre.y) * points
    )
  }

  /// What the arena tells UI tests of its
  /// camera: the spot at its middle, "x y".
  static func says(
    centre: (x: Int, y: Int)
  ) -> String {
    "\(centre.x) \(centre.y)"
  }

  /// The spot `says` gave; none for
  /// anything else.
  static func centre(
    from said: String
  ) -> (x: Int, y: Int)? {
    let parts = said.split(separator: " ")
      .compactMap { Int($0) }
    guard parts.count == 2 else {
      return nil
    }
    return (parts[0], parts[1])
  }
}
