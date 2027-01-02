/// More hand-made units: a cleric, an
/// archer, a golem and an ice mage (who
/// counters spells cast near her), tuned
/// with the first four (see
/// `BalanceTests`).
public extension Unit {
  /// A war cleric: a padded gambeson (soaks
  /// blows, but burns) over a plain body; an
  /// expert's mace, a smite from afar that
  /// sears demons, and a prayer each turn
  /// that mends an ally (or herself): flesh
  /// fully, armor by half, machines not at
  /// all; or, in its place, lays a hex on
  /// a foe, who then takes a quarter more
  /// (0.0.91), or quickens an ally
  /// (0.0.93). Pillar of Light and prayer
  /// share her mana.
  static let maren = Unit(
    "Maren",
    kind: "war cleric",
    stats: Stats(speed: 95),
    layers: [
      Layer(
        "Gambeson",
        material: .cloth,
        points: 2600
      ),
      Layer(
        "Body",
        material: .flesh,
        points: 1290
      ),
    ],
    abilities: [
      Ability(
        "Sanctified Mace",
        power: 1000,
        kind: .crush,
        discipline: .maces,
        contentID: "maren.sanctified-mace"
      ),
      Ability(
        "Pillar of Light",
        power: 1400,
        kind: .radiant,
        discipline: .faith,
        contentID: "maren.pillar-of-light",
        costs: [.mana: 50],
        reach: .ranged(400),
        spell: true
      ),
      Ability(
        "Grace",
        power: 705,
        kind: .mend,
        discipline: .faith,
        contentID: "maren.grace",
        costs: [.mana: 30],
        bonus: Bonus("prayer"),
        reach: .ranged(400),
        strips: .newest,
        spell: true
      ),
      Ability(
        "Condemn",
        power: 0,
        kind: .hex,
        discipline: .faith,
        contentID: "maren.condemn",
        costs: [.mana: 30],
        bonus: Bonus("prayer"),
        reach: .ranged(400),
        grants: .condemned,
        spell: true
      ),
      Ability(
        "Fervor",
        power: 0,
        kind: .boon,
        discipline: .faith,
        contentID: "maren.fervor",
        costs: [.mana: 30],
        bonus: Bonus("prayer"),
        reach: .ranged(400),
        grants: .fervent,
        spell: true
      ),
    ],
    contentID: "maren",
    pools: [
      Pool(
        .movement,
        maximum: 300,
        measure: .step
      ),
      Pool(
        .mana,
        maximum: 100,
        refill: 15
      ),
    ],
    passives: [.lastStand]
  )

  /// A longbow archer: leather over a
  /// plain body, quick on her feet, a
  /// master of the bow who shoots from far
  /// off, with a knife up close, and a
  /// stance that sharpens both (0.0.74);
  /// and she dresses a wound, her own
  /// or an ally's beside her, which
  /// then mends over three turns
  /// (0.0.93).
  static let tamsin = Unit(
    "Tamsin",
    kind: "longbow archer",
    stats: Stats(speed: 105),
    layers: [
      Layer(
        "Leather",
        material: .leather,
        points: 2100
      ),
      Layer(
        "Body",
        material: .flesh,
        points: 2100
      ),
    ],
    abilities: [
      Ability(
        "Skyfall Arrow",
        power: 900,
        kind: .pierce,
        discipline: .bows,
        contentID: "tamsin.skyfall-arrow",
        reach: .ranged(700)
      ),
      Ability(
        "Quickblade",
        power: 650,
        kind: .slash,
        discipline: .blades,
        contentID: "tamsin.quickblade",
        angle: .sweep(30)
      ),
      Ability(
        "Hunter's Focus",
        power: 0,
        kind: .boon,
        discipline: .bows,
        contentID: "tamsin.hunters-focus",
        costs: [.stamina: 40],
        bonus: Bonus("focus"),
        grants: .focused
      ),
      Ability(
        "Field Dressing",
        power: 0,
        kind: .boon,
        discipline: .bows,
        contentID: "tamsin.field-dressing",
        costs: [.stamina: 30],
        bonus: Bonus("dressing"),
        grants: .bandaged
      ),
    ],
    contentID: "tamsin",
    pools: [
      Pool(
        .movement,
        maximum: 350,
        measure: .step
      ),
      Pool(
        .stamina,
        maximum: 80,
        refill: 10
      ),
    ],
    passives: [.steadyAim(25)]
  )

