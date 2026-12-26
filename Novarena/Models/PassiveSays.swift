import RuleSteward

extension Passive {
  /// What it does, for a unit's row.
  var says: String {
    switch self {
    case .bodyguard:
      String(localized: """
        Bodyguard: takes the first hit each \
        round on an ally within 1 m
        """)
    case let .repairs(points):
      String(localized: """
        Repairs \(points) of its most worn \
        layer each turn
        """)
    case .lastStand:
      String(localized: """
        Last stand: with its body broken, \
        only exposed, not knocked out
        """)
    case let .stokes(amount):
      String(localized: """
        Stoke: the battle's intensity \
        +\(amount) as each of its turns ends
        """)
    case let .steadyAim(percent):
      String(localized: """
        Steady aim: ranged hits \
        +\(percent)% when it hasn't moved \
        this turn
        """)
    }
  }
}
