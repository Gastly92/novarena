@testable import Novarena
import RuleSteward
import XCTest

/// Hexes (0.0.91): what the screens say
/// of a skill that lays one on a foe.
@MainActor
final class HexSaysTests: XCTestCase {
  /// Condemn's Info says what it lays,
  /// for how long, what that does, and
  /// what stops it.
  func testInfo() {
    XCTAssertEqual(
      Unit.maren.abilities[3].effects,
      [
        """
        Lays Condemned on a foe for 2 \
        turns: takes 25% more
        """,
        "A hex: a ward soaks it",
        "Stopped by energy",
      ]
    )
  }

  /// Maren, on turn, with Gorrum and
  /// Kestrel-9 in reach: Condemn
  /// previews the hex on Gorrum, the
  /// shield that stops it on Kestrel-9,
  /// and nothing on herself. Used,
  /// Gorrum's row says what it does.
  func testCondemn() {
    let fight = Fight(
      Battle(
        party: [.maren],
        foes: [.gorrum, .kestrel],
        places: [
          Point(x: 450, y: 400),
          Point(x: 700, y: 300),
          Point(x: 700, y: 500),
        ]
      ),
      settings: .manual
    )
    XCTAssertEqual(fight.actor?.id, 0)
    XCTAssertEqual(
      fight.preview(of: 1, with: 3),
      ["Condemned for 2 turns"]
    )
    XCTAssertEqual(
      fight.preview(of: 2, with: 3),
      ["Energy Shield stops Condemned"]
    )
    XCTAssertEqual(
      fight.preview(of: 0, with: 3), []
    )
    fight.take(.use(Action(3, on: 1)))
    let gorrum = fight.battle.units[1]
    XCTAssertEqual(
      gorrum.statuses.map {
        $0.says(at: .full, on: gorrum)
      },
      [
        """
        Condemned: takes 25% more (2 left)
        """,
      ]
    )
  }

  /// Gorrum, warded by the foes'
  /// commander: Condemn's preview says
  /// the ward soaks it, and how many
  /// hits the ward has left after (Dot's
  /// review: it said nothing, though
  /// Use spent the mana).
  func testWarded() throws {
    var battle = Battle(
      party: [.maren],
      foes: [.gorrum],
      places: [
        Point(x: 450, y: 400),
        Point(x: 700, y: 400),
      ],
      commander: .foes
    )
    try battle.command(.ward(1))
    let fight = Fight(
      battle, settings: .manual
    )
    XCTAssertEqual(fight.actor?.id, 0)
    let left = Battle.wardHits - 1
    XCTAssertEqual(
      fight.preview(of: 1, with: 3),
      ["Its ward soaks it (\(left) left)"]
    )
  }

  /// A hit a bodyguard takes on his
  /// ward names him, and the hits his
  /// ward has left (Dot's review: the
  /// ward's line came without him, as
  /// if it were the aimed unit's).
  /// Gerald strikes Rosie; Oswin,
  /// warded, steps in.
  func testWardedBodyguard() throws {
    var battle = Battle(
      party: [.gerald],
      foes: [.rosie, .oswin],
      places: [
        Point(x: 590, y: 400),
        Point(x: 500, y: 400),
        Point(x: 500, y: 500),
      ],
      commander: .foes
    )
    try battle.act(Turn())
    try battle.command(.ward(2))
    try battle.act(Turn())
    try battle.act(Turn())
    XCTAssertEqual(battle.next, 0)
    let fight = Fight(
      battle, settings: .manual
    )
    let left = Battle.wardHits - 1
    XCTAssertEqual(
      fight.preview(of: 1, with: 0),
      [
        "Oswin takes it instead",
        "Its ward soaks it (\(left) left)",
      ]
    )
  }
}
