@testable import Novarena
import RuleSteward
import XCTest

/// What the screens say of the effects
/// opened up in 0.0.93: a poison, a
/// haste, a mend over time, a lock, and
/// a status with more than one.
@MainActor
final class EffectSaysTests: XCTestCase {
  /// What each new effect does, in
  /// words.
  func testEffects() {
    XCTAssertEqual(
      [
        Effect.tax(80), .mend(200),
        .lock(.charge),
        .harm(100, .poison),
      ]
      .map { $0.says(at: .full) },
      [
        "waits 20% less",
        "mends 200 as each turn ends",
        "can't spend charge",
        """
        takes 100 poison as each turn ends, \
        before layers
        """,
      ]
    )
  }

  /// A skill's Info ends with each:
  /// Wren's poisoned dagger, Maren's
  /// Fervor, Tamsin's Field Dressing.
  func testInfo() {
    XCTAssertEqual(
      Unit.wren.abilities[1]
        .effectLines(at: .full)
        .suffix(2),
      [
        """
        Leaves Poisoned for 3 turns: takes \
        100 poison as each turn ends, \
        before layers
        """,
        """
        Stopped by ember, energy, metal, \
        stone, and wood
        """,
      ]
    )
    let ally = """
      An enchantment: for an ally or \
      itself
      """
    XCTAssertEqual(
      Unit.maren.abilities[4]
        .effectLines(at: .full)
        .suffix(2),
      [
        """
        Gives Fervent for 2 turns: waits \
        20% less
        """,
        ally,
      ]
    )
    XCTAssertEqual(
      Unit.tamsin.abilities[3]
        .effectLines(at: .full)
        .suffix(2),
      [
        """
        Gives Bandaged for 3 turns: mends \
        150 as each turn ends
        """,
        ally,
      ]
    )
  }

  /// Shocked says both its effects; on a
  /// unit's row, only what does
  /// something to it: Gerald, struck by
  /// Kestrel-9's Arc Lance, has no
  /// charge to lock.
  func testShocked() throws {
    let spot = Point(x: 600, y: 400)
    var battle = Battle(
      party: [.gerald],
      foes: [.kestrel],
      places: [spot, spot]
    )
    let both = """
      waits 25% longer and can't spend \
      charge
      """
    XCTAssertEqual(
      Status.shocked.does(at: .full), both
    )
    XCTAssertEqual(
      Status.shocked.does(
        at: .full, on: battle.units[1]
      ),
      both
    )
    try battle.act(Turn())
    try battle.act(Turn(
      action: Action(1, on: 0)
    ))
    let gerald = battle.units[0]
    XCTAssertEqual(
      gerald.statuses.map {
        $0.says(at: .full, on: gerald)
      },
      [
        """
        Shocked: waits 25% longer (2 left)
        """,
      ]
    )
  }
}
