@testable import Novarena
import RuleSteward
import XCTest

/// What the battle screen makes clear (from
/// 0.0.25): a cancelled aim forgets its
/// walk, the subtitle under the arena, the
/// commander's restore, a foe's first turn.
@MainActor
final class FightClarityTests: XCTestCase {
  /// Aiming out of reach plans the walk;
  /// cancelling forgets it too, back to no
  /// move planned. A move planned by hand
  /// stays.
  func testCancelForgetsTheWalk() {
    let fight = Fight(stage: .aiming)
    fight.aim(at: 2)
    XCTAssertNotNil(fight.ghost)
    fight.cancel()
    XCTAssertNil(fight.ghost)
    let planned = Fight(stage: .planned)
    let spot = planned.ghost
    planned.cancel()
    XCTAssertEqual(planned.ghost, spot)
  }

  /// With the plan already further from
  /// Ashka than the edge of Sword Cut's
  /// reach, backing away would bring it
  /// closer: it can't, and does nothing.
  func testBackAwayNeverCloser() {
    let fight = Fight(stage: .planned)
    let far = Point(x: 760, y: 230)
    fight.place(far)
    XCTAssertEqual(fight.ghost, far)
    XCTAssertFalse(fight.canBackAway)
    fight.backAway()
    XCTAssertEqual(fight.ghost, far)
  }

  /// Under the arena: the foe step's
  /// lines, else the newest log line, else
  /// nothing.
  func testSubtitle() {
    let foes = Fight(stage: .foes)
    XCTAssertFalse(foes.shown.isEmpty)
    XCTAssertEqual(foes.subtitle, foes.shown)
    let planned = Fight(stage: .planned)
    XCTAssertEqual(
      planned.subtitle,
      Array(planned.latest.prefix(1))
    )
    XCTAssertTrue(Fight().subtitle.isEmpty)
  }

  /// On the commander's turn, restoring
  /// worn Oswin would mend his outer
  /// layer; off its turn, nothing.
  func testRestoreSays() {
    let fight = Fight(stage: .commanding)
    XCTAssertNotNil(fight.restoreSays(1))
    XCTAssertNil(Fight().restoreSays(1))
  }

  /// Wren, quicker, against Oswin: her
  /// turn begins as the fight does, no
  /// Next to tap.
  func testFoeBeginsAtOnce() {
    let fight = Fight(
      party: [.oswin],
      foes: [.wren],
      settings: .manual
    )
    XCTAssertTrue(fight.isFoesTurn)
    XCTAssertFalse(fight.shown.isEmpty)
  }
}
