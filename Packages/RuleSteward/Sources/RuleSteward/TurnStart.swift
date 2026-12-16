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
    let struck = Struck(
      name: unit.unit.name, id: unit.id
    )
    if layer.recharge > 0 {
      return .recharges(
        struck,
        layer.name,
        gained: now - was,
        now: now
      )
    }
    if layer.regrows == 0 {
      return .repairs(
        struck,
        layer.name,
        gained: now - was,
        now: now
      )
    }
    return .regrows(
      struck,
      layer.name,
      gained: now - was,
      now: now
    )
  }
}
