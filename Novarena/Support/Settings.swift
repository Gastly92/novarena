import Foundation

/// How the player likes battles to play,
/// kept in `UserDefaults` (changed in
/// `SettingsView`) and read as a fight
/// starts.
struct Settings: Equatable {
  /// Whether to counter a foe's spell a
  /// party unit can counter.
  enum Answer: String {
    /// Ask first, each time.
    case ask
    /// Always counter.
    case always
    /// Never counter.
    case never
  }

  /// How fast auto battle plays: the
  /// pause after each step's motion
  /// (from 0.0.57's notes: fast was the
  /// only one); very fast plays the
  /// motion itself twice as fast too
  /// (0.0.59's notes: instant, which
  /// dropped it, was abrupt and shook).
  enum Speed: String, CaseIterable {
    case slow
    case medium
    case fast
    case veryFast

    /// The pause, in seconds, once the
    /// arena has settled.
    var gap: Double {
      switch self {
      case .slow:
        2.2
      case .medium:
        1.3
      case .fast:
        0.7
      case .veryFast:
        0.3
      }
    }

    /// How fast the arena plays each
    /// step's walks and swings: twice as
    /// fast when very fast.
    var pace: Double {
      self == .veryFast ? 2 : 1
    }

    /// The one after it, round to the
    /// first: what the speed button
    /// moves to.
    var next: Self {
      let all = Self.allCases
      let after = all.drop { $0 != self }
        .dropFirst()
      return after.first ?? all[0]
    }

    /// Its name, for the speed button and
    /// the settings.
    var title: String {
      switch self {
      case .slow:
        String(localized: "Slow")
      case .medium:
        String(localized: "Medium")
      case .fast:
        String(localized: "Fast")
      case .veryFast:
        String(localized: "Very fast")
      }
    }
  }

  /// Where each is kept.
  static let endsKey = "endsTurns"
  static let stepsKey = "stepsFoes"
  static let countersKey = "counters"
  static let autoKey = "autoParty"
  static let speedKey = "speed"

  /// Whether a turn ends by itself once
  /// nothing's left to do.
  var endsTurns = true
  /// Whether foes' turns play a step at a
  /// time (else straight through).
  var stepsFoes = true
  /// Whether to counter foes' spells.
  var counters = Answer.ask
  /// Whether the party's units play
  /// their own turns (auto battle, the
  /// default from 0.0.56), the commander
  /// still the player's; their turns and
  /// the foes' then play by themselves,
  /// a step at a time, at the pace the
  /// arena shows them.
  var autoParty = true
  /// How fast auto battle plays.
  var speed = Speed.fast
  /// Where these were read from, so a
  /// speed picked in battle is kept for
  /// the next (`keep`).
  var store: UserDefaults?

  /// The defaults: turns end by themselves,
  /// foes step, counters are asked, the
  /// party plays itself, fast.
  init() {
    // Each as declared above.
  }

  /// The settings kept in `defaults`, each
  /// its default if never set.
  init(_ defaults: UserDefaults) {
    let start = Self()
    endsTurns = defaults.object(
      forKey: Self.endsKey
    ) as? Bool ?? start.endsTurns
    stepsFoes = defaults.object(
      forKey: Self.stepsKey
    ) as? Bool ?? start.stepsFoes
    let saved = defaults.string(
      forKey: Self.countersKey
    )
    counters = saved
      .flatMap(Answer.init(rawValue:))
      ?? start.counters
    autoParty = defaults.object(
      forKey: Self.autoKey
    ) as? Bool ?? start.autoParty
    let pace = defaults.string(
      forKey: Self.speedKey
    )
    speed = pace
      .flatMap(Speed.init(rawValue:))
      ?? start.speed
    store = defaults
  }

  /// Plays at `speed` from now on, and
  /// keeps it for later fights.
  mutating func keep(_ speed: Speed) {
    self.speed = speed
    store?.set(
      speed.rawValue, forKey: Self.speedKey
    )
  }

  /// As the screens for tests play: the
  /// party by hand, turns ended by hand,
  /// foes step, counters are asked.
  static var manual: Self {
    var settings = Self()
    settings.endsTurns = false
    settings.autoParty = false
    return settings
  }
}
