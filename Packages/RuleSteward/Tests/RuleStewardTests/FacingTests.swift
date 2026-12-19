@testable import RuleSteward
import XCTest

/// D4: which way units face, turning, and
/// blows that land round from the front.
final class FacingTests: XCTestCase {
  /// A sword swing: up to 30% more.
  private let swing = Ability(
    "Swing",
    power: 100,
    kind: .crush,
    discipline: .unarmed,
    reach: Fixtures.far,
    angle: .sweep(30)
  )

  /// A backstab: 50% more on the back.
  private let stab = Ability(
    "Stab",
    power: 100,
    kind: .crush,
    discipline: .unarmed,
    reach: Fixtures.far,
    angle: .backstab(50)
  )

  /// A (quickest) and D on the party, B
  /// between them nearer D, so B faces
  /// D, its back to A.
  private func battle(
    with ability: Ability
  ) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          hide: 100_000,
          abilities: [ability]
        ),
        Fixtures.unit("D"),
      ],
      foes: [
        Fixtures.unit("B", hide: 100_000),
      ],
      places: [
        Point(x: 300, y: 400),
        Point(x: 800, y: 400),
        Point(x: 600, y: 400),
      ]
    )
  }

  /// Rear rises smoothly with the angle,
  /// 0 ahead to 100 behind, in whole
  /// numbers; 0 with no offset.
  func testRear() {
    let north = Point(x: 0, y: -10)
    let rears = [
      Point(x: 0, y: -50),
      Point(x: 50, y: -50),
      Point(x: 50, y: 0),
      Point(x: -50, y: 50),
      Point(x: 0, y: 50),
      Point(x: 0, y: 0),
    ].map {
      Rules.rear(facing: north, offset: $0)
    }
    XCTAssertEqual(
      rears, [0, 14, 50, 85, 100, 0]
    )
  }

  /// One way to face lands a blow the
  /// same however long its step: a
  /// backstab's line can't hang on how
  /// far away the spot faced was (Dot's
  /// review).
  func testSameRay() throws {
    let rears = [1, 7, 100].map {
      Rules.rear(
        facing: Point(x: $0, y: $0),
        offset: Point(x: 50, y: -200)
      )
    }
    XCTAssertEqual(rears, [75, 75, 75])
    XCTAssertEqual(
      Rules.ray(Point(x: 0, y: 0)),
      Point(x: 0, y: 0)
    )
    XCTAssertEqual(
      Rules.rear(
        facing: Point(x: 2999, y: 1999),
        offset: Point(x: -2999, y: -1999)
      ),
      100
    )
    var near = battle(with: stab)
    var far = battle(with: stab)
    try near.face(Point(x: 400, y: 300))
    try far.face(Point(x: 900, y: -200))
    XCTAssertEqual(
      near.units[0].facing,
      far.units[0].facing
    )
  }

  /// A sweep grows with rear; a backstab
  /// counts only on the back.
  func testExtra() {
    let sweep = Angle.sweep(30)
    XCTAssertEqual(sweep.extra(rear: 0), 0)
    XCTAssertEqual(sweep.extra(rear: 50), 15)
    XCTAssertEqual(
      sweep.extra(rear: 100), 30
    )
    let back = Angle.backstab(50)
    XCTAssertEqual(back.extra(rear: 74), 0)
    XCTAssertEqual(back.extra(rear: 75), 50)
  }

  /// Everyone starts facing the nearest
  /// foe; a lone unit as it was.
  func testStartsFacingTheNearestFoe() {
    let fight = battle(with: swing)
    XCTAssertEqual(
      fight.units.map(\.facing),
      [
        Point(x: 1, y: 0),
        Point(x: -1, y: 0),
        Point(x: 1, y: 0),
      ]
    )
    XCTAssertEqual(
      fight.rear(
        of: 2, from: Point(x: 300, y: 400)
      ),
      100
    )
    let lone = Battle(
      party: [Fixtures.unit("A")], foes: []
    )
    XCTAssertEqual(
      lone.units[0].facing,
      Point(x: 0, y: 1)
    )
  }

  /// A swing in the back does 30% more,
  /// logged; the forecast shows it.
  func testSweepFromBehind() throws {
    var fight = battle(with: swing)
    let left = try fight.forecast(0, on: 2)
      .strike?.losses.first?.left
    try fight.act(0, on: 2)
    let now = fight.units[2].layers[0]
    XCTAssertEqual(left, now)
    XCTAssertTrue(
      Fixtures.lines(fight).contains(
        "  Off B's front: +30%"
      )
    )
    var head = battle(with: Fixtures.hit(
      "Swing", power: 100
    ))
    try head.act(0, on: 2)
    XCTAssertEqual(
      (100_000 - head.units[2].layers[0])
        * 130 / 100,
      100_000 - now
    )
  }

  /// A backstab counts on the back only:
  /// from the side, nothing more, and
  /// nothing logged.
  func testBackstab() throws {
    var back = battle(with: stab)
    try back.act(0, on: 2)
    var side = battle(with: stab)
    try side.act(Turn(
      before: Point(x: 500, y: 200),
      action: Action(0, on: 2)
    ))
    let lost = { (fight: Battle) in
      100_000 - fight.units[2].layers[0]
    }
    XCTAssertEqual(
      lost(back), lost(side) * 150 / 100
    )
    XCTAssertFalse(
      Fixtures.lines(side).contains {
        $0.contains("front")
      }
    )
  }

  /// Turning is free, at any point in a
  /// turn; a chosen way holds as the turn
  /// ends, its own spot keeps the way it
  /// faced, and a unit that didn't choose
  /// ends facing the nearest foe.
  func testTurning() throws {
    var fight = battle(with: swing)
    let left = fight.moveLeft
    try fight.face(Point(x: 300, y: 300))
    XCTAssertEqual(fight.moveLeft, left)
    XCTAssertEqual(
      fight.units[0].facing,
      Point(x: 0, y: -1)
    )
    try fight.face(Point(x: 300, y: 200))
    try fight.face(Point(x: 300, y: 400))
    XCTAssertEqual(
      fight.units[0].facing,
      Point(x: 0, y: -1)
    )
    try fight.endTurn()
    XCTAssertEqual(
      fight.units[0].facing,
      Point(x: 0, y: -1)
    )
    XCTAssertEqual(
      Fixtures.lines(fight).filter {
        $0.contains("turns to face")
      },
      ["  A turns to face (300, 300)"]
    )
    let next = try XCTUnwrap(fight.next)
    try fight.act(Turn(
      face: Point(x: 0, y: 0)
    ))
    XCTAssertTrue(
      fight.units[next].facing.x < 0
    )
  }

  /// Mid-turn, a unit turns the way it
  /// walks, then to the unit it strikes
  /// (0.0.57's notes); a way chosen
  /// first holds.
  func testLooksWhereItGoes() throws {
    var fight = battle(with: swing)
    try fight.move(to: Point(x: 300, y: 600))
    XCTAssertEqual(
      fight.units[0].facing,
      Point(x: 0, y: 1)
    )
    try fight.use(0, on: 2)
    XCTAssertEqual(
      fight.units[0].facing,
      Point(x: 3, y: -2)
    )
    var chosen = battle(with: swing)
    try chosen.face(Point(x: 300, y: 200))
    try chosen.move(
      to: Point(x: 300, y: 600)
    )
    try chosen.use(0, on: 2)
    XCTAssertEqual(
      chosen.units[0].facing,
      Point(x: 0, y: -1)
    )
  }

  /// Only a chosen new way is logged:
  /// not the turn to the nearest foe.
  func testLogsChosenTurns() throws {
    var chosen = battle(with: swing)
    try chosen.act(Turn(
      before: Point(x: 300, y: 600)
    ))
    XCTAssertEqual(
      chosen.units[0].facing,
      Point(x: 3, y: -2)
    )
    XCTAssertFalse(
      Fixtures.lines(chosen).contains {
        $0.contains("turns to face")
      }
    )
    var named = battle(with: swing)
    try named.act(Turn(
      before: Point(x: 300, y: 600),
      face: Point(x: 600, y: 400)
    ))
    XCTAssertTrue(
      Fixtures.lines(named).contains(
        "  A turns to face B"
      )
    )
  }
}
