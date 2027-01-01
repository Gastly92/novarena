import RuleSteward

// What the screens say of a skill that
// takes statuses off, or does more
// against one (0.0.92).

extension Ability {
  /// What a skill that takes statuses
  /// off says: how many, of which kinds
  /// and off whom (a heal cleanses an
  /// ally, a hit dispels a foe it
  /// wears); none if it takes none.
  var stripLine: String? {
    guard let strips else {
      return nil
    }
    return switch (kind.heals, strips) {
    case (true, .newest):
      String(localized: """
        Takes the newest hex or condition \
        off its target
        """)
    case (true, .all):
      String(localized: """
        Takes every hex and condition off \
        its target
        """)
    case (false, .newest):
      String(localized: """
        Takes the newest enchantment or \
        stance off a foe it wears down
        """)
    case (false, .all):
      String(localized: """
        Takes every enchantment and stance \
        off a foe it wears down
        """)
    }
  }

  /// What a skill that does more
  /// against a status says; none if it
  /// doesn't.
  var preyLine: String? {
    preys.map {
      let more = $0.percent
      let who = $0.kind.bearer
      return String(localized: """
        \(more)% more against \(who)
        """)
    }
  }
}

extension Status.Kind {
  /// A foe with a status of this kind,
  /// in a few words.
  var bearer: String {
    switch self {
    case .condition:
      String(localized: """
        a foe with a condition
        """)
    case .enchantment:
      String(localized: "an enchanted foe")
    case .stance:
      String(localized: "a foe in a stance")
    case .hex:
      String(localized: "a hexed foe")
    }
  }
}

extension Strike {
  /// What it says it takes off, a line
  /// each status.
  var stripLines: [String] {
    strips.map {
      let name = $0.name
      return String(
        localized: "Takes off \(name)"
      )
    }
  }
}
