import XCTest

/// Spots in the arena, in centimetres: the
/// arena says what its middle shows
/// (`ArenaScale.says`), so a test finds a
/// spot wherever the camera is.
extension XCUIApplication {
  /// The arena.
  var arena: XCUIElement {
    buttons["arena"]
  }

  /// The arena's middle, in centimetres.
  @MainActor
  var arenaCentre: (x: Int, y: Int)? {
    let said = arena.value as? String
    return ArenaScale.centre(
      from: said ?? ""
    )
  }

  /// Spot `x`, `y` (cm) where the arena
  /// draws it now, from its top left
  /// corner; none if the arena doesn't
  /// say where it is.
  @MainActor
  private func point(
    x: Int,
    y: Int
  ) -> CGPoint? {
    arenaCentre.map {
      ArenaScale.location(
        x: x,
        y: y,
        centre: $0,
        size: arena.frame.size
      )
    }
  }

  /// A point `across` and `down` the
  /// arena, as fractions of its size.
  @MainActor
  func arenaPoint(
    across: Double,
    down: Double
  ) -> XCUICoordinate {
    arena.coordinate(
      withNormalizedOffset: CGVector(
        dx: across, dy: down
      )
    )
  }

  /// Spot `x`, `y` (cm) in the arena,
  /// panned into view first (by a drag
  /// from a corner) if it's off the
  /// screen or near its edge.
  @MainActor
  func spot(
    x: Int,
    y: Int
  ) -> XCUICoordinate {
    let size = arena.frame.size
    let inside = CGRect(
      origin: .zero, size: size
    )
    .insetBy(
      dx: size.width / 10,
      dy: size.height / 10
    )
    if let shown = point(x: x, y: y),
      !inside.contains(shown) {
      pan(
        right: size.width / 2 - shown.x,
        down: size.height / 2 - shown.y
      )
    }
    let shown = point(x: x, y: y)
    XCTAssertNotNil(
      shown, "The arena says no middle"
    )
    return arena.coordinate(
      withNormalizedOffset: .zero
    )
    .withOffset(CGVector(
      dx: shown?.x ?? 0,
      dy: shown?.y ?? 0
    ))
  }

  /// Drags the arena `right` and `down`
  /// points (as far as it fits), starting
  /// near the corner the drag leads away
  /// from, clear of the unit on turn in
  /// the middle.
  @MainActor
  func pan(right: Double, down: Double) {
    let size = arena.frame.size
    let fromX = right < 0 ? 0.95 : 0.05
    let fromY = down < 0 ? 0.95 : 0.05
    let start = arenaPoint(
      across: fromX, down: fromY
    )
    let end = arenaPoint(
      across: fromX + Self.fit(
        right, from: fromX, side: size.width
      ),
      down: fromY + Self.fit(
        down, from: fromY, side: size.height
      )
    )
    start.press(
      forDuration: 0.1, thenDragTo: end
    )
  }

  /// `move` points along a side `side`
  /// points long, as a fraction of it,
  /// kept to what fits from `start` (a
  /// fraction too).
  private static func fit(
    _ move: Double,
    from start: Double,
    side: Double
  ) -> Double {
    let room = (move < 0 ? start : 1 - start)
      * 0.9
    return max(-room, min(room, move / side))
  }
}
