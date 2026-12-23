import CoreGraphics
import RuleSteward

/// What an arena view shows: the arena
/// seen at a slant (`ArenaScale`) at a
/// zoom, through a window onto it whose
/// centre (`middle`) is kept on the arena
/// as it pans. Units stand upright on the
/// floor (`body`), so a touch on one
/// picks it.
/// Only drawing uses fractions; the rules
/// never see them.
struct ArenaCamera {
  /// How far past its edge the middle may
  /// pan, in centimetres.
  static let margin = 50
  /// How far a pinch zooms out and in.
  static let zooms = 0.4...2.5

  /// The arena shown.
  let arena: Arena
  /// How close it's seen: 1 is
  /// `ArenaScale.points` a centimetre.
  let zoom: Double
  /// Where the centre is drawn, in points
  /// from the view's top left corner.
  let middle: CGPoint

  /// A view `size` points big onto
  /// `arena` at `zoom`, its centre drawn
  /// `down` points from its top (else in
  /// its middle).
  init(
    _ arena: Arena,
    size: CGSize,
    zoom: Double = 1,
    down: Double? = nil
  ) {
    self.arena = arena
    self.zoom = zoom
    middle = CGPoint(
      x: size.width / 2,
      y: down ?? size.height / 2
    )
  }

  /// `camera` seen `wide` times as wide:
  /// as the arena draws it while a pair
  /// is framed (0.0.80), so a touch
  /// lands on what's drawn there.
  init(_ camera: Self, wide: Double) {
    arena = camera.arena
    zoom = camera.zoom / wide
    middle = camera.middle
  }

  /// How far down the screen the arena's
  /// centre is drawn: in the middle of
  /// what the panels leave clear (from
  /// `top` to `bottom`), until the arena
  /// `holds` still (`Fight.holdsArena`).
  /// Then it stays where it was kept, as
  /// the panels grow and shrink, for the
  /// rest of the `turn` (`Fight.turnKey`):
  /// back on the commands too (from
  /// 0.0.42: letting a unit go there
  /// moved it). Unless the panels would
  /// come within a fifth of the clear
  /// area of it: then it moves only that
  /// far, and stays there.
  struct Anchor: Equatable {
    let top: Double
    let bottom: Double
    let holds: Bool
    let turn: [Int]?

    /// The clear area's middle, now.
    var live: Double {
      (top + bottom) / 2
    }

    /// Where the centre is drawn, after
    /// `kept` was kept.
    func middle(_ kept: Kept) -> Double {
      guard holds || kept.held,
        let spot = kept.spot else {
        return live
      }
      let edge = (bottom - top) / 5
      return min(
        max(spot, top + edge),
        bottom - edge
      )
    }

    /// What to keep, after `kept` was kept
    /// at `old`: the live middle, until
    /// the arena holds this turn; then
    /// where it's drawn, the rest of it,
    /// so a move away from the panels
    /// stays as they shrink back (from
    /// 0.0.42: picking a target moved it
    /// up, letting it go dropped it back).
    func keep(
      _ kept: Kept,
      after old: Self
    ) -> Kept {
      guard turn == old.turn,
        holds || kept.held,
        kept.spot != nil else {
        return Kept(spot: live, held: holds)
      }
      return Kept(
        spot: middle(kept), held: true
      )
    }
  }

  /// Where the arena's centre was last
  /// kept (`Anchor`), and whether it has
  /// held still this turn.
  struct Kept: Equatable {
    let spot: Double?
    let held: Bool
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

  /// `zoom` pinched by `scale`, kept to
  /// `zooms`.
  static func zoomed(
    _ zoom: Double,
    by scale: Double
  ) -> Double {
    min(
      max(zoom * scale, zooms.lowerBound),
      zooms.upperBound
    )
  }

  /// How big a unit `radius` cm round
  /// stands, in points at zoom 1: a
  /// little narrower than its circle, and
  /// a bit more than its width tall.
  static func body(radius: Int) -> CGSize {
    let across = Double(radius)
      * ArenaScale.points
    return CGSize(
      width: across * 1.4,
      height: across * 2.4
    )
  }

  /// `centre` kept on the arena, give or
  /// take `margin`.
  func clamp(_ centre: Point) -> Point {
    Point(
      x: Self.clamp(
        centre.x, length: arena.width
      ),
      y: Self.clamp(
        centre.y, length: arena.height
      )
    )
  }

  /// `centre` dragged by `translation`
  /// points: the arena follows the finger,
  /// so the centre goes the other way.
  func panned(
    _ centre: Point,
    by translation: CGSize
  ) -> Point {
    let step = ArenaScale.step(
      CGVector(
        dx: translation.width,
        dy: translation.height
      ),
      zoom: zoom
    )
    return clamp(Point(
      x: centre.x - Self.whole(step.x),
      y: centre.y - Self.whole(step.y)
    ))
  }

  /// Where spot `spot` is drawn, from the
  /// view's top left corner, while its
  /// middle shows `centre`.
  func location(
    of spot: Point,
    centre: Point
  ) -> CGPoint {
    ArenaScale.location(
      x: spot.x,
      y: spot.y,
      centre: (centre.x, centre.y),
      middle: middle,
      zoom: zoom
    )
  }

  /// The spot on the floor at `location`
  /// (points from the view's top left
  /// corner) while its middle shows
  /// `centre`.
  func floor(
    at location: CGPoint,
    centre: Point
  ) -> Point {
    let step = ArenaScale.step(
      CGVector(
        dx: location.x - middle.x,
        dy: location.y - middle.y
      ),
      zoom: zoom
    )
    return Point(
      x: centre.x + Self.whole(step.x),
      y: centre.y + Self.whole(step.y)
    )
  }

  /// What a touch is on.
  enum Hit: Equatable {
    /// Unit `id`, standing at `place`.
    case unit(Int, place: Point)
    /// The floor, at a spot.
    case floor(Point)

    /// Where it is on the floor.
    var spot: Point {
      switch self {
      case let .unit(_, place):
        place
      case let .floor(spot):
        spot
      }
    }
  }

  /// What a touch at `location` is on, as
  /// it's drawn: the front unit standing
  /// there (lowest on the screen), if one
  /// is; else the floor there.
  func hit(
    at location: CGPoint,
    centre: Point,
    among tokens: [ArenaDrawing.Token]
  ) -> Hit {
    let standing = tokens
      .filter {
        body(of: $0, centre: centre)
          .contains(location)
      }
      .max {
        $0.place.y - $0.place.x
          < $1.place.y - $1.place.x
      }
    guard let standing else {
      return .floor(floor(
        at: location, centre: centre
      ))
    }
    return .unit(
      standing.id, place: standing.place
    )
  }

  /// Where `token`'s body stands in the
  /// view: up from the middle of its
  /// circle.
  func body(
    of token: ArenaDrawing.Token,
    centre: Point
  ) -> CGRect {
    let foot = location(
      of: token.place, centre: centre
    )
    let stands = Self.body(
      radius: token.radius
    )
    let wide = stands.width * zoom
    let tall = stands.height * zoom
    return CGRect(
      x: foot.x - wide / 2,
      y: foot.y - tall,
      width: wide,
      height: tall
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

  /// `value` in whole centimetres.
  private static func whole(
    _ value: Double
  ) -> Int {
    Int(value.rounded())
  }

  /// `value` kept within `length`, give
  /// or take `margin`.
  private static func clamp(
    _ value: Int,
    length: Int
  ) -> Int {
    min(
      max(value, -margin),
      length + margin
    )
  }
}
