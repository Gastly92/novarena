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
  /// there: a unit, its name and kind; a
  /// wall, its material and points; a
  /// patch of ground, what it does; plain
  /// ground, nothing. Nothing is planned.
  func testTapShows() {
    let fight = Fight()
    fight.tap(fight.battle.units[2].place)
    XCTAssertEqual(
      fight.note, "Ashka, fire demon"
    )
    XCTAssertNil(fight.ghost)
    XCTAssertTrue(fight.watched.isEmpty)
    fight.tap(Point(x: 750, y: 600))
    XCTAssertNil(fight.note)
    let walled = Fight(stage: .walled)
    walled.moving = false
    walled.tap(Point(x: 600, y: 200))
    XCTAssertEqual(
      walled.note,
      "Pillar: stone, 300 of 300 left"
    )
    let fen = Fight(stage: .fen)
    fen.moving = false
    fen.tap(Point(x: 750, y: 700))
    let vents = fen.note?
      .hasPrefix("Vents: Burns")
    XCTAssertTrue(vents ?? false)
  }

  /// A portrait picks its unit as a tap on
  /// it does: with the move open, a foe to
  /// walk toward.
  func testSelects() {
    let fight = Fight()
    fight.moving = true
    fight.select(2)
    XCTAssertEqual(fight.approached, 2)
  }

  /// With the move open, tapping a foe
  /// picks it to walk toward, up close
  /// (as far toward Ashka as Gerald's
  /// range goes); tapping an ally walks to
  /// just touch it (Oswin, 65 cm apart),
  /// and lets the foe go. A tap just beside
  /// a unit counts as on it.
  func testWalksToAUnit() {
    let fight = Fight()
    fight.moving = true
    fight.tap(fight.battle.units[2].place)
    XCTAssertEqual(fight.approached, 2)
    XCTAssertEqual(
      fight.ghost, Point(x: 750, y: 200)
    )
    fight.tap(Point(x: 400, y: 540))
    XCTAssertEqual(
      fight.ghost, Point(x: 400, y: 535)
    )
    XCTAssertNil(fight.approached)
  }

  /// Ashka picked: up close walks toward
  /// her as far as Gerald's range goes;
  /// in range has nowhere to go, as no
  /// skill of his gets her in reach this
  /// turn (its button greys). Once there,
  /// up close changes nothing (its button
  /// greys). With no foe picked, neither
  /// moves. Undo forgets the walk and the
  /// foe both (from 0.0.28: nothing could
  /// drop the foe), then has nothing left.
  func testApproaches() {
    let close = Fight(stage: .approaching)
    close.place(close.battle.units[0].place)
    XCTAssertNil(close.ghost)
    XCTAssertTrue(close.canUndo)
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
    XCTAssertNil(close.approached)
    XCTAssertFalse(close.canUndo)
    let ranged = Fight(stage: .approaching)
    XCTAssertNil(ranged.rangeSpot)
    let planned = ranged.ghost
    ranged.inRange()
    XCTAssertEqual(ranged.ghost, planned)
    let none = Fight()
    none.upClose()
    none.inRange()
    XCTAssertNil(none.ghost)
    XCTAssertNil(none.rangeSpot)
    XCTAssertNil(none.closeSpot)
    XCTAssertFalse(none.changes(to: nil))
  }

  /// Wren 5 m from Gerald, him picked: in
  /// range goes to the edge of her
  /// dagger's reach (3 m), and she can
  /// throw it from there.
  func testInRange() throws {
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
    fight.moving = true
    fight.tap(Point(x: 900, y: 400))
    let edge = try XCTUnwrap(fight.rangeSpot)
    fight.inRange()
    XCTAssertEqual(fight.ghost, edge)
    fight.choose(1)
    XCTAssertTrue(fight.inReach(1))
  }

  /// On the commander's turn, tapping a
  /// foe with the move open picks nothing
  /// to walk toward. Once the battle is
  /// over, picking a unit does nothing.
  func testNoApproachCommanding() {
    let over = Fight(stage: .end)
    over.moving = true
    over.select(0)
    XCTAssertNil(over.approached)
    XCTAssertNil(over.note)
    // Ashka's turn: picking Kestrel-9
    // walks toward nobody.
    let foes = Fight(stage: .foes)
    foes.moving = true
    foes.select(3)
    XCTAssertNil(foes.approached)
    let fight = Fight(stage: .commanding)
    fight.moving = true
    let foe = fight.units(.foes)[0]
    fight.tap(foe.place)
    XCTAssertNil(fight.approached)
  }

  /// With Sword Cut picked and the move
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
