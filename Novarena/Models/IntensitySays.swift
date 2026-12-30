import RuleSteward

extension Intensity {
  /// It in words, for the battle info:
  /// the percent, with the rounds' share
  /// and the skills' apart once skills
  /// have moved it.
  var says: String {
    if skills > 0 {
      return String(localized: """
        \(percent)% (rounds \(rounds), \
        skills +\(skills))
        """)
    }
    if skills < 0 {
      return String(localized: """
        \(percent)% (rounds \(rounds), \
        skills \(skills))
        """)
    }
    return String(localized: "\(percent)%")
  }
}
