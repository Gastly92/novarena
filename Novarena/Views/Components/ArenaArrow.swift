import CoreGraphics
import RuleSteward

/// The arrow on the floor by each unit up,
/// the way it faces (D4), and by a
/// planned move's circle, the way it
/// would end facing.
extension ArenaPaint {
  /// A small arrow just outside `token`'s
  /// circle, the way it faces.
  static func arrow(
    _ token: ArenaDrawing.Token
  ) -> CGPath {
    arrow(
      at: token.place,
      radius: token.radius,
      facing: token.facing
    )
  }

  /// A small arrow just outside a circle
  /// of `radius` at `place`, the way
  /// `facing` points.
  static func arrow(
    at place: Point,
    radius: Int,
    facing: Point
  ) -> CGPath {
    let across = Double(facing.x)
    let down = Double(facing.y)
    let size = max(
      (across * across + down * down)
        .squareRoot(),
      1
    )
    // Floor points: x right, y up.
    let way = CGPoint(
      x: across / size, y: -down / size
    )
    let middle = point(place)
    // `out` cm past the circle, `side`
    // cm to the left of the way.
    func at(
      _ out: Int,
      _ side: Int
    ) -> CGPoint {
      let ahead = length(radius + out)
      let left = length(side)
      return CGPoint(
        x: middle.x + way.x * ahead
          - way.y * left,
        y: middle.y + way.y * ahead
          + way.x * left
      )
    }
    let path = CGMutablePath()
    path.move(to: at(30, 0))
    path.addLine(to: at(6, 14))
    path.addLine(to: at(6, -14))
    path.closeSubpath()
    return path
  }
}
