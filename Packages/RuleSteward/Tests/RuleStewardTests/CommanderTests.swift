@testable import RuleSteward
import XCTest

/// The commander: a place on the timeline
/// and an order a turn (restore, ward,
/// pass); wards that soak hits.
final class CommanderTests: XCTestCase {
  /// A (party) and B (foes), together,
  /// with the party's commander.
  private func battle() -> Battle {
    Battle(
      party: [Fixtures.unit("A")],
      foes: [Fixtures.unit("B")],
      places: Fixtures.together(2),
      commander: .party
    )
  }

  /// Its first turn ties the units' (100)
  /// and comes first; units wait. Passing
  /// moves its next turn on by 90, as a
  /// unit that doesn't move waits.
  func testTakesItsTurn() throws {
    var fight = battle()
    XCTAssertTrue(fight.commanderUp)
    XCTAssertEqual(
      fight.commanderSlot(in: fight.queue),
      0
    )
    Fixtures.expect(.commanding) {
      try fight.act(0, on: 1)
    }
    try fight.command(.pass)
    XCTAssertEqual(
      Fixtures.lines(fight),
      [
        "[100] Commander",
        "  The commander passes",
      ]
    )
    XCTAssertFalse(fight.commanderUp)
    XCTAssertEqual(
      fight.commander?.nextTurn, 190
    )
    XCTAssertEqual(
      fight.commanderSlot(in: fight.queue),
      2
    )
    Fixtures.expect(.notCommanding) {
      try fight.command(.pass)
    }
  }

