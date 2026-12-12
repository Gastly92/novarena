@testable import Novarena
import RuleSteward
import XCTest

/// Taps on the arena, by what's selected.
@MainActor
final class FightTapsTests: XCTestCase {
  /// Zones on show the foes' (Ashka's and
  /// Kestrel-9's); tapping Ashka turns hers
  /// off, then on; tapping an ally not on
  /// turn turns its on too. Foes that
  /// haven't shown
  /// anything have none to draw.
  func testZonesByTap() throws {
    let fight = Fight(stage: .middle)
    fight.showsZones = true
    XCTAssertEqual(fight.watched, [2, 3])
    let ashka = fight.battle.units[2]
    fight.tap(ashka.place)
    XCTAssertEqual(fight.watched, [3])
    fight.tap(ashka.place)
    XCTAssertEqual(fight.watched, [2, 3])
    let ally = try XCTUnwrap(
      fight.standing(.party).first {
        $0.id != fight.actor?.id
      }
    )
    fight.tap(ally.place)
    XCTAssertTrue(
      fight.watched.contains(ally.id)
    )
    XCTAssertNil(fight.ghost)
    let start = Fight()
    start.showsZones = true
    XCTAssertTrue(start.zones.isEmpty)
  }

  /// With no skill picked, zones off and
  /// the move shut, tapping shows what's
  /// there: a unit is just picked (from
  /// 0.0.47: its card says it all); a
  /// wall, its material and points; a
  /// patch of ground, what it does; plain
  /// ground, nothing. Nothing is planned.
  func testTapShows() {
    let fight = Fight()
    fight.tap(fight.battle.units[2].place)
    XCTAssertNil(fight.note)
    XCTAssertEqual(fight.picked?.id, 2)
    XCTAssertNil(fight.ghost)
    XCTAssertTrue(fight.watched.isEmpty)
    fight.tap(Point(x: 750, y: 600))
    XCTAssertNil(fight.note)
    let walled = Fight(stage: .walled)
    walled.moving = false
    walled.tap(Point(x: 600, y: 200))
    XCTAssertEqual(
      walled.note,
      "Pillar: stone, 4,500 of 4,500 left"
    )
    let fen = Fight(stage: .fen)
    fen.moving = false
    fen.tap(Point(x: 750, y: 700))
    let vents = fen.note?
      .hasPrefix("Vents: Burns")
    XCTAssertTrue(vents ?? false)
  }

  /// A portrait picks its unit as a tap on
  /// it does: with the move open, walked
  /// toward.
  func testSelects() {
    let fight = Fight()
    fight.moving = true
    fight.select(2)
    XCTAssertEqual(fight.picked?.id, 2)
    XCTAssertNotNil(fight.ghost)
  }

  /// The unit picked, tapped again, is
  /// dropped, with the plan on it (from
  /// 0.0.48).
  func testSelectAgainUnpicks() {
    let fight = Fight(stage: .short)
    XCTAssertEqual(fight.picked?.id, 3)
    fight.select(3)
    XCTAssertNil(fight.picked)
    XCTAssertNil(fight.aimed)
  }

  /// A tap off any unit drops the unit
  /// picked, and the skill planned on it
  /// (from 0.0.40: nothing could clear a
  /// pick).
  func testTapOffUnpicks() {
    let fight = Fight(stage: .short)
    XCTAssertEqual(fight.picked?.id, 3)
    XCTAssertNotNil(fight.aimed)
    fight.tap(Point(x: 750, y: 600))
    XCTAssertNil(fight.picked)
    XCTAssertNil(fight.aimed)
    XCTAssertEqual(fight.chosen, 1)
  }

  /// With the move open, tapping a foe
  /// picks it and walks toward it, up
  /// close (as far toward Ashka as
  /// Gerald's range goes); tapping an ally
  /// does the same (just touching Oswin,
  /// 65 cm apart). A tap just beside a
  /// unit counts as on it.
  func testWalksToAUnit() {
    let fight = Fight()
    fight.moving = true
    fight.tap(fight.battle.units[2].place)
    XCTAssertEqual(fight.picked?.id, 2)
    XCTAssertEqual(
      fight.ghost, Point(x: 750, y: 200)
    )
    fight.tap(Point(x: 400, y: 540))
    XCTAssertEqual(
      fight.ghost, Point(x: 400, y: 535)
    )
    XCTAssertEqual(fight.picked?.id, 1)
  }