  /// A stone golem: slow and big, a thick
  /// shell of rock over a stone core that
  /// shrugs off arrows, blades, fire and
  /// lightning but cracks under blows; it
  /// slams, or hurls a rock.
  static let gorrum = Unit(
    "Gorrum",
    kind: "stone golem",
    stats: Stats(speed: 75),
    layers: [
      Layer(
        "Stone Shell",
        material: .stone,
        points: 5100
      ),
      Layer(
        "Core",
        material: .stone,
        points: 2000
      ),
    ],
    abilities: [
      Ability(
        "Earthshaker",
        power: 1385,
        kind: .crush,
        discipline: .unarmed,
        contentID: "gorrum.earthshaker",
        costs: [.stamina: 25],
        weight: .heavy,
        inflicts: .stunned,
        splash: Splash(
          radius: 100, percent: 50
        )
      ),
      Ability(
        "Boulder Toss",
        power: 1150,
        kind: .crush,
        discipline: .unarmed,
        contentID: "gorrum.boulder-toss",
        costs: [.stamina: 50],
        reach: .ranged(300)
      ),
    ],
    contentID: "gorrum",
    size: .large,
    pools: [
      Pool(
        .movement,
        maximum: 200,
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

  /// An ice mage: robes over a plain body,
  /// a master of frost. A frost bolt each
  /// turn, a heavy ice lance when her mana
  /// allows, and one cantrip a turn on top
  /// (an ice shard from afar, or a chill
  /// touch up close), sharing one bonus;
  /// and a breath of frost, a cone on
  /// every foe before her (0.0.96).
  static let isolde = Unit(
    "Isolde",
    kind: "ice mage",
    stats: Stats(speed: 95),
    layers: [
      Layer(
        "Robes",
        material: .cloth,
        points: 1320
      ),
      Layer(
        "Body",
        material: .flesh,
        points: 1790
      ),
    ],
    abilities: [
      Ability(
        "Frost Bolt",
        power: 900,
        kind: .freeze,
        discipline: .frost,
        contentID: "isolde.frost-bolt",
        reach: .ranged(450),
        spell: true
      ),
      Ability(
        "Glacier Spear",
        power: 1634,
        kind: .freeze,
        discipline: .frost,
        contentID: "isolde.glacier-spear",
        costs: [.mana: 50],
        weight: .heavy,
        reach: .ranged(500),
        inflicts: .chilled,
        drain: Drain(.stamina, 25),
        spell: true
      ),
      Ability(
        "Ice Shard",
        power: 405,
        kind: .freeze,
        discipline: .frost,
        contentID: "isolde.ice-shard",
        bonus: Bonus("cantrip"),
        reach: .ranged(350),
        strips: .newest,
        spell: true
      ),
      Ability(
        "Chill Touch",
        power: 500,
        kind: .freeze,
        discipline: .frost,
        contentID: "isolde.chill-touch",
        bonus: Bonus("cantrip")
      ),
      Ability(
        "Frost Breath",
        power: 840,
        kind: .freeze,
        discipline: .frost,
        contentID: "isolde.frost-breath",
        costs: [.mana: 30],
        reach: .ranged(250),
        aim: .cone(spread: 50),
        spell: true
      ),
    ],
    contentID: "isolde",
    pools: [
      Pool(
        .movement,
        maximum: 300,
        measure: .step
      ),
      Pool(
        .mana,
        maximum: 100,
        refill: 15
      ),
    ],
    reactions: [.counterspell]
  )
}
