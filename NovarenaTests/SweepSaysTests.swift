@testable import Novarena
import RuleSteward
import XCTest

/// Skills with no target (0.0.72): how
/// one is planned, and what the screens
/// say of it.
@MainActor
final class SweepSaysTests: XCTestCase {
  /// A hit on every foe within a metre,
  /// pushing each half a metre.
  private let slam = Ability(
    "Slam",
    power: 100,
    kind: .crush,
    discipline: .unarmed,
    reach: .melee(100),
    push: 50,
    aim: .around
  )

  /// A test unit in skin, walking up to
  /// `move`.
  private func unit(
    _ name: String,
    speed: Int = 100,
    move: Int = 300
  ) -> RuleSteward.Unit {
    RuleSteward.Unit(
      name,
      kind: "test",
      stats: Stats(speed: speed),
      layers: [
        Layer(
          "Skin",
          material: .flesh,
          points: 1000
        ),
      ],
      abilities: [slam],
      pools: [
        Pool(.movement, maximum: move),
      ]
    )
  }

  /// A (quick, at `spot`) against B and
  /// C, a metre or so from (300, 400),
  /// and D far off.
  private func fight(
    at spot: Point = Point(x: 300, y: 400),
    move: Int = 300
  ) -> Fight {
    Fight(
      Battle(
        party: [
          unit("A", speed: 200, move: move),
        ],
        foes: [
          unit("B"), unit("C"), unit("D"),
        ],
        places: [
          spot,
          Point(x: 400, y: 400),
          Point(x: 300, y: 520),
          Point(x: 800, y: 400),
        ]
      ),
      settings: .manual
    )
  }

  /// Its preview names each foe it would
  /// catch, against no one. Picked, it's
  /// planned at once, on the unit
  /// itself, and the Use button names
  /// only the skill.
  func testPlannedAsPicked() {
    let fight = fight()
    XCTAssertTrue(fight.sweeps(0))
    XCTAssertFalse(fight.sweeps(nil))
    XCTAssertFalse(fight.sweeps(1))
    let lines = fight.skillPreview(0)
    XCTAssertEqual(
      lines.first, "The blast catches B"
    )
    XCTAssertTrue(
      lines.contains("The blast catches C")
    )
    XCTAssertFalse(
      lines.contains("The blast catches D")
    )
    fight.choose(0)
    XCTAssertEqual(
      fight.aimed, Action(0, on: 0)
    )
    XCTAssertEqual(
      fight.useTitle, "Use Slam"
    )
    XCTAssertTrue(fight.canUse)
    XCTAssertEqual(
      fight.reachSays, "In reach"
    )
  }

  /// The foes it would catch are in
  /// reach and show what they'd lose;
  /// the one far off isn't and doesn't.
  /// Picking another unit keeps the
  /// plan: it's on no one.
  func testCaughtAreInReach() {
    let fight = fight()
    fight.choose(0)
    let reached = (0...3).map {
      fight.inReach($0)
    }
    XCTAssertEqual(
      reached, [true, true, true, false]
    )
    XCTAssertEqual(
      fight.projection(on: 0)?.losses, []
    )
    XCTAssertEqual(
      fight.projection(on: 1)?.hit, 1
    )
    XCTAssertEqual(
      fight.projection(on: 2)?.losses
        .isEmpty,
      false
    )
    XCTAssertNil(fight.projection(on: 3))
    fight.select(3)
    XCTAssertEqual(
      fight.aimed, Action(0, on: 0)
    )
    fight.pick(1)
    XCTAssertEqual(
      fight.aimed, Action(0, on: 0)
    )
  }

  /// With no foe in reach, picking it
  /// plans the walk that catches the
  /// nearest; with no walk left, it says
  /// it's out of reach.
  func testWalksIntoReach() {
    let far = Point(x: 300, y: 150)
    let walker = fight(at: far)
    walker.choose(0)
    XCTAssertNotNil(walker.ghost)
    XCTAssertTrue(walker.canUse)
    let stuck = fight(at: far, move: 0)
    stuck.choose(0)
    XCTAssertEqual(
      stuck.aimed, Action(0, on: 0)
    )
    XCTAssertFalse(stuck.canUse)
    XCTAssertEqual(
      stuck.reachSays, "Out of reach"
    )
    XCTAssertFalse(stuck.inReach(1))
  }

  /// Its Info says it has no target; a
  /// skill with one says nothing of it.
  func testInfoSaysNoTarget() {
    XCTAssertEqual(slam.aimLine, """
      No target: hits every foe in its \
      reach
      """)
    XCTAssertEqual(
      slam.effectLines.first, slam.aimLine
    )
    let hammer = RuleSteward.Unit.axiom
      .abilities[0]
    XCTAssertNil(hammer.aimLine)
  }
}
