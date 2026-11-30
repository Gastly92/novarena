import RuleSteward

extension Ground {
  /// The arena's patches, one of each name,
  /// in the arena's order: what the battle
  /// info explains.
  static func kinds(
    in arena: Arena
  ) -> [Self] {
    var seen: Set<String> = []
    return arena.grounds.filter {
      seen.insert($0.name).inserted
    }
  }
}

extension Footing {
  /// What it does, for the battle info.
  var says: String {
    switch self {
    case let .rough(percent):
      String(localized: """
        Slow going: crossing it takes \
        \(percent)% of the usual movement
        """)
    case let .burning(power):
      String(localized: """
        Burns whoever ends a turn on it: \
        \(power) fire damage, before layers
        """)
    }
  }
}
