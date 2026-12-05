@testable import RuleSteward
import XCTest

/// Standing off: keeping a foe at the
/// edge of an ability's reach.
final class StandoffTests: XCTestCase {
  /// A shot that reaches 200 cm.
  private static let shot = Fixtures.hit(
    "Shot", power: 10, reach: .ranged(200)
  )

  /// A (shot, poke and a 300 cm move) at
  /// (400, 400); B (medium, 40 cm) at
  /// `foe`.
  private func battle(foe: Point) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A",
          abilities: [
            Fixtures.hit(
              "Jab",
              power: 10,
              reach: .melee(10)
            ),
            Self.shot,
          ]
        ),
      ],
      foes: [Fixtures.unit("B", speed: 50)],
      places: [Point(x: 400, y: 400), foe]
    )
  }

  /// Near B, A backs away to the edge of
  /// the shot (240 cm apart, less 2);
  /// far off, it closes in toward it, as
  /// far as its move goes.
  func testBacksAwayOrCloses() {
    let near = battle(
      foe: Point(x: 500, y: 400)
    )
    XCTAssertEqual(
      near.standoff(on: 1, with: 1),
      Point(x: 262, y: 400)
    )
    let far = battle(
      foe: Point(x: 1000, y: 400)
    )
    XCTAssertEqual(
      far.standoff(on: 1, with: 1),
      Point(x: 700, y: 400)
    )
  }

  /// From a planned spot above B, A backs
  /// away along the line through that
  /// spot, not through where it stands.
  func testFromAPlannedSpot() {
    let near = battle(
      foe: Point(x: 500, y: 400)
    )
    XCTAssertEqual(
      near.standoff(
        on: 1,
        with: 1,
        from: Point(x: 500, y: 300)
      ),
      Point(x: 500, y: 162)
    )
  }

  /// How far short the shot falls: none
  /// with B 100 cm off, 360 cm with it
  /// 600 off (240 reach); none for a unit
  /// it doesn't know.
  func testShortfall() {
    let spot = Point(x: 400, y: 400)
    let near = battle(
      foe: Point(x: 500, y: 400)
    )
    XCTAssertEqual(
      near.shortfall(1, from: spot, to: 1),
      0
    )
    let far = battle(
      foe: Point(x: 1000, y: 400)
    )
    XCTAssertEqual(
      far.shortfall(1, from: spot, to: 1),
      360
    )
    XCTAssertNil(
      far.shortfall(1, from: spot, to: 5)
    )
  }

  /// With no ability picked, the longest
  /// reach is kept: the shot's, not the
  /// jab's.
  func testLongestReach() {
    let near = battle(
      foe: Point(x: 500, y: 400)
    )
    XCTAssertEqual(
      near.standoff(on: 1),
      near.standoff(on: 1, with: 1)
    )
  }

  /// Once Wren has thrown her dagger (a
  /// bonus, once a turn), the longest
  /// reach she can still use is her
  /// shortsword's, so she stands off at
  /// its edge, not the throw's.
  func testOnlyWhatsLeft() throws {
    var battle = Battle(
      party: [.wren],
      foes: [Fixtures.unit("B", speed: 50)],
      places: [
        Point(x: 400, y: 400),
        Point(x: 600, y: 400),
      ]
    )
    XCTAssertEqual(
      battle.standoff(on: 1),
      battle.standoff(on: 1, with: 1)
    )
    try battle.use(1, on: 1)
    XCTAssertEqual(
      battle.standoff(on: 1),
      battle.standoff(on: 1, with: 0)
    )
    XCTAssertNotEqual(
      battle.standoff(on: 1, with: 0),
      battle.standoff(on: 1, with: 1)
    )
  }

  /// Not on an ally, nor with an ability it
  /// lacks, nor on a unit it doesn't know,
  /// nor standing on one spot.
  func testNone() {
    let near = battle(
      foe: Point(x: 500, y: 400)
    )
    XCTAssertNil(near.standoff(on: 0))
    XCTAssertNil(
      near.standoff(on: 1, with: 9)
    )
    XCTAssertNil(near.standoff(on: 5))
    let same = battle(
      foe: Point(x: 400, y: 400)
    )
    XCTAssertNil(same.standoff(on: 1))
    var over = near
    over.playPlainly()
    XCTAssertNil(over.standoff(on: 1))
  }
}
