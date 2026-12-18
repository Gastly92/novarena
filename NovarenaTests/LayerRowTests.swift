@testable import Novarena
import RuleSteward
import XCTest

/// A unit's layers as bars (D3): what the
/// planned strike or heal would do to
/// each; a foe's layers not seen yet
/// don't show at all.
@MainActor
final class LayerRowTests: XCTestCase {
  /// The party sees its own pools but
  /// movement; none of a foe's (0.0.55's
  /// notes: they aren't known).
  func testPoolsShown() {
    let battle = Fight().battle
    let gerald = battle.units[0]
    let pools = gerald.unit.pools
    XCTAssertEqual(
      gerald.shownPools,
      pools.indices.filter {
        pools[$0].kind != .movement
      }
    )
    XCTAssertFalse(gerald.shownPools.isEmpty)
    XCTAssertEqual(
      battle.units[2].shownPools, []
    )
  }

  /// Gerald's Holy Blade then Hilt of
  /// Dawn would knock Ashka out: her hide
  /// goes, all of what's left blinking.
  func testFinishing() throws {
    let fight = Fight(stage: .finishing)
    let strike = try XCTUnwrap(
      fight.projection(on: 2)
    )
    XCTAssertTrue(strike.knocksOut)
    let ashka = fight.battle.units[2]
    XCTAssertEqual(
      ashka.outcome(of: strike),
      "Knocked out"
    )
    let rows = ashka.rows(with: strike)
    let left = ashka.layers[0]
    let bar = LayerBar(
      index: 0,
      whole: ashka.unit.layers[0].points,
      left: left,
      after: 0
    )
    XCTAssertEqual(rows, [bar])
    XCTAssertTrue(bar.breaks)
    XCTAssertEqual(bar.kept, 0)
    XCTAssertFalse(bar.mends)
    XCTAssertGreaterThan(bar.change, 0)
    XCTAssertEqual(fight.picked?.id, 2)
  }

  /// Only the unit the strike lands on
  /// shows it; none on an ally for an
  /// attack, out of reach, or with no
  /// skill picked.
  func testOnlyWhereItLands() throws {
    let fight = Fight(stage: .finishing)
    let strike = try XCTUnwrap(
      fight.projection(on: 2)
    )
    let kestrel = fight.battle.units[3]
    XCTAssertEqual(
      kestrel.rows(with: strike),
      kestrel.rows()
    )
    XCTAssertNil(fight.projection(on: 0))
    XCTAssertNil(fight.projection(on: 3))
    XCTAssertNil(Fight().projection(on: 2))
  }

  /// Maren's Grace on Gerald's plate:
  /// 841 to 1141, the mended part
  /// blinking green; his body untouched.
  func testHeal() throws {
    let fight = Fight(stage: .healing)
    let strike = try XCTUnwrap(
      fight.projection(on: 0)
    )
    let rows = fight.battle.units[0]
      .rows(with: strike)
    XCTAssertEqual(rows, [
      LayerBar(
        index: 0,
        whole: 2860,
        left: 841,
        after: 1141
      ),
      LayerBar(
        index: 1,
        whole: 2310,
        left: 2310,
        after: nil
      ),
    ])
    let plate = LayerBar(
      index: 0,
      whole: 2860,
      left: 841,
      after: 1141
    )
    XCTAssertTrue(plate.mends)
    XCTAssertFalse(plate.breaks)
    XCTAssertEqual(
      plate.change, 300.0 / 2860
    )
  }

