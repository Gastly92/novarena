@testable import RuleSteward
import XCTest

/// Moving others (0.0.68): a hit with a
/// push knocks its target straight back.
final class ShoveTests: XCTestCase {
  /// A blow that knocks back 1 m.
  private let ram = Ability(
    "Ram",
    power: 100,
    kind: .crush,
    discipline: .unarmed,
    reach: Fixtures.far,
    push: 100
  )

  /// A at 300 across with the ram, B of
  /// `size` at 500, in an arena 1000
  /// across with `walls` and `grounds`,
  /// and any `more` foes at `spots`.
  private func battle(
    size: Size = .medium,
    walls: [Wall] = [],
    grounds: [Ground] = [],
    more: [Unit] = [],
    at spots: [Point] = []
  ) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A", speed: 200, abilities: [ram]
        ),
      ],
      foes: [
        Fixtures.unit("B", size: size),
      ] + more,
      arena: Arena(
        width: 1000,
        height: 800,
        walls: walls,
        grounds: grounds
      ),
      places: [
        Point(x: 300, y: 400),
        Point(x: 500, y: 400),
      ] + spots
    )
  }

  /// A medium unit goes the whole metre,
  /// straight away, logged; the forecast
  /// says where.
  func testKnocksBack() throws {
    var battle = battle()
    let end = Point(x: 600, y: 400)
    XCTAssertEqual(
      try battle.forecast(0, on: 1)
        .strike?.pushed,
      end
    )
    try battle.act(0, on: 1)
    XCTAssertEqual(
      battle.units[1].place, end
    )
    XCTAssertEqual(
      Fixtures.lines(battle).last,
      "  B is pushed to (600, 400)"
    )
  }

  /// The small go half as far again, the
  /// large half as far, the huge not at
  /// all.
  func testBySize() throws {
    let ends: [(Size, Int)] = [
      (.small, 650), (.large, 550),
      (.huge, 500),
    ]
    for (size, end) in ends {
      var battle = battle(size: size)
      try battle.act(0, on: 1)
      XCTAssertEqual(
        battle.units[1].place.x, end
      )
    }
  }

  /// Someone in the way stops it short:
  /// D, 90 cm behind B, leaves it 10 cm
  /// (two medium circles are 80 apart).
  /// On the attacker's own spot there's
  /// no way to go, so it stays.
  func testStopsShort() throws {
    var battle = battle(
      more: [Fixtures.unit("D", speed: 50)],
      at: [Point(x: 590, y: 400)]
    )
    try battle.act(0, on: 1)
    XCTAssertEqual(
      battle.units[1].place.x, 510
    )
    var close = Battle(
      party: [
        Fixtures.unit("A", abilities: [ram]),
      ],
      foes: [Fixtures.unit("B")],
      places: Fixtures.together(2)
    )
    try close.act(0, on: 1)
    XCTAssertEqual(
      close.units[1].place,
      Fixtures.together(1)[0]
    )
  }

  /// Where Kestrel-9's Hydraulic Ram
  /// (1.5 m) leaves a unit of `size`
  /// that stood `spot` across, from 300.
  private func rammed(
    _ size: Size, at spot: Int
  ) throws -> Int {
    var battle = Battle(
      party: [.kestrel],
      foes: [
        Fixtures.unit(
          "B", speed: 50, size: size
        ),
      ],
      places: [
        Point(x: 300, y: 400),
        Point(x: spot, y: 400),
      ]
    )
    try battle.act(0, on: 1)
    return battle.units[1].place.x
  }

  /// A push that isn't a whole number of
  /// steps goes its last part step too:
  /// Hydraulic Ram's 1.5 m moves a large
  /// unit 75 cm and a small one 225, each
  /// from within its reach.
  func testPartSteps() throws {
    XCTAssertEqual(
      try rammed(.large, at: 450), 525
    )
    XCTAssertEqual(
      try rammed(.small, at: 400), 625
    )
  }

  /// A hit that wears nothing moves no
  /// one: a warded unit stays.
  func testNeedsToLand() throws {
    var battle = battle()
    battle.units[1].wards = 1
    try battle.act(0, on: 1)
    XCTAssertEqual(
      battle.units[1].place.x, 500
    )
  }

  /// Raised ground behind it stops it at
  /// the ledge; from on top, it's knocked
  /// down off it.
  func testLedges() throws {
    let rise = Ground(
      x: 560,
      y: 300,
      width: 200,
      height: 200,
      name: "Rise",
      footing: .raised(100)
    )
    var below = battle(grounds: [rise])
    try below.act(0, on: 1)
    XCTAssertEqual(
      below.units[1].place.x, 550
    )
    let top = Ground(
      x: 440,
      y: 300,
      width: 100,
      height: 200,
      name: "Rise",
      footing: .raised(100)
    )
    var above = battle(grounds: [top])
    try above.act(0, on: 1)
    XCTAssertEqual(
      above.units[1].place.x, 600
    )
  }

  /// Knocked down off one rise, it stops
  /// before the next: no climbing back
  /// up, even to the same height.
  func testNoClimbingBack() throws {
    let rises = [440, 560].map { x in
      Ground(
        x: x,
        y: 300,
        width: 100,
        height: 200,
        name: "Rise",
        footing: .raised(100)
      )
    }
    var battle = battle(grounds: rises)
    try battle.act(0, on: 1)
    XCTAssertEqual(
      battle.units[1].place.x, 550
    )
  }
}
