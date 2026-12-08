import CoreGraphics
import RuleSteward

/// What an arena view shows: the arena at
/// one scale (`ArenaScale`), a window
/// `size` points big onto it, kept over
/// the arena as it pans. The arena is
/// drawn turned a quarter turn
/// counter-clockwise, so its length runs
/// up the portrait screen: its right end
/// at the top, its left end (where the
/// party starts) at the bottom, its top
/// edge on the left (`ArenaScale`). Only
/// drawing uses fractions; the rules
/// never see them.
struct ArenaCamera {
  /// How far past its edge the arena may
  /// pan, in centimetres.
  static let margin = 50

  /// The arena shown.
  let arena: Arena
  /// The view's size, in points.
  let size: CGSize

  init(_ arena: Arena, size: CGSize) {
    self.arena = arena
    self.size = size
  }

  /// The part of a view `size` points big
  /// the panels over it leave clear: all
  /// but `top` points at the top and
  /// `bottom` at the bottom (none where
  /// they're less than none); a point
  /// tall at least.
  static func area(
    of size: CGSize,
    top: Double,
    bottom: Double
  ) -> CGRect {
    let above = max(top, 0)
    let below = max(bottom, 0)
    return CGRect(
      x: 0,
      y: above,
      width: size.width,
      height: max(
        size.height - above - below, 1
      )
    )
  }

  /// `point` (in the view) from `area`'s
  /// top left corner.
  static func local(
    _ area: CGRect,
    _ point: CGPoint
  ) -> CGPoint {
    CGPoint(
      x: point.x - area.minX,
      y: point.y - area.minY
    )
  }

  /// `centre` moved so the view stays over
  /// the arena (give or take `margin`); on
  /// an axis the arena doesn't fill, its
  /// middle. The view's height spans the
  /// arena's width, and its width the
  /// arena's height.
  func clamp(_ centre: Point) -> Point {
    Point(
      x: Self.clamp(
        centre.x,
        half: half(size.height),
        length: arena.width
      ),
      y: Self.clamp(
        centre.y,
        half: half(size.width),
        length: arena.height
      )
    )
  }

  /// `centre` dragged by `translation`
  /// points: the arena follows the finger,
  /// so the centre goes the other way. Down
  /// the screen is toward the arena's
  /// left; right, toward its bottom.
  func panned(
    _ centre: Point,
    by translation: CGSize
  ) -> Point {
    clamp(Point(
      x: centre.x + centimetres(
        translation.height
      ),
      y: centre.y - centimetres(
        translation.width
      )
    ))
  }

  /// The spot at `location` (points from
  /// the view's top left corner) while its
  /// middle shows `centre`.
  func spot(
    at location: CGPoint,
    centre: Point
  ) -> Point {
    Point(
      x: centre.x - centimetres(
        location.y - size.height / 2
      ),
      y: centre.y + centimetres(
        location.x - size.width / 2
      )
    )
  }

  /// Whether a touch that moved by
  /// `translation` is a tap rather than a
  /// drag: under 10 points.
  static func isTap(
    _ translation: CGSize
  ) -> Bool {
    let across = translation.width
    let down = translation.height
    return across * across + down * down
      < 100
  }

  /// Half of `points`, in centimetres.
  private func half(
    _ points: Double
  ) -> Int {
    centimetres(points / 2)
  }

  /// `points` in whole centimetres.
  private func centimetres(
    _ points: Double
  ) -> Int {
    let scale = ArenaScale.points
    return Int((points / scale).rounded())
  }

  /// `value` kept so a view `half` each
  /// way stays over `length`, or its
  /// middle if it can't.
  private static func clamp(
    _ value: Int,
    half: Int,
    length: Int
  ) -> Int {
    let low = half - margin
    let high = length - half + margin
    guard low <= high else {
      return length / 2
    }
    return min(max(value, low), high)
  }
}
