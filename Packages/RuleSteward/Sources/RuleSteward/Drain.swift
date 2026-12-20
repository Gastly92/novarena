/// What a hit takes from its target's
/// pool of one kind (0.0.70: an EMP
/// drains charge, the cold saps
/// stamina): up to `amount`, no more
/// than it holds.
public struct Drain: Sendable, Equatable {
  /// The pool it takes from.
  public let kind: PoolKind
  /// The most it takes.
  public let amount: Int

  /// A drain.
  public init(
    _ kind: PoolKind, _ amount: Int
  ) {
    self.kind = kind
    self.amount = amount
  }
}

extension Battle {
  /// Drains unit `target`'s pool by
  /// `ability`'s drain, if it has one,
  /// logged if it loses any. Only if the
  /// hit wore a layer (its layers were
  /// `before`; not through a ward, nor
  /// if immune) and left it up. What it
  /// loses doesn't count as spent: the
  /// pool still rests.
  mutating func drain(
    _ target: Int,
    with ability: Ability,
    worn before: [Int]
  ) {
    guard let drain = ability.drain,
      units[target].isUp,
      units[target].layers != before
    else { return }
    let lost = units[target].lose(
      drain.amount, from: drain.kind
    )
    if lost > 0 {
      log.append(.drained(
        units[target].unit.name,
        lost: lost,
        pool: drain.kind.name
      ))
    }
  }
}
