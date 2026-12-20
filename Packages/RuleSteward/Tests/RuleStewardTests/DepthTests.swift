@testable import RuleSteward
import XCTest

/// Units for the layer tests.
extension Fixtures {
  /// A knight: 30 points of metal plate
  /// over a 50-point flesh body; with
  /// `passives`.
  static func knight(
    _ passives: [Passive] = []
  ) -> BattleUnit {
    Self.wearing(
      [
        Layer(
          "Plate",
          material: .metal,
          points: 30
        ),
        Layer(
          "Body",
          material: .flesh,
          points: 50
        ),
      ],
      passives: passives
    )
  }

  static func wearing(
    _ layers: [Layer],
    passives: [Passive] = []
  ) -> BattleUnit {
    BattleUnit(
      id: 0,
      side: .foes,
      unit: Self.unit(
        "K",
        layers: layers,
        passives: passives
      ),
      place: Point(x: 0, y: 0)
    )
  }

  /// What each layer lost to `amount` of
  /// `ability`.
  static func wear(
    _ amount: Int,
    _ ability: Ability,
    on unit: inout BattleUnit
  ) -> [Int] {
    unit.take(amount, from: ability)
      .map(\.lost)
  }
}

/// D3: hits landing under the outermost
/// layer, a body broken from under the
/// plate, and what the other side has
/// seen of a unit's layers.
final class DepthTests: XCTestCase {
  /// A crush with no power that lands
  /// `depth` layers under the outermost.
  private func under(
    _ depth: Int,
    kind: Kind = .crush
  ) -> Ability {
    Ability(
      "Under",
      power: 0,
      kind: kind,
      discipline: .blades,
      depth: depth
    )
  }

  /// A hit with depth lands under the
  /// outermost layer left, missing it: one
  /// deep on the knight, the body; any
  /// deeper, still the body, the last.
  /// Breaking it knocks out, the plate
  /// untouched.
  func testDepth() {
    var unit = Fixtures.knight()
    XCTAssertEqual(
      unit.take(20, from: under(1))
        .map(\.layer),
      [1]
    )
    XCTAssertEqual(unit.layers, [30, 30])
    XCTAssertEqual(
      Fixtures.wear(
        40, under(5), on: &unit
      ),
      [30]
    )
    XCTAssertEqual(unit.layers, [30, 0])
    XCTAssertTrue(unit.isOut)
  }

  /// With a last stand and the plate
  /// still on, a body broken from under it
  /// is exposed: the next hit that wears
  /// anything, the plate too, knocks out.
  func testExposedUnderPlate() {
    var unit = Fixtures.knight(
      [.lastStand]
    )
    _ = Fixtures.wear(
      50, under(1), on: &unit
    )
    XCTAssertTrue(unit.isExposed)
    let fire = Fixtures.hit(
      "Flame", power: 0, kind: .burn
    )
    XCTAssertEqual(
      Rules.matchup(.burn, .metal), .normal
    )
    XCTAssertEqual(
      Fixtures.wear(10, fire, on: &unit),
      [10]
    )
    XCTAssertEqual(unit.layers, [20, 0])
    XCTAssertTrue(unit.isOut)
  }

  /// A battle's log says when a hit leaves
  /// a last-stand unit exposed.
  func testLogsExposed() throws {
    var battle = Battle(
      party: [
        Fixtures.unit(
          "A",
          abilities: [
            Fixtures.hit(
              "Bash", power: 9000
            ),
          ]
        ),
      ],
      foes: [
        Fixtures.unit(
          "B",
          speed: 50,
          passives: [.lastStand]
        ),
      ],
      places: Fixtures.together(2)
    )
    try battle.act(0, on: 1)
    XCTAssertTrue(battle.units[1].isExposed)
    XCTAssertEqual(
      Fixtures.lines(battle).last,
      "  B is exposed"
    )
  }

  /// A hit whose every layer left is one
  /// it ignores does nothing.
  func testIgnoresAll() {
    var unit = Fixtures.knight()
    unit.layers = [30, 0]
    let ghost = Ability(
      "Ghost Blade",
      power: 0,
      kind: .crush,
      discipline: .blades,
      ignores: [.metal]
    )
    XCTAssertEqual(
      Fixtures.wear(20, ghost, on: &unit),
      []
    )
  }

  /// The other side sees the outermost
  /// layer from the start, and each layer
  /// under one that breaks; once seen, a
  /// layer stays seen, mended or not. A
  /// hit or a mend on a hidden layer
  /// doesn't show it (0.0.53).
  func testSeen() {
    var unit = Fixtures.wearing([
      Layer(
        "Shield",
        material: .energy,
        points: 10,
        recharge: 10
      ),
      Layer(
        "Plate",
        material: .metal,
        points: 30
      ),
      Layer(
        "Body",
        material: .flesh,
        points: 50
      ),
    ])
    XCTAssertEqual(unit.seen, [0])
    _ = Fixtures.wear(
      10, under(2, kind: .slash), on: &unit
    )
    XCTAssertEqual(unit.seen, [0])
    let bash = Fixtures.hit(
      "Bash", power: 0
    )
    _ = Fixtures.wear(10, bash, on: &unit)
    XCTAssertEqual(unit.layers[0], 0)
    XCTAssertEqual(unit.seen, [0, 1])
    _ = Fixtures.wear(100, bash, on: &unit)
    XCTAssertEqual(unit.layers[1], 0)
    XCTAssertEqual(unit.seen, [0, 1, 2])
    let mend = Fixtures.hit(
      "Mend", power: 0, kind: .mend
    )
    _ = unit.mend(50, from: mend)
    XCTAssertEqual(unit.seen, [0, 1, 2])
  }

  /// A kind's matchups, where they aren't
  /// normal, for its info line; none for
  /// a kind the table doesn't list.
  func testMatchups() {
    let slash = Kind.slash.matchups
    XCTAssertEqual(
      slash[.metal], Matchup(50)
    )
    XCTAssertNil(slash[.wood])
    XCTAssertTrue(
      Kind("new").matchups.isEmpty
    )
  }
}
