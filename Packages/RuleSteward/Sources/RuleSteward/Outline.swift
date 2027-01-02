public extension Battle {
  /// The outline of what `action` by
  /// the unit on turn would cover from
  /// `stand` (where it stands, if
  /// none), for the screen to draw: a
  /// cone as a fan from the unit out to
  /// its reach, a line as a strip to
  /// where it ends (`lineEnd`); corner
  /// by corner. Empty for any other
  /// skill, with no spot or no way to
  /// go by, or with nobody on turn.
  func outline(
    of action: Action,
    from stand: Point? = nil
  ) -> [Point] {
    guard let mover = try? ready(),
      mover.unit.abilities.indices
        .contains(action.ability),
      let aim = action.spot
    else { return [] }
    let from = stand ?? mover.place
    let chosen = mover.unit
      .abilities[action.ability]
    guard let way = Self.way(
      from: from, to: aim
    ) else { return [] }
    let most = length(of: chosen, by: mover)
    switch chosen.aim {
    case let .cone(spread):
      return Self.fan(
        from, along: way, spread, out: most
      )
    case let .line(width):
      let end = lineEnd(
        chosen,
        along: way,
        from: from,
        by: mover
      )
      return Self.strip(
        from, to: end, along: way, width
      )
    case .unit, .around, .blast:
      return []
    }
  }
}

extension Battle {
  /// `far` centimetres from `spot` the
  /// way of `step`.
  private static func out(
    _ spot: Point,
    _ step: Point,
    by far: Int
  ) -> Point {
    let size = max(far, 1)
    return spot.toward(
      Point(
        x: spot.x + step.x * size,
        y: spot.y + step.y * size,
        z: spot.z
      ),
      by: far
    )
  }

  /// A cone's outline: `from`, then
  /// nine spots across its far edge,
  /// `most` out.
  private static func fan(
    _ from: Point,
    along way: Point,
    _ spread: Int,
    out most: Int
  ) -> [Point] {
    [from] + (-4...4).map {
      let lean = spread * $0
      let step = Point(
        x: way.x * 400 - way.y * lean,
        y: way.y * 400 + way.x * lean
      )
      return out(from, step, by: most)
    }
  }

  /// A line's outline: its four
  /// corners, half of `width` to each
  /// side of `from` and of `end`.
  private static func strip(
    _ from: Point,
    to end: Point,
    along way: Point,
    _ width: Int
  ) -> [Point] {
    let side = Point(x: -way.y, y: way.x)
    let left = out(from, side, by: width / 2)
    let across = left.x - from.x
    let down = left.y - from.y
    let corner = { (spot: Point, way: Int) in
      Point(
        x: spot.x + way * across,
        y: spot.y + way * down
      )
    }
    return [
      corner(from, 1),
      corner(end, 1),
      corner(end, -1),
      corner(from, -1),
    ]
  }
}
