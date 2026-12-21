/// How hard a hit lands, before layers.
extension Battle {
  /// What `ability` by unit `actor` deals
  /// before any layer: by its power and
  /// the round's intensity, a ranged
  /// hit more with a steady aim if the
  /// unit hasn't moved this turn.
  func damage(
    _ ability: Ability,
    from actor: Int
  ) -> Int {
    let unit = units[actor]
    let base = Rules.damage(
      ability,
      intensity: Rules.intensity(at: tick)
    ) * unit.might / 100
    guard case .ranged = ability.reach,
      unit.moving == 0
    else { return base }
    return base * (100 + unit.unit.steadyAim)
      / 100
  }
}
