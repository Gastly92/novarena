@testable import Novarena
import RuleSteward
import XCTest

/// Foes' turns a step at a time, and
/// planning at an edge.
@MainActor
final class FightStepsTests: XCTestCase {
  /// After Gerald waits, Ashka's turn plays
  /// a step at a time: it begins, she moves,
  /// throws a Brimstone Comet, and ends;
  /// skipping plays the rest to Oswin's
  /// turn. On the party's turn there's no
  /// step to take.
  func testFoesStepByStep() {
    let fight = Fight(stage: .foes)
    XCTAssertTrue(fight.isFoesTurn)
    XCTAssertEqual(
      fight.shown,
      ["Ashka moves to (867, 333)"]
    )
    XCTAssertTrue(fight.queueAfter.isEmpty)
    fight.advance()
    XCTAssertEqual(
      fight.shown.first,
      "Ashka: Brimstone Comet → Oswin"
    )
    // Her turn's end goes with Kestrel-9's
    // start.
    fight.advance()
    XCTAssertEqual(
      fight.shown,
      ["Kestrel-9's turn begins"]
    )
    fight.place(Point(x: 1050, y: 300))
    XCTAssertNil(fight.ghost)
    fight.skip()
    XCTAssertEqual(fight.actor?.id, 1)
    let count = fight.battle.log.count
    fight.advance()
    XCTAssertEqual(
      fight.battle.log.count, count
    )
  }

  /// Ending the party's turn shows the
  /// foe's turn beginning at once, in
  /// words.
  func testBeginsAsAStep() {
    let fight = Fight()
    fight.endTurn()
    let shown = fight.shown
    XCTAssertEqual(
      shown, ["Ashka's turn begins"]
    )
  }

  /// At the east edge of Gerald's range,
  /// a spot further right and down slides
  /// along it.
  func testEdge() throws {
    let edge = Fight(stage: .edge)
    edge.place(Point(x: 800, y: 260))
    let moved = try XCTUnwrap(edge.ghost)
    XCTAssertGreaterThan(moved.y, 200)
  }

  /// The log gives what's left of an
  /// ally's layer in percent once it's
  /// hit (from 0.0.47): Oswin's Tower
  /// Shield, broken by Ashka's comet, and
  /// Gerald's Plate after Kestrel-9's
  /// lance; a foe's stays as logged.
  func testLogsWhatAlliesHaveLeft() {
    let fight = Fight()
    fight.play(1)
    let lines = fight.latest
    XCTAssertTrue(lines.contains("""
      Oswin's Tower Shield -2250 (0), \
      0% left
      """))
    XCTAssertTrue(lines.contains {
      $0.hasPrefix("Gerald's Plate -")
        && $0.hasSuffix("% left")
    })
    XCTAssertFalse(lines.contains {
      $0.hasPrefix("Ashka's")
        && $0.hasSuffix("% left")
    })
  }

  /// Gerald against Gerald: only the
  /// party's Gerald's hits give what's
  /// left in percent, though the lines
  /// name the same unit and layer (Dot's
  /// review).
  func testLogsOnlyTheAllyOfTwins() {
    let fight = Fight(
      Battle(
        party: [.gerald],
        foes: [.gerald]
      ),
      settings: .manual
    )
    fight.play(4)
    let battle = fight.battle
    let hits = battle.log.compactMap {
      if case let .layer(hit, _, _, _) = $0 {
        battle.units[hit.id].side
      } else {
        nil
      }
    }
    let party = hits.filter { $0 == .party }
    XCTAssertFalse(party.isEmpty)
    XCTAssertGreaterThan(
      hits.count, party.count
    )
    let shown = fight.latest.filter {
      $0.hasSuffix("% left")
    }
    XCTAssertEqual(shown.count, party.count)
  }
}