  /// Ashka picked: up close walks toward
  /// her as far as Gerald's range goes;
  /// no skill's reach has anywhere to go,
  /// as none of his gets her in reach this
  /// turn (their buttons grey). Once
  /// there, up close changes nothing (its
  /// button greys). With no unit picked,
  /// neither moves. Undo forgets the walk,
  /// not Ashka.
  func testApproaches() {
    let close = Fight(stage: .approaching)
    close.place(close.battle.units[0].place)
    XCTAssertNil(close.ghost)
    XCTAssertTrue(
      close.changes(to: close.closeSpot)
    )
    close.upClose()
    XCTAssertEqual(
      close.ghost, Point(x: 750, y: 200)
    )
    XCTAssertFalse(
      close.changes(to: close.closeSpot)
    )
    close.undo()
    XCTAssertNil(close.ghost)
    XCTAssertEqual(close.picked?.id, 2)
    let none = Fight()
    none.upClose()
    XCTAssertNil(none.ghost)
    XCTAssertNil(none.closeSpot)
    XCTAssertFalse(none.changes(to: nil))
  }

  /// On the commander's turn, tapping a
  /// foe with the move open walks toward
  /// nothing. Once the battle is over,
  /// picking a unit does nothing.
  func testNoApproachCommanding() {
    let over = Fight(stage: .end)
    over.moving = true
    over.select(0)
    XCTAssertNil(over.ghost)
    XCTAssertNil(over.note)
    // Ashka's turn: picking Kestrel-9
    // walks toward nobody.
    let foes = Fight(stage: .foes)
    foes.moving = true
    foes.select(3)
    XCTAssertNil(foes.ghost)
    XCTAssertNil(foes.closeSpot)
    let fight = Fight(stage: .commanding)
    fight.moving = true
    let foe = fight.units(.foes)[0]
    fight.tap(foe.place)
    XCTAssertNil(fight.ghost)
    XCTAssertNil(fight.closeSpot)
  }

  /// With Holy Blade picked and the move
  /// undone, tapping Ashka out of reach
  /// plans the move just into reach from
  /// where Gerald stands (the walk the
  /// plain choice takes), not to the edge
  /// of his range, and plans the strike.
  func testAimsJustIntoReach() {
    let fight = Fight(stage: .planned)
    fight.undo()
    let ashka = fight.battle.units[2]
    fight.tap(ashka.place)
    XCTAssertEqual(
      fight.ghost, Point(x: 792, y: 248)
    )
    XCTAssertTrue(fight.inReach(2))
    XCTAssertEqual(
      fight.aimed, Action(0, on: 2)
    )
    fight.use()
    XCTAssertTrue(fight.battle.hasActed)
  }

  /// A heal that reaches Gerald from where
  /// Maren stands, but not from a spot
  /// planned far off, drops the plan.
  func testAimFromWhereItStands() {
    let fight = Fight(stage: .healing)
    fight.place(Point(x: 450, y: 700))
    XCTAssertFalse(fight.inReach(0))
    fight.aim(at: 0)
    XCTAssertNil(fight.ghost)
    XCTAssertTrue(fight.inReach(0))
  }

  /// With Move on, a touch that moves
  /// drags the plan; one that doesn't is
  /// a tap once lifted. With Move off and
  /// no skill picked (a turn's start), a
  /// drag plans nothing; with a skill
  /// picked, it drags the plan.
  func testTouches() {
    let fight = Fight()
    XCTAssertFalse(fight.moving)
    XCTAssertFalse(fight.showsRange)
    fight.touch(
      Point(x: 420, y: 300),
      moved: true,
      lifted: false
    )
    XCTAssertNil(fight.ghost)
    fight.moving = true
    XCTAssertTrue(fight.showsRange)
    let spot = Point(x: 400, y: 300)
    fight.touch(
      spot, moved: false, lifted: false
    )
    XCTAssertNil(fight.ghost)
    fight.touch(
      spot, moved: false, lifted: true
    )
    XCTAssertEqual(fight.ghost, spot)
    let next = Point(x: 410, y: 300)
    fight.touch(
      next, moved: true, lifted: false
    )
    XCTAssertEqual(fight.ghost, next)
    let picked = Fight()
    picked.choose(0)
    XCTAssertTrue(picked.showsRange)
    picked.touch(
      next, moved: true, lifted: false
    )
    XCTAssertEqual(picked.ghost, next)
  }
}

