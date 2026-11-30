/// What a turn's start logs.
extension Battle {
  /// What `unit`'s layer at `index` growing
  /// back from `was` at its turn's start
  /// logs: a recharge, a regrowth, or else
  /// a passive's repair.
  static func restoring(
    _ unit: BattleUnit,
    layer index: Int,
    from was: Int
  ) -> Event {
    let layer = unit.unit.layers[index]
    let now = unit.layers[index]
    if layer.recharge > 0 {
      return .recharges(
        unit.unit.name,
        layer.name,
        gained: now - was,
        now: now
      )
    }
    if layer.regrows == 0 {
      return .repairs(
        unit.unit.name,
        layer.name,
        gained: now - was,
        now: now
      )
    }
    return .regrows(
      unit.unit.name,
      layer.name,
      gained: now - was,
      now: now
    )
  }
}
