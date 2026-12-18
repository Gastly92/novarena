@testable import ArenaArt
@testable import Novarena
import RuleSteward
import XCTest

/// The target picker, and asking before
/// leaving.
@MainActor
final class FightPickerTests: XCTestCase {
  /// Gerald's first turn: Oswin, Ashka,
  /// then Kestrel-9, nearest first, and
  /// Gerald himself last (from 0.0.47).
  /// Next and back step through them,
  /// round from either end; from none,
  /// back picks the last. The camera
  /// eases toward each (a pan by hand
  /// forgotten), and it's ringed gold;
  /// Gerald keeps the ring of the unit on
  /// turn.
  func testSteps() throws {
    let fight = Fight()
    XCTAssertEqual(
      fight.targets, [1, 2, 3, 0]
    )
    fight.step(-1)
    XCTAssertEqual(fight.picked?.id, 0)
    XCTAssertEqual(
      fight.drawing.tokens[0].mark, .turn
    )
    fight.step(1)
    XCTAssertEqual(fight.picked?.id, 1)
    fight.step(1)
    XCTAssertEqual(fight.picked?.id, 2)
    let ashka = fight.battle.units[2]
    XCTAssertNil(fight.panned)
    let glide = try XCTUnwrap(
      fight.motion.shots.last
    )
    XCTAssertEqual(glide.target, ashka.place)
    XCTAssertTrue(glide.glides)
    XCTAssertFalse(glide.centres)
    XCTAssertEqual(
      fight.drawing.tokens[2].mark, .picked
    )
    XCTAssertEqual(
      fight.drawing.tokens
        .filter(\.targeted).map(\.id),
      [2]
    )
    fight.step(-1)
    fight.step(-1)
    fight.step(-1)
    XCTAssertEqual(fight.picked?.id, 3)
  }

  /// The order holds while Gerald walks
  /// this turn, though Ashka is then
  /// nearer than Oswin.
  func testOrderHolds() {
    let fight = Fight()
    fight.moving = true
    fight.place(Point(x: 750, y: 200))
    fight.commit()
    XCTAssertEqual(
      fight.targets, [1, 2, 3, 0]
    )
  }

  /// Ashka picked first, then Holy Blade:
  /// it's aimed at her (from 0.0.42, no
  /// Use button came). Oswin picked, whom
  /// it can't hit, and no skill used yet
  /// this turn: nothing to aim at.
  func testSkillAimsAtThePicked() {
    let fight = Fight()
    fight.pick(2)
    fight.choose(0)
    XCTAssertEqual(
      fight.aimed, Action(0, on: 2)
    )
    let ally = Fight()
    ally.pick(1)
    ally.choose(0)
    XCTAssertNil(ally.aimed)
  }

  /// Maren, after Grace on Gerald,
  /// picks Ashka: the list names her, and
  /// her attacks preview against Ashka;
  /// Grace, which can't be used on
  /// a foe, against Gerald, named. Each
  /// chosen aims where it previewed
  /// (Dot's review: the list previewed
  /// the last target, the plan the one
  /// picked).
  func testPreviewsWhereItAims() {
    let fight = Fight(stage: .healing)
    fight.target(0)
    fight.use()
    fight.pick(2)
    XCTAssertEqual(fight.focus, 2)
    XCTAssertEqual(fight.target(for: 0), 2)
    XCTAssertEqual(fight.target(for: 2), 0)
    XCTAssertEqual(
      fight.skillPreview(0),
      fight.preview(of: 2, with: 0)
    )
    XCTAssertEqual(
      fight.skillPreview(2).first,
      "Against Gerald"
    )
    fight.choose(2)
    XCTAssertEqual(fight.aimed?.target, 0)
    XCTAssertTrue(
      fight.skillPreview(0).isEmpty
    )
    fight.choose(2)
    fight.choose(0)
    XCTAssertEqual(fight.aimed?.target, 2)
  }

