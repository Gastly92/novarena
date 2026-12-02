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

  /// The Use button names the target, or
  /// "self" for the unit itself: Maren's
  /// Mend Wounds on Maren, once Wren (the
  /// quicker) has cut her; none without a
  /// plan.
  func testUseTitle() {
    let planned = Fight(stage: .planned)
    XCTAssertEqual(
      planned.useTitle,
      "Use Sword Cut on Ashka"
    )
    let battle = Battle(
      party: [.maren],
      foes: [.wren],
      places: [
        Point(x: 400, y: 400),
        Point(x: 700, y: 400),
      ]
    )
    let fight = Fight(
      battle,
      settings: .manual,
      pause: Fight.sleep
    )
    fight.play(1)
    XCTAssertNil(fight.useTitle)
    fight.choose(2)
    fight.target(0)
    XCTAssertEqual(
      fight.useTitle,
      "Use Mend Wounds on self"
    )
  }

  /// With a skill planned, the target's
  /// row says what it does: no focus. Once
  /// used, the skill list's focus is its
  /// target, and it says what each skill
  /// would do to it: Lunge as well as the
  /// picked Sword Cut. Walking toward a
  /// foe, that foe; with neither, none.
  func testSkillPreviews() {
    let fight = Fight(stage: .planned)
    XCTAssertNil(fight.focus)
    XCTAssertNil(fight.focusSays)
    let acted = Fight(stage: .acted)
    XCTAssertEqual(acted.focus, 2)
    XCTAssertEqual(
      acted.focusSays,
      """
      Previews against Ashka, your last \
      target
      """
    )
    let walking = Fight(stage: .approaching)
    XCTAssertEqual(walking.focus, 2)
    XCTAssertEqual(
      walking.focusSays,
      """
      Previews against Ashka, who you're \
      walking toward
      """
    )
    XCTAssertEqual(
      fight.preview(of: 2, with: 0),
      fight.preview(of: 2)
    )
    XCTAssertFalse(
      fight.preview(of: 2, with: 1).isEmpty
    )
    XCTAssertTrue(
      fight.preview(of: 2, with: nil).isEmpty
    )
    XCTAssertNil(Fight().focus)
  }

  /// Each passive says what it does.
  func testPassivesSay() {
    let lines = [
      Passive.bodyguard,
      .repairs(15),
      .steadyAim(10),
    ].map(\.says)
    XCTAssertEqual(lines, [
      """
      Bodyguard: takes the first hit each \
      round on an ally within 1 m
      """,
      """
      Repairs 15 of its most worn layer \
      each turn
      """,
      """
      Steady aim: ranged hits +10% when it \
      hasn't moved this turn
      """,
    ])
  }

  /// Under the arena: the foe step's
  /// lines, else the newest log line, not
  /// a turn's start (the commander's turn,
  /// after Gerald's start: nothing), else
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
    let ordering = Fight(stage: .ordering)
    XCTAssertTrue(ordering.subtitle.isEmpty)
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
