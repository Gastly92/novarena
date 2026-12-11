/// A unit from the far future.
public extension Unit {
  /// An android: an alloy shell over a
  /// core, kept whole by a nano swarm that
  /// repairs its most worn layer every
  /// turn; a laser gun that needs a clear
  /// line to its target, and a robo hammer
  /// up close.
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
        points: 1050
      ),
    ],
    expertise: [.maces: 3, .guns: 4],
    abilities: [
      Ability(
        "Tectonic Hammer",
        power: 1000,
        kind: .crush,
        discipline: .maces
      ),
      Ability(
        "Photon Cannon",
        power: 900,
        kind: .burn,
        discipline: .guns,
        costs: [.charge: 40],
        reach: .ranged(450),
        measure: .step
      ),
    ],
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
