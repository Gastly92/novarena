@testable import Novarena
import RuleSteward
import XCTest

/// Statuses that help (0.0.74): what the
/// screens say of a skill that gives
/// one.
@MainActor
final class GrantSaysTests: XCTestCase {
  /// A skill's Info says what it gives,
  /// for how long, what that does and
  /// who it's for; a condition, left by
  /// a hit, has no such last line.
  func testInfo() {
    let stance = [
      """
      Gives Focused for 2 turns: hits 25% \
      harder
      """,
      """
      A stance: only for itself, one at a \
      time
      """,
    ]
    XCTAssertEqual(
      Status.focused.gives(at: .full), stance
    )
    XCTAssertEqual(
      Unit.tamsin.abilities[2].effects,
      stance
    )
    let shroud = Status.shrouded
      .gives(at: .full)
    XCTAssertEqual(shroud, [
      """
      Gives Shrouded for 2 turns: takes \
      25% less
      """,
      """
      An enchantment: for an ally or \
      itself
      """,
    ])
    XCTAssertNil(Status.shocked.kind.says)
  }

  /// Tamsin, on turn beside Axiom: her
  /// stance previews on herself, and
  /// says why not on an ally. Picked,
  /// it's planned on her; used, her row
  /// says what it does, and it can't be
  /// taken again.
  func testStance() {
    let fight = Fight(
      Battle(
        party: [.tamsin, .axiom],
        foes: [.gorrum]
      ),
      settings: .manual
    )
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertEqual(
      fight.preview(of: 0, with: 2),
      ["Focused for 2 turns"]
    )
    XCTAssertEqual(
      fight.preview(of: 1, with: 2),
      ["Only for itself"]
    )
    fight.choose(2)
    XCTAssertEqual(
      fight.aimed, Action(2, on: 0)
    )
    XCTAssertEqual(
      fight.useTitle,
      "Use Hunter's Focus on self"
    )
    fight.use()
    let tamsin = fight.battle.units[0]
    XCTAssertEqual(
      tamsin.statuses.map {
        $0.says(at: .full, on: tamsin)
      },
      ["Focused: hits 25% harder (2 left)"]
    )
    XCTAssertEqual(
      fight.preview(of: 0, with: 2),
      ["Already Focused"]
    )
  }

  /// The preview of a status a unit
  /// gives itself says the status, not
  /// what ending the turn where it
  /// stands would do (Dot's review):
  /// Tamsin on deadly vents, her shot
  /// still to take, previews Focused,
  /// not a knockout.
  func testPreviewIsTheSkillAlone() {
    let vents = Ground(
      x: 400,
      y: 350,
      width: 100,
      height: 100,
      name: "Vents",
      footing: .burning(50_000)
    )
    let fight = Fight(
      Battle(
        party: [.tamsin],
        foes: [.gorrum],
        arena: Arena(
          width: 1500,
          height: 800,
          grounds: [vents]
        ),
        places: [
          Point(x: 450, y: 400),
          Point(x: 1000, y: 400),
        ]
      ),
      settings: .manual
    )
    XCTAssertFalse(fight.battle.hasActed)
    XCTAssertEqual(
      fight.preview(of: 0, with: 2),
      ["Focused for 2 turns"]
    )
  }
}
