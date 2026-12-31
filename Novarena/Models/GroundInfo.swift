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
  /// What it does, for the battle info:
  /// a burn as it burns at `intensity`.
  func says(
    at intensity: Intensity
  ) -> String {
    switch self {
    case let .rough(percent):
      String(localized: """
        Slow going: crossing it takes \
        \(percent)% of the usual movement
        """)
    case let .burning(power):
      String(localized: """
        Burns whoever comes onto it or \
        ends a turn there: \
        \(intensity.scaled(power)) fire \
        damage, before layers
        """)
    case let .tower(height):
      String(localized: """
        Only small and medium units can \
        climb the left or right ladder for \
        \(height) more movement, and from \
        the roof ranged skills reach that \
        much further down while melee \
        reaches up or down only from close \
        by
        """)
    case .plain:
      String(localized: "Plain ground")
    case let .raised(height):
      String(localized: """
        Raised \(height) cm: climbing on \
        costs \(height) more movement, and \
        large units can't; ranged skills \
        reach that much further down from \
        it, and melee reaches up or down \
        only from close by
        """)
    }
  }
}

extension Change {
  /// What a patch that reacts so says:
  /// what starts it, what it turns into
  /// and for how many rounds.
  var says: String {
    let hit = kind.name
    let rounds = lasts / 100
    return String(localized: """
      A \(hit) landing on a unit standing \
      on it turns it to \(name); rounds it \
      lasts: \(rounds)
      """)
  }
}

extension Ground {
  /// What it does, then how it reacts,
  /// a line each.
  func says(
    at intensity: Intensity
  ) -> [String] {
    [footing.says(at: intensity)]
      + changes.map(\.says)
  }
}

extension Fight {
  /// What a tap shows of wall `target` (a
  /// wall's target id): its name,
  /// material and points left.
  func says(wall target: Int) -> String? {
    battle.wall(of: target).map {
      let wall = battle.arena.walls[$0]
      let stuff = wall.material.name
      return String(localized: """
        \(wall.name): \(stuff), \
        \(wall.left) of \(wall.points) left
        """)
    }
  }

  /// What a tap shows of the ground at
  /// `point`: its name and what it does;
  /// none on plain ground.
  func says(ground point: Point) -> String? {
    battle.arena.grounds.first {
      $0.contains(point)
    }
    .map {
      let says = $0
        .says(at: battle.intensity)
        .joined(separator: ". ")
      return String(
        localized: "\($0.name): \(says)"
      )
    }
  }
}
