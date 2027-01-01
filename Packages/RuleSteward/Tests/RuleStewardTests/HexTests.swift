@testable import RuleSteward
import XCTest

/// Made-up hexes and battles for the hex
/// tests.
enum Hexes {
  /// A hit across the arena.
  static let shot = Fixtures.hit(
    "Shot", power: 100
  )

  /// A second hex: half more, a turn.
  static let cursed = Status(
    "Cursed",
    effect: .shelter(150),
    turns: 1,
    kind: .hex
  )

  /// A bonus action laying `status`.
  static func lay(
    _ status: Status
  ) -> Ability {
    Ability(
      status.name,
      power: 0,
      kind: .hex,
      discipline: .unarmed,
      bonus: Bonus(status.name),
      reach: Fixtures.far,
      grants: status
    )
  }

  /// An energy shield of `points` over
  /// a flesh hide.
  static func shielded(
    _ points: Int
  ) -> [Layer] {
    [
      Layer(
        "Shield",
        material: .energy,
        points: points
      ),
      Layer(
        "Hide",
        material: .flesh,
        points: 1000
      ),
    ]
  }

  /// A (quick, with the shot and each
  /// of `hexes`) and ally E against B,
  /// in `layers` (a flesh hide unless
  /// given), and any `more` foes.
  static func battle(
    _ hexes: [Status] = [.condemned],
    layers: [Layer]? = nil,
    arena: Arena = .open,
    more: [Unit] = []
  ) -> Battle {
    Battle(
      party: [
        Fixtures.unit(
          "A",
          speed: 200,
          abilities: [shot] + hexes.map(lay)
        ),
        Fixtures.unit("E", speed: 60),
      ],
      foes: [
        Fixtures.unit(
          "B",
          speed: 50,
          layers: layers,
          abilities: [shot]
        ),
      ] + more,
      arena: arena,
      places: Fixtures.together(
        3 + more.count
      )
    )
  }
}

/// Hexes (0.0.91): a skill that does no
/// damage lays a status on a foe,
/// unless a ward or the outermost layer
/// left stops it.
final class HexTests: XCTestCase {
  /// A hex is for a foe, not the unit
  /// itself or an ally; the forecast
  /// says it lands, wearing nothing.
  /// Condemned, B takes a quarter more
  /// (92 is 115).
  func testLands() throws {
    var fight = Hexes.battle()
    Fixtures.expect(.badTarget) {
      try fight.use(1, on: 0)
    }
    Fixtures.expect(.badTarget) {
      try fight.use(1, on: 1)
    }
    let strike = try fight
      .forecast(1, on: 2).strike
    XCTAssertEqual(
      strike?.inflicts, .condemned
    )
    XCTAssertEqual(strike?.losses, [])
    try fight.use(1, on: 2)
    try fight.act(0, on: 2)
    XCTAssertEqual(
      Fixtures.lines(fight),
      [
        "[50] A",
        "  A: Condemned → B",
        "  B is Condemned (2 turns)",
        "  A: Shot → B",
        "  B's Hide -115 (885)",
      ]
    )
  }

  /// Different hexes stack; each lasts
  /// its count of B's own turns; the
  /// same one laid again starts afresh.
  func testStacksAndWearsOff() throws {
    var fight = Hexes.battle(
      [.condemned, Hexes.cursed]
    )
    try fight.use(1, on: 2)
    try fight.use(2, on: 2)
    XCTAssertEqual(
      fight.units[2].sheltered, 187
    )
    fight.units[2].nextTurn = 60
    try fight.endTurn()
    try fight.act(0, on: 0)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  B is no longer Cursed"
    )
    XCTAssertEqual(
      fight.units[2].statuses,
      [
        Afflicted(
          status: .condemned, turns: 1
        ),
      ]
    )
    try fight.use(1, on: 2)
    XCTAssertEqual(
      fight.units[2].statuses.map(\.turns),
      [2]
    )
  }

  /// A ward soaks a hex, using one of
  /// its hits; the forecast says so,
  /// with the hits left.
  func testWardSoaks() throws {
    var fight = Hexes.battle()
    fight.units[2].wards = 2
    let strike = try fight
      .forecast(1, on: 2).strike
    XCTAssertEqual(strike?.warded, 1)
    XCTAssertNil(strike?.inflicts)
    try fight.use(1, on: 2)
    XCTAssertTrue(
      fight.units[2].statuses.isEmpty
    )
    XCTAssertEqual(fight.units[2].wards, 1)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  B's ward holds (1 left)"
    )
  }

  /// The outermost layer left stops a
  /// hex if it's of a material that
  /// does, named by the log and the
  /// forecast; once it's broken, the
  /// hex lands.
  func testStopped() throws {
    var fight = Hexes.battle(
      layers: Hexes.shielded(100)
    )
    let strike = try fight
      .forecast(1, on: 2).strike
    XCTAssertNil(strike?.inflicts)
    XCTAssertEqual(strike?.stopper, "Shield")
    XCTAssertEqual(
      strike?.stopped, .condemned
    )
    try fight.use(1, on: 2)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  B's Shield stops Condemned"
    )
    try fight.endTurn()
    fight.units[2].layers = [0, 1000]
    try fight.use(1, on: 2)
    XCTAssertEqual(
      fight.units[2].statuses.map(\.status),
      [.condemned]
    )
  }

  /// With no layer left, nothing stops
  /// it.
  func testExposed() throws {
    var fight = Hexes.battle(layers: [])
    try fight.use(1, on: 2)
    XCTAssertEqual(
      fight.units[2].statuses.map(\.status),
      [.condemned]
    )
  }

  /// A hex can't be laid on a wall.
  func testNotOnAWall() {
    var fight = Hexes.battle(
      arena: Arena(
        width: 1500,
        height: 800,
        walls: [
          Wall(
            x: 100,
            y: 100,
            width: 100,
            height: 100
          ),
        ]
      )
    )
    let wall = fight.target(wall: 0)
    Fixtures.expect(.badTarget) {
      try fight.use(1, on: wall)
    }
  }

  /// Gorrum, warded by the foes'
  /// commander, which goes first: the
  /// forecast of Maren's Condemn on him
  /// says the ward soaks it.
  func testCommandersWard() throws {
    var fight = Battle(
      party: [.maren],
      foes: [.gorrum],
      places: Fixtures.together(2),
      commander: .foes
    )
    try fight.command(.ward(1))
    XCTAssertEqual(fight.next, 0)
    XCTAssertEqual(
      try fight.forecast(3, on: 1)
        .strike?.warded,
      Battle.wardHits - 1
    )
  }

  /// Maren's Condemn: for 30 mana, on
  /// Gorrum beside her; it's the turn's
  /// prayer, so Grace (on herself, hurt)
  /// waits.
  func testCondemn() throws {
    var fight = Battle(
      party: [.maren],
      foes: [.gorrum],
      places: Fixtures.together(2)
    )
    fight.units[1].nextTurn = 10_000
    fight.units[0].layers[0] -= 100
    try fight.use(3, on: 1)
    XCTAssertEqual(
      fight.units[0].amount(in: .mana), 70
    )
    XCTAssertEqual(
      fight.units[1].statuses.map(\.status),
      [.condemned]
    )
    Fixtures.expect(.acted) {
      try fight.use(2, on: 0)
    }
  }
}
