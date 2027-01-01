import RuleSteward

// What the screens say of a status
// (0.0.64): in a skill's Info, on a
// unit's row and in a strike's preview.

extension Effect {
  /// What it does, in a few words: a
  /// burn as it burns at `intensity`.
  func says(
    at intensity: Intensity
  ) -> String {
    switch self {
    case let .tax(percent):
      String(localized: """
        waits \(percent - 100)% longer
        """)
    case let .hobble(percent):
      String(localized: """
        moves \(100 - percent)% less
        """)
    case let .burn(power):
      String(localized: """
        takes \(intensity.scaled(power)) \
        burn as each turn ends, before \
        layers
        """)
    case let .stun(ticks):
      String(localized: """
        the next turn comes \(ticks) ticks \
        later
        """)
    case let .might(percent):
      String(localized: """
        hits \(percent - 100)% harder
        """)
    case let .shelter(percent):
      Self.takes(percent)
    }
  }

  /// What a shelter of `percent` says:
  /// less under 100, more over (a hex).
  private static func takes(
    _ percent: Int
  ) -> String {
    percent > 100
      ? String(localized: """
        takes \(percent - 100)% more
        """)
      : String(localized: """
        takes \(100 - percent)% less
        """)
  }
}

extension Status {
  /// What a skill that leaves it says, a
  /// line each: what it is and does, for
  /// how long, and the materials a hit
  /// must not land on.
  func lines(
    at intensity: Intensity
  ) -> [String] {
    let what = effect.says(at: intensity)
    let leaves = String(localized: """
      Leaves \(name) for \(lasts): \(what)
      """)
    return [leaves] + [stoppedLine]
      .compactMap(\.self)
  }

  /// The materials that stop it, as a
  /// line; none if nothing does.
  private var stoppedLine: String? {
    Ability.list(stoppedBy).map {
      String(localized: "Stopped by \($0)")
    }
  }
}

extension Status {
  /// What a skill that gives it says
  /// (0.0.74), a line each: what it is
  /// and does, for how long, who can
  /// have it, and for a hex (0.0.91) the
  /// materials that stop it.
  func gives(
    at intensity: Intensity
  ) -> [String] {
    let what = effect.says(at: intensity)
    let first = kind == .hex
      ? String(localized: """
        Lays \(name) on a foe for \
        \(lasts): \(what)
        """)
      : String(localized: """
        Gives \(name) for \(lasts): \(what)
        """)
    return [first, kind.says, stoppedLine]
      .compactMap(\.self)
  }
}

extension Status.Kind {
  /// Who a status of this kind is for;
  /// none for a condition, which a hit
  /// leaves.
  var says: String? {
    switch self {
    case .condition:
      nil
    case .enchantment:
      String(localized: """
        An enchantment: for an ally or \
        itself
        """)
    case .stance:
      String(localized: """
        A stance: only for itself, one at \
        a time
        """)
    case .hex:
      String(localized: """
        A hex: a ward soaks it
        """)
    }
  }
}

extension Afflicted {
  /// What a unit's row says of it: its
  /// name, what it does and the unit's
  /// own turns left.
  func says(
    at intensity: Intensity
  ) -> String {
    let name = status.name
    let what = status.effect
      .says(at: intensity)
    return String(localized: """
      \(name): \(what) (\(turns) left)
      """)
  }
}

extension Strike {
  /// What it says of the skill's status:
  /// that it lands and for how long, or
  /// the layer that stops it; none
  /// without one.
  var statusLine: String? {
    if let inflicts {
      let name = inflicts.name
      let lasts = inflicts.lasts
      return String(
        localized: "\(name) for \(lasts)"
      )
    }
    guard let stopped, let stopper else {
      return nil
    }
    let name = stopped.name
    return String(
      localized: "\(stopper) stops \(name)"
    )
  }
}

extension Splash {
  /// What a skill with it says: who else
  /// it hits, how near, and for how much.
  var line: String {
    let metres = (Double(radius) / 100)
      .formatted()
    return String(localized: """
      Also hits foes within \(metres) m of \
      the target for \(percent)%
      """)
  }
}

extension Ability {
  /// What a skill with no target says
  /// (0.0.72); none for one with a
  /// target.
  var aimLine: String? {
    aim == .around
      ? String(localized: """
        No target: hits every foe in its \
        reach
        """)
      : nil
  }

  /// What a skill that knocks back says:
  /// how far, for a unit of the usual
  /// size.
  var pushLine: String? {
    push.map {
      let metres = (Double($0) / 100)
        .formatted()
      return String(localized: """
        Pushes its target back \(metres) m: \
        further if small, less if large
        """)
    }
  }
}

extension Drain {
  /// What a skill with it says: what it
  /// takes from its target, at most.
  var line: String {
    let pool = kind.name
    return String(localized: """
      Drains up to \(amount) \(pool) from \
      its target
      """)
  }

  /// What a preview says of it: the
  /// most it takes (what a foe holds
  /// isn't the party's to know).
  var takes: String {
    let pool = kind.name
    return String(localized: """
      Drains up to \(amount) \(pool)
      """)
  }
}

extension BattleUnit {
  /// What a preview says of a knockback
  /// that leaves it at `spot`: how far
  /// it goes, to a tenth of a metre.
  func pushLine(to spot: Point) -> String {
    let far = Double(place.squared(to: spot))
      .squareRoot()
    let metres = ((far / 10).rounded() / 10)
      .formatted()
    return String(
      localized: "Pushed back \(metres) m"
    )
  }
}
