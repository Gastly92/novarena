@testable import Novarena
import RuleSteward
import XCTest

/// What the battle screen makes clear (from
/// 0.0.25): a cancelled aim forgets its
/// walk, the commander's restore, a foe's
/// first turn.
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
  /// Ashka than the edge of Holy Blade's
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
  /// Grace on Maren, once Gerald (the
  /// quicker) has struck her; none
  /// without a plan.
  func testUseTitle() {
    let planned = Fight(stage: .planned)
    XCTAssertEqual(
      planned.useTitle,
      "Use Holy Blade on Ashka"
    )
    let battle = Battle(
      party: [.maren],
      foes: [.gerald],
      places: [
        Point(x: 400, y: 400),
        Point(x: 700, y: 400),
      ]
    )
    let fight = Fight(
      battle,
      settings: .manual
    )
    fight.play(1)
    XCTAssertNil(fight.useTitle)
    fight.choose(2)
    fight.target(0)
    XCTAssertEqual(
      fight.useTitle,
      "Use Grace on self"
    )
  }

  /// With a skill planned, the target's row
  /// says what it does: no focus. Once used,
  /// the skill list's focus is its target,
  /// and it says what each skill would do to
  /// it: Judgement Thrust as well as the
  /// picked Holy Blade. Walking toward a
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
      Previews against Ashka, the unit \
      picked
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
      .lastStand,
      .stokes(2),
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
      """
      Last stand: with its body broken, \
      only exposed, not knocked out
      """,
      """
      Stoke: the battle's intensity +2 as \
      each of its turns ends
      """,
    ])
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
    XCTAssertTrue(fight.isPlayed)
    XCTAssertFalse(fight.shown.isEmpty)
  }
}
