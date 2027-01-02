@testable import ArenaArt
@testable import Novarena
import RuleSteward
import XCTest

/// A played action said and framed, and
/// the numbers over units (0.0.80).
@MainActor
final class FightShowTests: XCTestCase {
  /// Rosie's comet on Oswin, aimed at a
  /// spot by him (0.0.95): said over
  /// the arena, the view first holding
  /// her and the spot; the hit and its
  /// number wait
  /// for that; then the view goes back
  /// to her. The next step says nothing.
  func testPlayedActionIsFramed() throws {
    let fight = Fight(stage: .foes)
    XCTAssertNil(fight.announced)
    let rosie = fight.battle.units[2].place
    let spots = fight.steps.compactMap {
      if case let .use(action) = $0 {
        action.spot
      } else {
        nil
      }
    }
    let oswin = try XCTUnwrap(spots.first)
    fight.advance()
    XCTAssertEqual(
      fight.announced,
      "Rosie uses Falling Star"
    )
    let shots = fight.motion.shots
    let framing = try XCTUnwrap(
      shots.first { $0.pair != nil }
    )
    XCTAssertEqual(framing.target, rosie)
    XCTAssertEqual(framing.pair, oswin)
    let hit = try XCTUnwrap(
      fight.motion.tracks[1]?.last
    )
    XCTAssertGreaterThanOrEqual(
      hit.began, framing.end
    )
    let back = try XCTUnwrap(shots.last)
    XCTAssertNil(back.beat)
    XCTAssertNil(back.pair)
    XCTAssertEqual(back.target, fight.centre)
    XCTAssertGreaterThan(
      back.began, hit.began
    )
    let pop = try XCTUnwrap(
      fight.motion.pops.first {
        $0.unit == 1
      }
    )
    XCTAssertLessThan(pop.amount, 0)
    XCTAssertGreaterThanOrEqual(
      pop.began, framing.end
    )
    fight.advance()
    XCTAssertNil(fight.announced)
  }

  /// The striking stage shows it, and
  /// starting again clears it.
  func testStrikingStage() {
    let fight = Fight(stage: .striking)
    XCTAssertNotNil(fight.announced)
    fight.restart()
    XCTAssertNil(fight.announced)
    XCTAssertTrue(fight.motion.pops.isEmpty)
  }

  /// The player's own action isn't said
  /// or framed: they just aimed it. Its
  /// number comes as the swing lands.
  func testOwnActionIsNot() throws {
    let fight = Fight(stage: .planned)
    fight.target(2)
    fight.use()
    XCTAssertNil(fight.announced)
    XCTAssertFalse(
      fight.motion.shots.contains {
        $0.pair != nil
      }
    )
    let hit = try XCTUnwrap(
      fight.motion.tracks[2]?.last {
        $0.clip == .recoil
      }
    )
    let pop = try XCTUnwrap(
      fight.motion.pops.first
    )
    XCTAssertEqual(pop.unit, 2)
    XCTAssertLessThan(pop.amount, 0)
    XCTAssertEqual(
      pop.began,
      hit.began + 31.0 / 60 / hit.pace,
      accuracy: 0.001
    )
  }

  /// A skill on no one else says only
  /// that it's used; one on a wall names
  /// the wall; a step that's no action
  /// says nothing.
  func testWhatItSays() {
    let fight = Fight(stage: .walled)
    let skills = fight.battle.units[0]
      .unit.abilities
    XCTAssertNil(fight.announce(.begin))
    XCTAssertEqual(
      fight.announce(.use(Action(0, on: 0))),
      "Gerald uses \(skills[0].name)"
    )
    let wall = fight.battle.target(wall: 0)
    let name = fight.battle.name(of: wall)
    XCTAssertEqual(
      fight.announce(
        .use(Action(2, on: wall))
      ),
      """
      Gerald targets \(name) \
      with \(skills[2].name)
      """
    )
  }

  /// Maren's Grace on Gerald: what it
  /// mends, over him.
  func testMendPops() throws {
    let fight = Fight(stage: .healing)
    fight.target(0)
    fight.use()
    let pop = try XCTUnwrap(
      fight.motion.pops.first
    )
    XCTAssertEqual(pop.unit, 0)
    XCTAssertGreaterThan(pop.amount, 0)
    XCTAssertTrue(pop.text.hasPrefix("+"))
  }

  /// A hit on a layer not seen yet shows
  /// no number for it, as the log gives
  /// none (Wren's Shadowstep Cut on
  /// Kestrel-9).
  func testHiddenLayerHasNoNumber() {
    let spot = Point(x: 600, y: 400)
    let fight = Fight(
      Battle(
        party: [.wren],
        foes: [.kestrel],
        places: [spot, spot]
      ),
      settings: .manual
    )
    fight.choose(0)
    fight.target(1)
    fight.use()
    var total = 0
    for event in fight.battle.log {
      if case let .layer(
        unit, _, took, _
      ) = event, unit.id == 1 {
        total += took
      }
    }
    let shown = fight.motion.pops
      .filter { $0.unit == 1 }
      .map(\.amount)
      .reduce(0, +)
    XCTAssertGreaterThan(total, 0)
    XCTAssertLessThan(-shown, total)
    XCTAssertFalse(
      fight.isHidden("no such layer", of: 1)
    )
  }
}
