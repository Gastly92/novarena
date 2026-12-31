@testable import Novarena
import RuleSteward

extension Intensity {
  /// 100%, where a power is what it does,
  /// for tests of what screens say.
  static let full = Self(rounds: 100)
}

extension Ability {
  /// Its effects in words, at 100%.
  var effects: [String] {
    effectLines(at: .full)
  }
}