/// Get in reach, on the planned skill.
extension FightTapsTests {
  /// Wren 5 m from Gerald, her dagger
  /// planned on him and the walk into
  /// reach undone: Get in reach walks
  /// back into it, then greys; with no
  /// plan, it's off.
  func testGetsInReach() {
    let battle = Battle(
      party: [.wren],
      foes: [.gerald],
      places: [
        Point(x: 400, y: 400),
        Point(x: 900, y: 400),
      ]
    )
    let fight = Fight(
      battle,
      settings: .manual
    )
    fight.choose(1)
    fight.select(1)
    let walk = fight.ghost
    XCTAssertTrue(fight.canUse)
    XCTAssertFalse(fight.canGetInReach)
    fight.undo()
    XCTAssertTrue(fight.canGetInReach)
    fight.getInReach()
    XCTAssertEqual(fight.ghost, walk)
    XCTAssertTrue(fight.canUse)
    let none = Fight()
    none.getInReach()
    XCTAssertNil(none.ghost)
    XCTAssertFalse(none.canGetInReach)
  }

  /// Wren's dagger planned from a spot in
  /// reach, then the spot dragged out of
  /// it: Get in reach walks back in, and
  /// Cancel puts the dragged spot back
  /// (Dot's review).
  func testCancelUndoesGetInReach() {
    let fight = wrenAndGerald(
      Point(x: 400, y: 400)
    )
    fight.place(Point(x: 750, y: 400))
    fight.choose(1)
    fight.select(1)
    XCTAssertEqual(fight.aimed?.target, 1)
    XCTAssertEqual(
      fight.ghost, Point(x: 750, y: 400)
    )
    XCTAssertTrue(fight.canUse)
    fight.place(Point(x: 400, y: 300))
    let dragged = fight.ghost
    XCTAssertFalse(fight.canUse)
    fight.getInReach()
    XCTAssertTrue(fight.canUse)
    fight.cancel()
    XCTAssertEqual(fight.ghost, dragged)
  }

  /// Wren just in her dagger's reach of
  /// Gerald where she stands, the plan a
  /// centimetre further off: Get in
  /// reach is on, though the walk back
  /// is under a step (Dot's review).
  func testGetsInReachByACentimetre()
    throws {
    // The farthest spot west of Gerald
    // the dagger has him in range from.
    let battle = wrenAndGerald(
      Point(x: 400, y: 400)
    ).battle
    let x = try XCTUnwrap(
      (400..<1000).first {
        battle.shortfall(
          1,
          from: Point(x: $0, y: 400),
          to: 1
        ) == 0
      }
    )
    let fight = wrenAndGerald(
      Point(x: x, y: 400)
    )
    fight.choose(1)
    fight.select(1)
    XCTAssertNil(fight.ghost)
    XCTAssertTrue(fight.canUse)
    fight.place(Point(x: x - 1, y: 400))
    XCTAssertNotNil(fight.ghost)
    XCTAssertFalse(fight.canUse)
    XCTAssertTrue(fight.canGetInReach)
    fight.getInReach()
    XCTAssertNil(fight.ghost)
    XCTAssertTrue(fight.canUse)
  }

  /// Wren at `place`, Gerald at 1000,
  /// 400 cm, ends turned by hand.
  private func wrenAndGerald(
    _ place: Point
  ) -> Fight {
    Fight(
      Battle(
        party: [.wren],
        foes: [.gerald],
        places: [
          place,
          Point(x: 1000, y: 400),
        ]
      ),
      settings: .manual
    )
  }

  /// Gerald's second turn, Holy Blade
  /// planned on Ashka, the walk undone:
  /// Get in reach gets there this turn.
  /// On his first, it can't: off.
  func testReaches() {
    let fight = Fight(stage: .reaching)
    XCTAssertNil(fight.ghost)
    XCTAssertFalse(fight.canUse)
    XCTAssertTrue(fight.canGetInReach)
    fight.getInReach()
    XCTAssertTrue(fight.canUse)
    let far = Fight(stage: .approaching)
    far.choose(0)
    XCTAssertEqual(far.aimed?.target, 2)
    XCTAssertFalse(far.canUse)
    XCTAssertFalse(far.canGetInReach)
  }
}
