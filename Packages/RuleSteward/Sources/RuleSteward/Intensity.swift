/// How hard hits land in a battle, in
/// percent: what the rounds give and what
/// skills have done to it.
public struct Intensity: Sendable {
  /// The rounds' share: 92 in the first
  /// round, 1 more each round after
  /// (`Rules.rounds(at:)`).
  public internal(set) var rounds: Int
  /// What skills and passives have added
  /// or taken, for good: below 0 once
  /// they've lowered it.
  public internal(set) var skills: Int

  /// The two together: what damage
  /// scales by.
  public var percent: Int {
    rounds + skills
  }

  public init(rounds: Int, skills: Int = 0) {
    self.rounds = rounds
    self.skills = skills
  }

  /// What `power` does by it, before it
  /// meets a layer.
  public func scaled(_ power: Int) -> Int {
    power * percent / 100
  }
}