  /// A restore gives back a quarter of
  /// the outermost layer that isn't
  /// whole, up to whole; not to a unit
  /// with nothing worn or a foe. A
  /// broken layer comes back too.
  func testRestores() throws {
    var fight = battle()
    XCTAssertFalse(
      fight.canCommand(.restore(0))
    )
    XCTAssertFalse(
      fight.canCommand(.restore(1))
    )
    fight.units[0].layers = [500]
    XCTAssertEqual(
      fight.plainOrder, .restore(0)
    )
    try fight.command(.restore(0))
    XCTAssertEqual(
      fight.units[0].layers, [750]
    )
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2),
      [
        "  The commander restores A",
        "  A's Hide +250 (750)",
      ]
    )
    var bare = battle()
    bare.units[0].layers = [0]
    try bare.command(.restore(0))
    XCTAssertEqual(
      bare.units[0].layers, [250]
    )
  }

  /// With two layers worn, a restore goes
  /// to the outer, the more worn inner
  /// one or not (from 0.0.46, owner's
  /// call); a broken outer one comes
  /// back, the inner worn or whole (from
  /// 0.0.64's notes: Gerald, his Plate
  /// broken, had nothing to restore).
  func testRestoresTheOuterLayer() throws {
    var inner = battle()
    let layered = Fixtures.unit(
      "A",
      layers: [
        Layer(
          "Shell",
          material: .metal,
          points: 100
        ),
        Layer(
          "Core",
          material: .flesh,
          points: 100
        ),
      ]
    )
    inner.units[0] = BattleUnit(
      id: 0,
      side: .party,
      unit: layered,
      place: inner.units[0].place
    )
    var broken = inner
    inner.units[0].layers = [60, 40]
    try inner.command(.restore(0))
    XCTAssertEqual(
      inner.units[0].layers, [85, 40]
    )
    var gone = broken
    broken.units[0].layers = [0, 40]
    try broken.command(.restore(0))
    XCTAssertEqual(
      broken.units[0].layers, [25, 40]
    )
    gone.units[0].layers = [0, 100]
    try gone.command(.restore(0))
    XCTAssertEqual(
      gone.units[0].layers, [25, 100]
    )
  }

  /// On a last stand, a restore mends the
  /// body, not the broken layers over it:
  /// no longer exposed, the unit stands a
  /// hit that wears it.
  func testRestoresTheBody() throws {
    let armor = Layer(
      "Plate", material: .metal, points: 800
    )
    let hide = Layer(
      "Hide", material: .flesh, points: 1000
    )
    var fight = Battle(
      party: [
        Fixtures.unit(
          "A",
          layers: [armor, hide],
          passives: [.lastStand]
        ),
      ],
      foes: [Fixtures.unit("B")],
      places: Fixtures.together(2),
      commander: .party
    )
    fight.units[0].layers = [0, 0]
    XCTAssertTrue(fight.units[0].isExposed)
    try fight.command(.restore(0))
    XCTAssertEqual(
      fight.units[0].layers, [0, 250]
    )
    XCTAssertFalse(fight.units[0].isExposed)
    // More worn, A loses the tie: B hits.
    XCTAssertEqual(fight.next, 1)
    try fight.act(0, on: 0)
    XCTAssertLessThan(
      fight.units[0].layers[1], 250
    )
    XCTAssertTrue(fight.units[0].isUp)
  }

  /// What a restore doesn't use on the
  /// outer layer goes to the next worn
  /// one in (0.0.76's notes): of Shell's
  /// quarter, 25, 5 make it whole and 20
  /// go to Core. The forecast shows
  /// both; a ward, or a restore that
  /// can't be given, shows none.
  func testRestoreCarriesOver() throws {
    var fight = battle()
    let layers = ["Shell", "Core"].map {
      Layer(
        $0, material: .flesh, points: 100
      )
    }
    fight.units[0] = BattleUnit(
      id: 0,
      side: .party,
      unit: Fixtures.unit(
        "A", layers: layers
      ),
      place: fight.units[0].place
    )
    XCTAssertNil(fight.forecast(.restore(0)))
    XCTAssertNil(fight.forecast(.ward(0)))
    fight.units[0].layers = [95, 40]
    let gains = fight.forecast(.restore(0))?
      .gains
    XCTAssertEqual(
      gains?.map(\.gained), [5, 20]
    )
    XCTAssertEqual(
      gains?.map(\.now), [100, 60]
    )
    try fight.command(.restore(0))
    XCTAssertEqual(
      fight.units[0].layers, [100, 60]
    )
    XCTAssertEqual(
      Fixtures.lines(fight).suffix(2),
      [
        "  A's Shell +5 (100)",
        "  A's Core +20 (60)",
      ]
    )
  }

  /// A ward soaks the next three hits whole,
  /// once a unit a battle; the forecast
  /// shows no loss.
  func testWards() throws {
    var fight = battle()
    try fight.command(.ward(0))
    XCTAssertEqual(fight.units[0].wards, 3)
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  A is warded (3 hits)"
    )
    try fight.act(Turn())
    let strike = try fight.forecast(0, on: 0)
      .strike
    XCTAssertEqual(strike?.losses, [])
    try fight.act(0, on: 0)
    XCTAssertEqual(fight.units[0].wards, 2)
    XCTAssertEqual(
      fight.units[0].layers, [1000]
    )
    XCTAssertEqual(
      Fixtures.lines(fight).last,
      "  A's ward holds (2 left)"
    )
    while !fight.commanderUp {
      try fight.act(Turn())
    }
    XCTAssertFalse(
      fight.canCommand(.ward(0))
    )
    XCTAssertFalse(
      fight.canCommand(.ward(1))
    )
  }

  /// The plain order restores the more
  /// worn of two allies.
  func testRestoresTheMostWorn() {
    var fight = Battle(
      party: [
        Fixtures.unit("A"),
        Fixtures.unit("C"),
      ],
      foes: [Fixtures.unit("B")],
      places: Fixtures.together(3),
      commander: .party
    )
    fight.units[0].layers = [800]
    fight.units[1].layers = [300]
    XCTAssertEqual(
      fight.plainOrder, .restore(1)
    )
  }

  /// Played plainly, the commander takes
  /// its turns too.
  func testPlaysPlainly() {
    var fight = battle()
    fight.playPlainly(turns: 3)
    XCTAssertEqual(
      Fixtures.lines(fight).first,
      "[100] Commander"
    )
  }

  /// No commander: never its turn.
  func testNone() {
    var fight = Battle(
      party: [Fixtures.unit("A")],
      foes: [Fixtures.unit("B")],
      places: Fixtures.together(2)
    )
    XCTAssertFalse(fight.commanderUp)
    XCTAssertNil(
      fight.commanderSlot(in: fight.queue)
    )
    Fixtures.expect(.notCommanding) {
      try fight.command(.pass)
    }
  }
}
