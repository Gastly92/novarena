import RuleSteward

// What the screens say of reactions
// (0.0.94): the price is the reaction's
// own, not the battle's.

/// A question to the party: whether
/// `reactor` counters the foe's `spell`
/// `with` its reaction.
struct CounterAsk {
  let reactor: BattleUnit
  let spell: String
  let with: Reaction
}

extension Reaction {
  /// What the party is asked of
  /// countering with it, with its
  /// price.
  var counterAsk: String {
    String(localized: """
      Counter it, for \(cost) \(pool.name)?
      """)
  }
}
