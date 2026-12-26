/// How hard a hit lands, before layers.
extension Battle {
  /// What `ability` by unit `actor` deals
  /// before any layer: by its power and
  /// the battle's intensity, a ranged
  /// hit more with a steady aim if the
  /// unit hasn't moved this turn.
  func damage(
    _ ability: Ability,
    from actor: Int
  ) -> Int {
    let unit = units[actor]
    return damage(
      ability,
      by: unit,
      moved: unit.moving > 0,
      at: tick
    )
  }

  /// The same for `unit` as it would
  /// stand at `time`, having `moved`
  /// this turn or not: for a mind
  /// weighing a turn it hasn't begun.
  func damage(
    _ ability: Ability,
    by unit: BattleUnit,
    moved: Bool,
    at time: Int
  ) -> Int {
    let base = Rules.damage(
      ability,
      intensity: intensity(at: time)
    ) * unit.might / 100
    guard case .ranged = ability.reach,
      !moved
    else { return base }
    return base * (100 + unit.unit.steadyAim)
      / 100
  }
}
