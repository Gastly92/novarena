/// The formulas, in whole numbers, rounded
/// down.
enum Rules {
  /// The wait after acting, in ticks:
  /// 10,000 ÷ Speed, scaled by the action's
  /// weight and the turn's pace. Speed 100
  /// waits 100 ticks.
  static func wait(
    speed: Int,
    weight: Weight,
    pace: Int = 100
  ) -> Int {
    10_000 * weight.percent * pace
      / (speed * 10_000)
  }

  /// The pace of a turn that did nothing
  /// (no move, no action, no bonus): 60%
  /// of the usual wait, always sooner
  /// than any other turn (the quickest, a
  /// light action standing still, waits
  /// 67%). Owner's call, 0.0.90.
  static let rest = 60

  /// How moving stretches the wait, in
  /// percent: 90 for not moving at all, 1
  /// more for each twentieth of its
  /// `range` it `moved`, to 110 for all
  /// of it, so a small step barely counts
  /// and resting brings the next turn
  /// sooner. A unit that can't move
  /// waits as usual.
  static func pace(
    moved: Int,
    of range: Int
  ) -> Int {
    range > 0 ? 90 + 20 * moved / range : 100
  }

  /// The rounds' share of the battle's
  /// intensity (`Intensity.rounds`), in
  /// percent: 92 in the first round (100
  /// ticks), 1 more each round after,
  /// uncapped, so fights end.
  static func rounds(
    at tick: Int
  ) -> Int {
    92 + tick / 100
  }

  /// What `ability` does before it meets
  /// a layer: its power, scaled by
  /// intensity.
  static func damage(
    _ ability: Ability,
    intensity: Int
  ) -> Int {
    ability.power * intensity / 100
  }
}
