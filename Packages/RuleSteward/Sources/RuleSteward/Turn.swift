/// An ability used on a target.
public struct Action: Sendable, Equatable {
  /// Its index in the unit's list.
  public let ability: Int
  /// The target's id.
  public let target: Int

  /// `ability` on `target`.
  public init(
    _ ability: Int,
    on target: Int
  ) {
    self.ability = ability
    self.target = target
  }
}

/// What a unit does on its turn: moves
/// and takes its main action, in either
/// order, the move split around it if it
/// likes, with bonus actions after the
/// main one, then turns to face a spot.
/// Each part is optional; a turn with
/// none of them waits, and one with no
/// facing ends toward the nearest foe.
public struct Turn: Sendable, Equatable {
  /// Where it moves first, in a straight
  /// line.
  public var before: Point?
  /// Bonus actions it takes there first
  /// (0.0.76): a stance before a shot.
  public var opens: [Action]
  /// What it does there.
  public var action: Action?
  /// Bonus actions it takes next, in order.
  public var bonuses: [Action]
  /// Where it moves after, in a straight
  /// line, with what's left of its Move.
  public var after: Point?
  /// The spot it turns to face as it
  /// ends (D4).
  public var face: Point?

  /// A turn.
  public init(
    before: Point? = nil,
    opens: [Action] = [],
    action: Action? = nil,
    bonuses: [Action] = [],
    after: Point? = nil,
    face: Point? = nil
  ) {
    self.before = before
    self.opens = opens
    self.action = action
    self.bonuses = bonuses
    self.after = after
    self.face = face
  }
}
