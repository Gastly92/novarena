/// A unit's numbers, all whole numbers so
/// every result is exact and repeatable.
/// How far it moves is its movement pool;
/// what it wears, its layers; what it's
/// good at is in its abilities' power.
public struct Stats: Sendable {
  /// How often the unit acts.
  public var speed: Int

  /// A unit's stats.
  public init(speed: Int) {
    self.speed = speed
  }
}
