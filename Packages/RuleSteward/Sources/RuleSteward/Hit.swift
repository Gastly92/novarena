/// A hit on a unit: who takes it, and
/// what lands.
extension Battle {
  /// The ally who takes this hit for
  /// `target`, if one can this round and
  /// stands within `guardRange` of it.
  private func guardian(
    for target: BattleUnit
  ) -> Int? {
    let round = tick / 100
    return units.first {
      $0.isUp && $0.side == target.side
        && $0.id != target.id
        && $0.unit.passives
          .contains(.bodyguard)
        && $0.reacted != round
        && near(
          $0, target, within: Self.guardRange
        )
    }?.id
  }

  /// Resolves `ability` from `actor` on
  /// `aimed`, or on its bodyguard.
  mutating func hit(
    _ aimed: BattleUnit,
    with ability: Ability,
    from actor: Int
  ) {
    var target = aimed.id
    if let guardian = guardian(for: aimed) {
      units[guardian].guarded = tick / 100
      units[guardian].reacted = tick / 100
      log.append(.guards(
        units[guardian].unit.name,
        ally: aimed.unit.name
      ))
      target = guardian
    }
    land(ability, on: target, from: actor)
  }

  /// `ability` from `actor` lands on unit
  /// `target`, unless it dodges: the
  /// hit, more off its front and on a
  /// status it preys on, then its
  /// splash (unless left out), push,
  /// drain and strip.
  mutating func land(
    _ ability: Ability,
    on target: Int,
    from actor: Int,
    splashes: Bool = true
  ) {
    guard !dodge(target, ability) else {
      return
    }
    let extra = extra(
      ability,
      on: target,
      from: units[actor].place
    )
    if extra > 0 {
      log.append(.angled(
        units[target].unit.name,
        extra: extra
      ))
    }
    let prey = prey(
      of: ability, on: units[target]
    )
    if let prey {
      log.append(.preys(
        units[target].unit.name,
        status: prey.name,
        extra: prey.extra
      ))
    }
    let amount = damage(ability, from: actor)
    let before = units[target].layers
    strike(
      target,
      by: amount * (100 + extra) / 100
        * (100 + (prey?.extra ?? 0)) / 100,
      with: ability
    )
    if splashes {
      splash(
        ability, round: target, by: amount
      )
    }
    shove(
      target,
      from: actor,
      with: ability,
      worn: before
    )
    drain(
      target, with: ability, worn: before
    )
    dispel(
      target, with: ability, worn: before
    )
  }
}