  /// Maren hits Kestrel-9 with Sanctified
  /// Mace, then looks at Grace: it can't go
  /// on the foe she hit, so it previews
  /// against the most worn ally, Maren
  /// herself, named, and aims there, while
  /// Pillar of Light still looks at
  /// Kestrel-9 (from
  /// 0.0.44: it found no one).
  func testHealAfterAHit() {
    let fight = Fight(stage: .healing)
    fight.cancel()
    fight.choose(0)
    fight.aim(at: 3)
    fight.use()
    XCTAssertEqual(fight.lastTarget, 3)
    XCTAssertEqual(fight.target(for: 2), 1)
    XCTAssertEqual(
      fight.skillPreview(2).first,
      "Against Maren"
    )
    XCTAssertEqual(fight.target(for: 1), 3)
    fight.choose(2)
    XCTAssertEqual(fight.aimed?.target, 1)
  }

  /// Gerald, worn the most, stands across
  /// the arena; Maren, worn less, is on
  /// turn: Grace, with nobody picked,
  /// looks to her, whom it can reach, not
  /// to Gerald, whom it can't this turn
  /// (Dot's review). Picked, Gerald is
  /// kept.
  func testHealPrefersReach() {
    let battle = Battle(
      party: [.maren, .gerald, .isolde],
      foes: [.wren, .tamsin],
      places: [
        Point(x: 200, y: 400),
        Point(x: 1400, y: 700),
        Point(x: 300, y: 400),
        Point(x: 1300, y: 700),
        Point(x: 400, y: 400),
      ]
    )
    let fight = Fight(
      battle, settings: .manual
    )
    while fight.actor?.id != 0 {
      if fight.isFoesTurn {
        fight.skip()
      } else {
        fight.endTurn()
      }
    }
    let worn = fight.battle.units.map {
      $0.unit.layers.map(\.points)
        .reduce(0, +)
        - $0.layers.reduce(0, +)
    }
    XCTAssertGreaterThan(worn[1], worn[0])
    XCTAssertGreaterThan(worn[0], 0)
    XCTAssertTrue(
      fight.canAim(at: 1, with: 2)
    )
    XCTAssertEqual(fight.target(for: 2), 0)
    fight.pick(1)
    XCTAssertEqual(fight.target(for: 2), 1)
  }

  /// On a foe's turn, or once it's over,
  /// there's nothing to pick.
  func testOffTurn() {
    let foes = Fight(stage: .foes)
    XCTAssertFalse(foes.picks)
    XCTAssertTrue(foes.targets.isEmpty)
    foes.step(1)
    XCTAssertNil(foes.picked)
    XCTAssertFalse(Fight(stage: .end).picks)
  }

  /// With Holy Blade picked, picking Ashka
  /// aims it at her; picking Oswin, whom
  /// it can't hit, drops the plan: by the
  /// arrows, and by a tap (Dot's review:
  /// a tap left the plan on Ashka).
  func testAims() {
    let fight = Fight(stage: .aiming)
    fight.pick(2)
    XCTAssertEqual(
      fight.aimed, Action(0, on: 2)
    )
    fight.pick(1)
    XCTAssertNil(fight.aimed)
    XCTAssertEqual(fight.picked?.id, 1)
    let tapped = Fight(stage: .aiming)
    let units = tapped.battle.units
    tapped.tap(units[2].place)
    XCTAssertEqual(
      tapped.aimed, Action(0, on: 2)
    )
    tapped.tap(units[1].place)
    XCTAssertNil(tapped.aimed)
    XCTAssertEqual(tapped.picked?.id, 1)
    XCTAssertEqual(tapped.chosen, 0)
  }

  /// The picking stage: the nearest,
  /// Oswin, picked.
  func testPickingStage() {
    let fight = Fight(stage: .picking)
    XCTAssertEqual(fight.picked?.id, 1)
  }

  /// Leave asks first mid fight, not once
  /// it's over.
  func testAsksToLeave() {
    XCTAssertTrue(Fight().asksToLeave)
    XCTAssertFalse(
      Fight(stage: .end).asksToLeave
    )
  }
}
