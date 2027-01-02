/// A unit from the far future.
public extension Unit {
  /// An android: an alloy shell over a
  /// core, kept whole by a nano swarm that
  /// repairs its most worn layer every
  /// turn; a laser gun that fires a line
  /// through every foe in its way, up to
  /// the first wall (0.0.96), a robo
  /// hammer up
  /// close, a slam that lands on every
  /// foe round it (0.0.72), and a shroud
  /// of its swarm for an ally or itself
  /// (0.0.74; at 25 charge it kept it up
  /// always and won 88% one on one).
  static let axiom = Unit(
    "Axiom",
    kind: "android",
    stats: Stats(speed: 90),
    layers: [
      Layer(
        "Alloy Shell",
        material: .metal,
        points: 1950
      ),
      Layer(
        "Core",
        material: .metal,
        points: 1850
      ),
    ],
    abilities: [
      Ability(
        "Tectonic Hammer",
        power: 1000,
        kind: .crush,
        discipline: .maces,
        contentID: "axiom.tectonic-hammer"
      ),
      Ability(
        "Photon Cannon",
        power: 1100,
        kind: .burn,
        discipline: .guns,
        contentID: "axiom.photon-cannon",
        costs: [.charge: 40],
        reach: .ranged(450),
        aim: .line(width: 60)
      ),
      Ability(
        "Seismic Slam",
        power: 850,
        kind: .crush,
        discipline: .maces,
        contentID: "axiom.seismic-slam",
        costs: [.charge: 50],
        reach: .melee(150),
        push: 100,
        aim: .around
      ),
      Ability(
        "Nano Shroud",
        power: 0,
        kind: .boon,
        discipline: .machines,
        contentID: "axiom.nano-shroud",
        costs: [.charge: 40],
        bonus: Bonus("swarm"),
        reach: .ranged(300),
        grants: .shrouded
      ),
    ],
    contentID: "axiom",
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
    passives: [.repairs(220)]
  )
}
