@testable import Novarena
import RuleSteward
import XCTest

/// A unit's layers as bars (D3): what the
/// planned strike or heal would do to
/// each, and a foe's layers not seen yet.
@MainActor
final class LayerRowTests: XCTestCase {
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
    XCTAssertEqual(rows, [.layer(bar)])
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
      .layer(LayerBar(
        index: 0,
        whole: 2860,
        left: 841,
        after: 1141
      )),
      .layer(LayerBar(
        index: 1,
        whole: 2310,
        left: 2310,
        after: nil
      )),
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
  /// its outer layer, the other two a
  /// count. Wren's Shadowstep Cut lands
  /// on the one under it, which stays
  /// hidden, the hit said in words
  /// (0.0.49's feedback).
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
    let outer = LayerRow.layer(LayerBar(
      index: 0,
      whole: whole[0],
      left: whole[0],
      after: nil
    ))
    XCTAssertEqual(
      kestrel.rows(), [outer, .unseen(2)]
    )
    let strike = try XCTUnwrap(
      battle.forecast(0, on: 1).strike
    )
    let loss = try XCTUnwrap(
      strike.losses.first
    )
    XCTAssertEqual(loss.layer, 1)
    XCTAssertEqual(
      kestrel.rows(with: strike),
      [outer, .unseen(2)]
    )
    XCTAssertEqual(
      try battle.forecast(0, on: 1)
        .lines(for: 1, in: battle),
      ["A hidden layer is hit"]
    )
    XCTAssertTrue(kestrel.hitsHidden(strike))
    XCTAssertFalse(kestrel.hitsHidden(nil))
    XCTAssertFalse(
      battle.units[0].hitsHidden(strike)
    )
    let top = try XCTUnwrap(
      battle.forecast(1, on: 1).strike
    )
    XCTAssertFalse(kestrel.hitsHidden(top))
    XCTAssertEqual(
      kestrel.outcome(of: strike),
      "Hits a hidden layer"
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

  /// The log keeps the layer hidden too:
  /// once Wren's Shadowstep Cut lands,
  /// it says a hidden layer was hit.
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
        "Kestrel-9's hidden layer is hit"
      ),
      "\(fight.latest)"
    )
  }

  /// A mend on a foe's layer still hidden
  /// keeps it hidden in the log too:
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
    XCTAssertEqual(
      lines.filter {
        $0.contains("hidden layer")
      },
      [
        "Maren's hidden layer is hit",
        "Maren's hidden layer is mended",
      ]
    )
  }

  /// The party sees all its own layers.
  func testParty() {
    let battle = Battle(
      party: [.kestrel],
      foes: [.wren]
    )
    let rows = battle.units[0].rows()
    XCTAssertEqual(rows.count, 3)
    XCTAssertFalse(rows.contains(
      .unseen(1)
    ))
  }

  /// Unseen layers in a row count as one
  /// run; one after a layer starts
  /// another.
  func testCountsUnseen() {
    let bar = LayerBar(
      index: 0,
      whole: 1,
      left: 1,
      after: nil
    )
    var rows: [LayerRow] = [.unseen(1)]
    rows.countUnseen()
    XCTAssertEqual(rows, [.unseen(2)])
    rows.append(.layer(bar))
    rows.countUnseen()
    XCTAssertEqual(rows, [
      .unseen(2), .layer(bar), .unseen(1),
    ])
  }
}
