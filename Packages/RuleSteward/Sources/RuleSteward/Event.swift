/// Something that happened in a battle, in
/// order. Its description is a line of the
/// battle log (English, for tests and
/// development; the game's screens will
/// show their own text).
public enum Event: Sendable, Equatable {
  /// A unit's turn begins at a tick.
  case turn(String, tick: Int)
  /// A unit moves to a spot.
  case moves(String, Point)
  /// A unit turns to face another, or a
  /// spot (D4).
  case turns(String, toward: String)
  /// A unit uses an ability on a target.
  case uses(String, String, target: String)
  /// A bodyguard takes a hit for an ally.
  case guards(String, ally: String)
  /// A unit is immune to the hit.
  case immune(String)
  /// A hit lands round from a unit's
  /// front, for this much more, in
  /// percent (D4).
  case angled(String, extra: Int)
  /// A unit's layer takes damage.
  case layer(
    Struck, String, took: Int, left: Int
  )
  /// A layer regrows at the start of its
  /// unit's turn.
  case regrows(
    Struck, String, gained: Int, now: Int
  )
  /// A layer recharges at the start of its
  /// unit's turn.
  case recharges(
    Struck, String, gained: Int, now: Int
  )
  /// A layer is repaired at the start of
  /// its unit's turn (a passive).
  case repairs(
    Struck, String, gained: Int, now: Int
  )
  /// A unit's layer is mended.
  case mends(
    Struck, String, gained: Int, now: Int
  )
  /// A unit's ward soaks a hit, with this
  /// many hits left in it.
  case ward(String, left: Int)
  /// The commander restores a unit.
  case restores(String)
  /// The commander passes.
  case passes
  /// The commander wards a unit for this
  /// many hits.
  case warded(String, hits: Int)
  /// A unit dodges an attack.
  case dodges(String)
  /// A unit counters a spell.
  case counters(String)
  /// A unit has no layers left.
  case exposed(String)
  /// A unit is knocked out.
  case out(String)
  /// A wall takes damage.
  case chips(String, lost: Int, left: Int)
  /// A wall breaks.
  case breaks(String)
  /// A unit ends its turn on burning
  /// ground.
  case burns(String, ground: String)
  /// The battle is over.
  /// A hit leaves a status on a unit, for
  /// its count of the unit's own turns.
  case afflicted(String, Status)
  /// The layer a hit landed on stops its
  /// status.
  case stops(
    Struck, layer: String, Status
  )
  /// A stun is held off: the unit's turn
  /// was pushed back since it last
  /// acted (no locks).
  case holdsOff(String, Status)
  /// A skill takes a status off a unit
  /// (0.0.92).
  case strips(String, Status)
  /// A hit does more to a unit with a
  /// status it preys on, by name: how
  /// much more, in percent (0.0.92).
  case preys(
    String, status: String, extra: Int
  )
  /// A hit knocks a unit back to a spot.
  case shoved(String, Point)
  /// A hit drained a unit's pool: how
  /// much it lost, and of what.
  case drained(
    String, lost: Int, pool: String
  )
  /// A patch of ground turns into
  /// another, by name.
  case ground(String, becomes: String)
  /// A hit's area catches another unit.
  case splashes(Struck)
  /// A status hurts the unit as its turn
  /// ends.
  case suffers(String, status: String)
  /// A status mends the unit as its turn
  /// ends (0.0.93).
  case recovers(String, status: String)
  /// A status runs out.
  case wearsOff(String, status: String)
  /// A unit raises the battle's
  /// intensity as its turn ends: by how
  /// much, and what it is now.
  case stokes(String, adds: Int, now: Int)
  case wins(Side)
}

/// The unit a hit lands on: its name for
/// the log, and its id, which says which
/// when two share a name (from 0.0.47,
/// Dot's review).
public struct Struck: Sendable, Equatable {
  /// Its name.
  public let name: String
  /// Its id in the battle.
  public let id: Int
}

extension Event: CustomStringConvertible {
  /// The log line.
  public var description: String {
    switch self {
    case let .turn(name, tick):
      "[\(tick)] \(name)"
    case let .moves(name, spot):
      "  \(name) moves to \(spot)"
    case let .turns(name, toward):
      "  \(name) turns to face \(toward)"
    case let .uses(name, ability, target):
      "  \(name): \(ability) → \(target)"
    case let .guards(name, ally):
      "  \(name) guards \(ally)"
    case let .immune(name):
      "  \(name) is immune"
    case let .angled(name, extra):
      "  Off \(name)'s front: +\(extra)%"
    case let .layer(unit, layer, took, left):
      """
        \(unit.name)'s \(layer) -\(took) \
      (\(left))
      """
    case let .regrows(
      unit, layer, gain, now
    ):
      """
        \(unit.name)'s \(layer) regrows \
      +\(gain) (\(now))
      """
    case let .recharges(
      unit, layer, gain, now
    ):
      """
        \(unit.name)'s \(layer) recharges \
      +\(gain) (\(now))
      """
    case let .repairs(
      unit, layer, gain, now
    ):
      """
        \(unit.name)'s \(layer) repaired \
      +\(gain) (\(now))
      """
    case let .mends(unit, layer, gain, now):
      """
        \(unit.name)'s \(layer) +\(gain) \
      (\(now))
      """
    case let .ward(name, left):
      "  \(name)'s ward holds (\(left) left)"
    case let .restores(name):
      "  The commander restores \(name)"
    case .passes:
      "  The commander passes"
    case let .warded(name, hits):
      "  \(name) is warded (\(hits) hits)"
    case let .dodges(name):
      "  \(name) dodges"
    case let .counters(name):
      "  \(name) counters it"
    case let .exposed(name):
      "  \(name) is exposed"
    case let .out(name):
      "  \(name) is knocked out"
    case let .chips(name, lost, left):
      "  \(name) -\(lost) (\(left))"
    case let .breaks(name):
      "  \(name) breaks"
    case let .burns(name, ground):
      "  \(name) is burned by the \(ground)"
    case let .afflicted(name, status):
      """
        \(name) is \(status.name) \
      (\(status.lasts))
      """
    case let .stops(unit, layer, status):
      """
        \(unit.name)'s \(layer) stops \
      \(status.name)
      """
    case let .holdsOff(name, status):
      """
        \(name) can't be \(status.name) \
      again yet
      """
    case let .strips(name, status):
      "  \(name) loses \(status.name)"
    case let .preys(name, status, extra):
      "  \(name) is \(status): +\(extra)%"
    case let .shoved(name, spot):
      "  \(name) is pushed to \(spot)"
    case let .drained(name, lost, pool):
      "  \(name) loses \(lost) \(pool)"
    case let .ground(name, becomes):
      "  Ground: \(name) → \(becomes)"
    case let .splashes(unit):
      "  The blast catches \(unit.name)"
    case let .suffers(name, status):
      "  \(name) suffers: \(status)"
    case let .recovers(name, status):
      "  \(name) recovers: \(status)"
    case let .wearsOff(name, status):
      "  \(name) is no longer \(status)"
    case let .stokes(name, more, now):
      """
        \(name) stokes: intensity \
      +\(more) (\(now)%)
      """
    case .wins(.party):
      "The party wins"
    case .wins(.foes):
      "The foes win"
    }
  }
}
