/// The ways one unit has found to walk up
/// to targets, so a choice weighing many
/// abilities looks for each way once.
final class Ways {
  /// Each target's way, through allies
  /// and round them, or none if there is
  /// no way.
  private var found: [[Int]: [Point]?] = [:]

  /// `mover`'s way in `battle` up to unit
  /// `target`, through it, and round its
  /// allies if `round`
  /// (`Battle.path(for:to:through:round:)`).
  func path(
    to target: Int,
    by mover: BattleUnit,
    in battle: Battle,
    round: Bool = false
  ) -> [Point]? {
    let key = [target, round ? 1 : 0]
    if let known = found[key] {
      return known
    }
    let way = battle.path(
      for: mover,
      to: battle.units[target].place,
      through: target,
      round: round
    )
    found.updateValue(way, forKey: key)
    return way
  }
}
