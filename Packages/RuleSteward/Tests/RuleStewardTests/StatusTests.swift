@testable import RuleSteward
import XCTest

/// Statuses (0.0.64): a hit that wears a
/// layer leaves one, unless the layer's
/// material stops it; each lasts a count
/// of the unit's own turns.
final class StatusTests: XCTestCase {
  /// A hit across the arena that leaves
  /// `status`.
  private func hit(
    _ status: Status,
    power: Int = 100
  ) -> Ability {
    Ability(
      "Zap",
      power: power,
      kind: .shock,
      discipline: .unarmed,
      reach: Fixtures.far,
      inflicts: status
    )
  }

  /// A (and C, if `pair`) with a hit that
  /// leaves `status`, then a poke, against
  /// B, as quick, in `layers` (a flesh
  /// hide unless given), and any `more`
  /// foes; all on one spot.
  private func battle(
    _ status: Status,
    layers: [Layer]? = nil,
    pair: Bool = false,
    more: [Unit] = []
  ) -> Battle {
    let skills = [hit(status), Fixtures.poke]
    let party = (pair ? ["A", "C"] : ["A"])
      .map {
        Fixtures.unit($0, abilities: skills)
      }
    let foes = [
      Fixtures.unit("B", layers: layers),
    ] + more
    return Battle(
      party: party,
      foes: foes,
      places: Fixtures.together(
        party.count + foes.count
      )
    )
  }

  /// A hit on flesh leaves its status,
  /// logged with how long; the forecast
  /// says so too.
  func testLands() throws {
    var battle = battle(.shocked)
    let strike = try battle
      .forecast(0, on: 1).strike
    XCTAssertEqual(
      strike?.inflicts, .shocked
    )
    XCTAssertNil(strike?.stopper)
    try battle.act(0, on: 1)
    XCTAssertEqual(
      battle.units[1].statuses,
      [Afflicted(status: .shocked, turns: 2)]
    )
    XCTAssertEqual(
      Fixtures.lines(battle).last,
      "  B is Shocked (2 turns)"
    )
  }

  /// A hit landing on a layer of a
  /// material that stops the status
  /// leaves none: the log and the
  /// forecast name the layer.
  func testStopped() throws {
    var battle = battle(.shocked, layers: [
      Layer(
        "Shield",
        material: .wood,
        points: 500
      ),
    ])
    let strike = try battle
      .forecast(0, on: 1).strike
    XCTAssertNil(strike?.inflicts)
    XCTAssertEqual(strike?.stopper, "Shield")
    XCTAssertEqual(strike?.stopped, .shocked)
    try battle.act(0, on: 1)
    XCTAssertTrue(
      battle.units[1].statuses.isEmpty
    )
    XCTAssertEqual(
      Fixtures.lines(battle).last,
      "  B's Shield stops Shocked"
    )
  }

  /// Shocked, a wait is a quarter longer
  /// (90 ticks for a turn stood still,
  /// so 112); it lasts two of B's turns,
  /// and a hit in between starts the
  /// count afresh.
  func testTaxAndWearingOff() throws {
    var battle = battle(.shocked)
    try battle.act(0, on: 1)
    try battle.act(0, on: 0)
    XCTAssertEqual(
      battle.units[1].nextTurn, 212
    )
    XCTAssertEqual(
      battle.units[1].statuses.map(\.turns),
      [1]
    )
    try battle.act(0, on: 1)
    XCTAssertEqual(
      battle.units[1].statuses.map(\.turns),
      [2]
    )
    try battle.act(0, on: 0)
    try battle.act(1, on: 1)
    try battle.act(0, on: 0)
    XCTAssertTrue(
      battle.units[1].statuses.isEmpty
    )
    XCTAssertEqual(
      Fixtures.lines(battle).last,
      "  B is no longer Shocked"
    )
  }

  /// A stun puts B's next turn 30 ticks
  /// later, once: a second while it lasts
  /// does nothing, and it's gone once B
  /// has had its turn.
  func testStun() throws {
    var battle = battle(.stunned, pair: true)
    try battle.act(0, on: 2)
    XCTAssertEqual(
      battle.units[2].nextTurn, 130
    )
    XCTAssertEqual(
      Fixtures.lines(battle).last,
      "  B is Stunned (1 turn)"
    )
    try battle.act(0, on: 2)
    XCTAssertEqual(
      battle.units[2].nextTurn, 130
    )
    XCTAssertEqual(
      battle.units[2].statuses.count, 1
    )
    try battle.act(Turn())
    XCTAssertTrue(
      battle.units[2].statuses.isEmpty
    )
  }

  /// Chilled, B has half its movement.
  func testChilled() throws {
    var battle = battle(.chilled)
    try battle.act(0, on: 1)
    XCTAssertEqual(battle.next, 1)
    XCTAssertEqual(battle.moveLeft, 150)
  }

  /// Burning, B takes 150 burn as its
  /// turn ends: at 93% 139, by 125% on
  /// flesh 173.
  func testBurning() throws {
    var battle = battle(.burning)
    try battle.act(0, on: 1)
    let before = battle.units[1].layers[0]
    try battle.act(Turn())
    XCTAssertEqual(
      battle.units[1].layers[0], before - 173
    )
    XCTAssertTrue(
      Fixtures.lines(battle).contains(
        "  B suffers: Burning"
      )
    )
  }

  /// A burn that knocks out the last foe
  /// ends the battle; with another foe
  /// up, it goes on.
  func testBurnsOut() throws {
    let thin = [
      Layer(
        "Skin", material: .flesh, points: 150
      ),
    ]
    var battle = battle(
      .burning, layers: thin
    )
    try battle.act(0, on: 1)
    try battle.act(Turn())
    XCTAssertEqual(battle.winner, .party)
    XCTAssertEqual(
      Fixtures.lines(battle).suffix(2),
      [
        "  B is knocked out",
        "The party wins",
      ]
    )
    var longer = self.battle(
      .burning,
      layers: thin,
      more: [Fixtures.unit("D", speed: 50)]
    )
    try longer.act(0, on: 1)
    try longer.act(Turn())
    XCTAssertNil(longer.winner)
    XCTAssertEqual(
      Fixtures.lines(longer).last,
      "  B is knocked out"
    )
  }

  /// Burning ground that knocks a
  /// Burning unit out is the end of it:
  /// the status doesn't burn it again or
  /// knock it out twice, even with an
  /// ally still up (Dot's review).
  func testGroundFirst() throws {
    let pit = Ground(
      x: 400,
      y: 350,
      width: 100,
      height: 100,
      name: "Pit",
      footing: .burning(5000)
    )
    let far = Point(x: 1300, y: 400)
    var battle = Battle(
      party: [
        Fixtures.unit("A", abilities: [
          hit(.burning),
        ]),
      ],
      foes: [
        Fixtures.unit("B"),
        Fixtures.unit("D", speed: 50),
      ],
      arena: Arena(
        width: 1500,
        height: 800,
        grounds: [pit]
      ),
      places: [
        Point(x: 300, y: 400),
        Point(x: 450, y: 400),
        far,
      ]
    )
    try battle.act(0, on: 1)
    XCTAssertTrue(
      battle.units[1].has(.burning)
    )
    try battle.act(Turn())
    XCTAssertNil(battle.winner)
    let lines = Fixtures.lines(battle)
    XCTAssertEqual(lines.suffix(3), [
      "  B is burned by the Pit",
      "  B's Hide -907 (0)",
      "  B is knocked out",
    ])
    XCTAssertFalse(
      lines.contains("  B suffers: Burning")
    )
  }
}
