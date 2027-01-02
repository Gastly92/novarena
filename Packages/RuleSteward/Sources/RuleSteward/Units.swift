/// The hand-made units so far, for trying
/// the rules out. Their numbers are tuned
/// so each fights each other about evenly
/// (see `BalanceTests`), and each skill's
/// power is its list price (`PriceTests`).
public extension Unit {
  /// A mouse knight: small and quick, in
  /// plate over a thin body; an expert
  /// with his sword, and quick enough to
  /// add a pommel strike to any turn.
  static let gerald = Unit(
    "Gerald",
    kind: "mouse knight",
    stats: Stats(speed: 105),
    layers: [
      Layer(
        "Plate",
        material: .metal,
        points: 2700
      ),
      Layer(
        "Body",
        material: .flesh,
        points: 2310
      ),
    ],
    abilities: [
      Ability(
        "Holy Blade",
        power: 1000,
        kind: .slash,
        discipline: .blades,
        contentID: "gerald.holy-blade",
        angle: .sweep(30)
      ),
      Ability(
        "Judgement Thrust",
        power: 1530,
        kind: .pierce,
        discipline: .blades,
        contentID: "gerald.judgement-thrust",
        costs: [.stamina: 40],
        weight: .heavy,
        preys: Prey(on: .hex, percent: 25)
      ),
      Ability(
        "Hilt of Dawn",
        power: 500,
        kind: .crush,
        discipline: .blades,
        contentID: "gerald.hilt-of-dawn",
        bonus: Bonus("pommel")
      ),
    ],
    contentID: "gerald",
    size: .small,
    pools: [
      Pool(
        .movement,
        maximum: 350,
        measure: .step
      ),
      Pool(
        .stamina,
        maximum: 100,
        refill: 25,
        rest: 25
      ),
    ],
  )

  /// A fire spirit whose Fireheart
  /// regrows and shrugs off fire.
  static let rosie = Unit(
    "Rosie",
    kind: "fire spirit",
    stats: Stats(speed: 90),
    layers: [
      Layer(
        "Fireheart",
        material: .ember,
        points: 4900,
        regrows: 250,
        matchups: [.burn: .immune]
      ),
    ],
    abilities: [
      Ability(
        "Molten Uppercut",
        power: 1000,
        kind: .slash,
        discipline: .unarmed,
        contentID: "ashka.hellclaw"
      ),
      Ability(
        "Falling Star",
        power: 1534,
        kind: .burn,
        discipline: .fire,
        contentID: "ashka.brimstone-comet",
        costs: [.mana: 40],
        weight: .heavy,
        reach: .ranged(500),
        measure: .cast,
        inflicts: .burning,
        splash: Splash(
          radius: 100, percent: 50
        ),
        spell: true
      ),
      Ability(
        "Fire Bob",
        power: 900,
        kind: .burn,
        discipline: .fire,
        contentID: "ashka.fire-bob",
        reach: .ranged(350),
        measure: .cast,
        spell: true
      ),
    ],
    contentID: "ashka",
    pools: [
      Pool(
        .movement,
        maximum: 300,
        measure: .stride
      ),
      Pool(
        .mana,
        maximum: 100,
        refill: 10
      ),
    ],
    passives: [.stokes(2)]
  )

  /// A shield bearer: a tower shield over
  /// mail; takes the first hit each round
  /// meant for an ally.
  static let oswin = Unit(
    "Oswin",
    kind: "shield bearer",
    stats: Stats(speed: 80),
    layers: [
      Layer(
        "Tower Shield",
        material: .wood,
        points: 2800
      ),
      Layer(
        "Mail",
        material: .metal,
        points: 2000
      ),
      Layer(
        "Body",
        material: .flesh,
        points: 1100
      ),
    ],
    abilities: [
      Ability(
        "Bulwark Rush",
        power: 800,
        kind: .crush,
        discipline: .shields,
        contentID: "oswin.bulwark-rush",
        weight: .light,
        push: 100
      ),
    ],
    contentID: "oswin",
    pools: [
      Pool(
        .movement,
        maximum: 300,
        measure: .step
      ),
      Pool(
        .stamina,
        maximum: 100,
        refill: 25,
        rest: 25
      ),
    ],
    passives: [.bodyguard, .lastStand]
  )

  /// A war mech: an energy shield that
  /// recharges after a turn unhit, even
  /// once broken, over metal plating.
  static let kestrel = Unit(
    "Kestrel-9",
    kind: "war mech",
    stats: Stats(speed: 82),
    layers: [
      Layer(
        "Energy Shield",
        material: .energy,
        points: 1500,
        recharge: 600
      ),
      Layer(
        "Plating",
        material: .metal,
        points: 1750
      ),
      Layer(
        "Frame",
        material: .metal,
        points: 1400
      ),
    ],
    abilities: [
      Ability(
        "Hydraulic Ram",
        power: 1000,
        kind: .crush,
        discipline: .unarmed,
        contentID: "kestrel.hydraulic-ram",
        push: 150
      ),
      Ability(
        "Arc Lance",
        power: 1060,
        kind: .shock,
        discipline: .lightning,
        contentID: "kestrel.arc-lance",
        costs: [.charge: 50],
        reach: .ranged(450),
        measure: .arc,
        inflicts: .shocked
      ),
    ],
    contentID: "kestrel",
    size: .large,
    pools: [
      Pool(
        .movement,
        maximum: 300,
        measure: .fuel
      ),
      Pool(
        .charge,
        maximum: 100,
        refill: 25
      ),
    ],
  )

  /// Every hand-made unit so far.
  static let all: [Unit] = [
    .gerald, .rosie, .oswin, .kestrel,
    .maren, .tamsin, .gorrum, .isolde,
    .wren, .axiom,
  ]
}
