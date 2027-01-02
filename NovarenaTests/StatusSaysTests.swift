@testable import Novarena
import RuleSteward
import XCTest

/// What the screens say of statuses
/// (0.0.64).
@MainActor
final class StatusSaysTests: XCTestCase {
  /// A test unit in one layer, or two.
  private func unit(
    _ name: String,
    layer: Layer,
    under: Layer? = nil,
    speed: Int = 100,
    abilities: [Ability] = []
  ) -> RuleSteward.Unit {
    RuleSteward.Unit(
      name,
      kind: "test",
      stats: Stats(speed: speed),
      layers: [layer, under]
        .compactMap(\.self),
      abilities: abilities
    )
  }

  /// Quick A, with a blow that stuns,
  /// against B in skin and C in plate,
  /// all on one spot.
  private func battle() -> Battle {
    let skin = Layer(
      "Skin", material: .flesh, points: 1000
    )
    let plate = Layer(
      "Plate", material: .metal, points: 1000
    )
    let blow = Ability(
      "Blow",
      power: 100,
      kind: .crush,
      discipline: .unarmed,
      inflicts: .stunned
    )
    return Battle(
      party: [
        unit(
          "A",
          layer: skin,
          speed: 200,
          abilities: [blow]
        ),
      ],
      foes: [
        unit("B", layer: skin),
        unit("C", layer: plate),
      ],
      places: Array(
        repeating: Point(x: 600, y: 400),
        count: 3
      )
    )
  }

  /// What each effect does, in words.
  func testEffects() {
    XCTAssertEqual(
      Effect.tax(125).says(at: .full),
      "waits 25% longer"
    )
    XCTAssertEqual(
      Effect.hobble(50).says(at: .full),
      "moves 50% less"
    )
    XCTAssertEqual(
      Effect.harm(150, .burn).says(
        at: Intensity(rounds: 94, skills: 4)
      ),
      """
      takes 147 burn as each turn ends, \
      before layers
      """
    )
    XCTAssertEqual(
      Effect.stun(30).says(at: .full),
      "the next turn comes 30 ticks later"
    )
  }

  /// A skill's Info says how it's aimed,
  /// names its status, how long it
  /// lasts, what it does and what stops
  /// it; a
  /// status nothing stops has no such
  /// line.
  func testSkillInfo() {
    let comet = Unit.rosie.abilities[1]
    XCTAssertEqual(comet.effects, [
      """
      Aimed at a spot: hits every foe \
      within 0.75 m of it
      """,
      """
      Leaves Burning for 2 turns: takes 150 \
      burn as each turn ends, before layers
      """,
      """
      Stopped by ember, energy, metal, and \
      stone
      """,
    ])
    let flame = Ability(
      "Flame",
      power: 100,
      kind: .burn,
      discipline: .unarmed,
      splash: Splash(
        radius: 100, percent: 50
      )
    )
    XCTAssertTrue(flame.effects.contains(
      """
      Also hits foes within 1 m of the \
      target for 50%
      """
    ))
    let dazed = Status(
      "Dazed", effect: .tax(110), turns: 1
    )
    XCTAssertEqual(dazed.lines(at: .full), [
      """
      Leaves Dazed for 1 turn: waits 10% \
      longer
      """,
    ])
  }

  /// A strike's preview says its status
  /// lands, and for how long, or which
  /// layer stops it; once it has landed,
  /// the unit's row says what it does
  /// and the turns left.
  func testPreviewAndRow() throws {
    var battle = battle()
    XCTAssertEqual(
      try battle.forecast(0, on: 1)
        .lines(for: 1, in: battle),
      [
        "Skin −10%, 90% left",
        "Stunned for 1 turn",
      ]
    )
    XCTAssertEqual(
      try battle.forecast(0, on: 2)
        .lines(for: 2, in: battle),
      [
        "Plate −10%, 90% left",
        "Plate stops Stunned",
      ]
    )
    try battle.act(Turn(
      action: Action(0, on: 1)
    ))
    let struck = battle.units[1]
    XCTAssertEqual(
      struck.statuses.map {
        $0.says(
          at: battle.intensity, on: struck
        )
      },
      [
        """
        Stunned: the next turn comes 30 \
        ticks later (1 left)
        """,
      ]
    )
  }

  /// A foe's layer not seen yet keeps
  /// what it does to a status out of
  /// sight: the preview says only that
  /// the hit lands, and the log that the
  /// foe shrugs the status off, not the
  /// plate that stopped it (Dot's
  /// review).
  func testHiddenLayer() throws {
    let under = Ability(
      "Jab",
      power: 100,
      kind: .crush,
      discipline: .unarmed,
      depth: 1,
      inflicts: .stunned
    )
    let coat = Layer(
      "Coat", material: .cloth, points: 500
    )
    let plate = Layer(
      "Plate", material: .metal, points: 500
    )
    let spot = Point(x: 600, y: 400)
    var battle = Battle(
      party: [
        unit(
          "A",
          layer: coat,
          speed: 200,
          abilities: [under]
        ),
      ],
      foes: [
        unit("B", layer: coat, under: plate),
      ],
      places: [spot, spot]
    )
    XCTAssertEqual(
      try battle.forecast(0, on: 1)
        .lines(for: 1, in: battle),
      ["Lands a hit"]
    )
    try battle.act(Turn(
      action: Action(0, on: 1)
    ))
    let fight = Fight(
      battle, settings: .manual
    )
    let lines = battle.log.map {
      fight.logged($0)
    }
    XCTAssertEqual(lines.suffix(2), [
      "B is hit",
      "B shrugs off Stunned",
    ])
  }

  /// The status card shows Gerald, four
  /// turns in, shocked by Kestrel-9's
  /// lance.
  func testCard() throws {
    let card = try XCTUnwrap(
      Fight.Stage.card(.battleCardStatus)
    )
    let fight = Fight(stage: card.stage)
    let names = fight.battle.units[card.id]
      .statuses.map(\.status.name)
    XCTAssertEqual(card.id, 0)
    XCTAssertEqual(names, ["Shocked"])
  }
}
