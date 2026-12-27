import RuleSteward

/// The battle's intensity in words, for
/// the battle info.
enum IntensitySays {
  /// `intensity` in percent, with the
  /// rounds' share and what skills have
  /// moved it by (`shift`) apart once
  /// they have.
  static func says(
    _ intensity: Int,
    shift: Int
  ) -> String {
    let rounds = intensity - shift
    if shift > 0 {
      return String(localized: """
        \(intensity)% (rounds \(rounds), \
        skills +\(shift))
        """)
    }
    if shift < 0 {
      return String(localized: """
        \(intensity)% (rounds \(rounds), \
        skills \(shift))
        """)
    }
    return String(localized: "\(intensity)%")
  }
}

extension Battle {
  /// Its intensity now, in words.
  var intensitySays: String {
    IntensitySays.says(
      intensity, shift: shift
    )
  }
}
