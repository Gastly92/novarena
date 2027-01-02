import RuleSteward

// What the screens say of reactions
// (0.0.94): the price is the reaction's
// own, not the battle's.

extension BattleUnit {
  /// What the party is asked of its
  /// counterspell, with its price;
  /// nothing for a unit with none.
  var counterAsk: String {
    unit.counterspell.map {
      let pool = $0.pool.name
      return String(localized: """
        Counter it, for \($0.cost) \(pool)?
        """)
    } ?? ""
  }
}