  /// At the start, Kestrel-9 shows only
  /// its outer layer, nothing for the
  /// other two (0.0.54's feedback).
  /// Wren's Shadowstep Cut lands on the
  /// one under it, which stays out of
  /// sight: the hit is said, not where.
  func testUnder() throws {
    let spot = Point(x: 600, y: 400)
    let battle = Battle(
      party: [.wren],
      foes: [.kestrel],
      places: [spot, spot]
    )
    let kestrel = battle.units[1]
    let whole = kestrel.unit.layers
      .map(\.points)
    let outer = LayerBar(
      index: 0,
      whole: whole[0],
      left: whole[0],
      after: nil
    )
    XCTAssertEqual(kestrel.rows(), [outer])
    XCTAssertFalse(kestrel.shows(1))
    let strike = try XCTUnwrap(
      battle.forecast(0, on: 1).strike
    )
    let loss = try XCTUnwrap(
      strike.losses.first
    )
    XCTAssertEqual(loss.layer, 1)
    XCTAssertEqual(
      kestrel.rows(with: strike), [outer]
    )
    XCTAssertEqual(
      try battle.forecast(0, on: 1)
        .lines(for: 1, in: battle),
      ["Lands a hit"]
    )
    XCTAssertTrue(
      kestrel.landsUnseen(strike)
    )
    XCTAssertFalse(kestrel.landsUnseen(nil))
    XCTAssertFalse(
      battle.units[0].landsUnseen(strike)
    )
    let top = try XCTUnwrap(
      battle.forecast(1, on: 1).strike
    )
    XCTAssertFalse(kestrel.landsUnseen(top))
    XCTAssertEqual(
      kestrel.outcome(of: strike),
      "Lands a hit"
    )
    XCTAssertNil(kestrel.outcome(of: top))
    XCTAssertNil(kestrel.outcome(of: nil))
  }

  /// A unit with Last stand whose last
  /// layer would break is only exposed.
  func testExposed() throws {
    let hide = Layer(
      "Hide", material: .flesh, points: 10
    )
    let rat = RuleSteward.Unit(
      "Rat",
      kind: "test",
      stats: Stats(speed: 50),
      layers: [hide],
      expertise: [:],
      abilities: [],
      passives: [.lastStand]
    )
    let spot = Point(x: 600, y: 400)
    let battle = Battle(
      party: [.gerald],
      foes: [rat],
      places: [spot, spot]
    )
    let strike = try XCTUnwrap(
      battle.forecast(0, on: 1).strike
    )
    XCTAssertEqual(
      battle.units[1].outcome(of: strike),
      "Exposed"
    )
  }

  /// The log keeps the layer out of sight
  /// too: once Wren's Shadowstep Cut
  /// lands, it says only that Kestrel-9
  /// is hit.
  func testHiddenInLog() {
    let spot = Point(x: 600, y: 400)
    let fight = Fight(
      Battle(
        party: [.wren],
        foes: [.kestrel],
        places: [spot, spot]
      ),
      settings: .manual
    )
    XCTAssertEqual(fight.actor?.id, 0)
    fight.choose(0)
    fight.target(1)
    fight.use()
    XCTAssertTrue(
      fight.latest.contains(
        "Kestrel-9 is hit"
      ),
      "\(fight.latest)"
    )
  }

  /// A mend on a foe's layer not seen
  /// yet isn't named in the log either:
  /// Maren's Grace on the body Wren cut
  /// under her gambeson (Dot's review).
  func testHiddenMendInLog() throws {
    let spot = Point(x: 600, y: 400)
    var battle = Battle(
      party: [.wren],
      foes: [.maren],
      places: [spot, spot]
    )
    try battle.act(Turn(
      action: Action(0, on: 1)
    ))
    try battle.act(Turn(
      action: Action(2, on: 1)
    ))
    let fight = Fight(
      battle, settings: .manual
    )
    let lines = battle.log.map {
      fight.logged($0)
    }
    XCTAssertEqual(
      lines.filter {
        $0.contains("Body")
      },
      []
    )
    XCTAssertTrue(
      lines.contains("Maren is hit")
    )
    XCTAssertTrue(
      lines.contains("Maren is mended")
    )
    XCTAssertFalse(lines.contains {
      $0.contains("hidden")
    })
  }

  /// The party sees all its own layers.
  func testParty() {
    let battle = Battle(
      party: [.kestrel],
      foes: [.wren]
    )
    XCTAssertEqual(
      battle.units[0].rows().map(\.index),
      [0, 1, 2]
    )
  }
}
