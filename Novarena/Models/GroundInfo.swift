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
      String(localized: """
        \($0.name): \($0.footing.says)
        """)
    }
  }
}
