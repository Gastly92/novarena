import XCTest

/// Spots in the arena, in centimetres: the
/// arena says the spot its camera centres
/// on and where it's drawn, its clear
/// area (between the panels) and its
/// zoom (`ArenaScale.says`), so a test
/// finds a spot wherever the camera is.
extension XCUIApplication {
  /// Waits, then Waits again to face the
  /// nearest foe as the turn ends (D4).
  func waitTurn() {
    buttons["Wait"].tap()
    buttons["face-wait"].tap()
  }

  /// The arena.
  var arena: XCUIElement {
    buttons["arena"]
  }

  /// What the arena says: the spot it
  /// centres on (cm) and where it's
  /// drawn, its clear area (points, in
  /// the arena) and its zoom.
  @MainActor
  private var probe: ArenaScale.Probe? {
    let said = arena.value as? String
    return ArenaScale.probe(
      from: said ?? ""
    )
  }

  /// The spot the camera centres on, in
  /// centimetres.
  @MainActor
  var arenaCentre: (x: Int, y: Int)? {
    probe?.centre
  }

  /// Where the camera's centre is drawn,
  /// in points down its clear area.
  @MainActor
  var arenaMiddle: Double? {
    probe.map { $0.area.minY + $0.middle.y }
  }

  /// The lowest the camera's centre is
  /// drawn while the arena holds still: a
  /// fifth of the clear area above its
  /// bottom (`ArenaCamera.Anchor`).
  @MainActor
  var arenaLowest: Double {
    clear.maxY - clear.height / 5
  }

  /// How close the arena is seen.
  @MainActor
  var arenaZoom: Double? {
    probe?.zoom
  }

  /// The clear area, in the arena; the
  /// whole arena if it doesn't say.
  @MainActor
  private var clear: CGRect {
    probe?.area ?? CGRect(
      origin: .zero, size: arena.frame.size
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
    probe.map {
      let inArea = ArenaScale.location(
        x: x,
        y: y,
        centre: $0.centre,
        middle: $0.middle,
        zoom: $0.zoom
      )
      return CGPoint(
        x: $0.area.minX + inArea.x,
        y: $0.area.minY + inArea.y
      )
    }
  }

  /// A point `across` and `down` the
  /// arena's clear area, as fractions of
  /// its size.
  @MainActor
  func arenaPoint(
    across: Double,
    down: Double
  ) -> XCUICoordinate {
    let area = clear
    return arena.coordinate(
      withNormalizedOffset: .zero
    )
    .withOffset(CGVector(
      dx: area.minX + across * area.width,
      dy: area.minY + down * area.height
    ))
  }

  /// Spot `x`, `y` (cm) in the arena,
  /// panned into view first (by drags
  /// from a corner, up to four, as one
  /// moves it a clear area's size at
  /// most) if it's out of the clear area
  /// or near its edge.
  @MainActor
  func spot(
    x: Int,
    y: Int
  ) -> XCUICoordinate {
    let area = clear
    let inside = area.insetBy(
      dx: area.width / 10,
      dy: area.height / 10
    )
    for _ in 0..<4 {
      guard let shown = point(x: x, y: y),
        !inside.contains(shown) else {
        break
      }
      pan(
        right: area.midX - shown.x,
        down: area.midY - shown.y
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
  /// near the corner of the clear area
  /// the drag leads away from, clear of
  /// the unit on turn in the middle.
  @MainActor
  func pan(right: Double, down: Double) {
    let size = clear.size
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
