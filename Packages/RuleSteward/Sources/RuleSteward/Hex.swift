/// Hexes (0.0.91): statuses that harm,
/// laid on a foe by a skill that does no
/// damage (`Ability.grants`, of kind
/// `Kind.hex`), not left by a hit.
public extension Status {
  /// Judged: it takes a quarter more.
  /// An energy shield keeps it out.
  static let condemned = Self(
    "Condemned",
    effect: .shelter(125),
    turns: 2,
    stoppedBy: [.energy],
    kind: .hex
  )
}

extension Battle {
  /// Lays `hex` on unit `target`, for
  /// its full turns, unless stopped
  /// (H1): a ward soaks it, using one of
  /// its hits; else the outermost layer
  /// left stops it if it's of a
  /// material that does, as it would a
  /// condition (`afflict`). With no
  /// layer left, nothing stops it. No
  /// dodge and no bodyguard: it isn't a
  /// hit.
  mutating func curse(
    _ hex: Status,
    on target: Int
  ) {
    guard units[target].wards == 0 else {
      units[target].wards -= 1
      log.append(.ward(
        units[target].unit.name,
        left: units[target].wards
      ))
      return
    }
    afflict(
      target,
      with: hex,
      through: units[target].layers
        .firstIndex { $0 > 0 }
    )
  }

  /// Whether `ability` would lay a hex
  /// on `target` for nothing: it has it
  /// already, or its outermost layer
  /// left (seen by all) stops it. The
  /// plain mind doesn't spend on that;
  /// a ward it does, to use it up.
  func wastes(
    _ ability: Ability,
    on target: BattleUnit
  ) -> Bool {
    guard let hex = ability.grants,
      hex.kind == .hex
    else { return false }
    let outer = zip(
      target.layers, target.unit.layers
    )
    .first { $0.0 > 0 }
    let stops = outer.map {
      hex.stoppedBy.contains($0.1.material)
    }
    return target.has(hex) || stops == true
  }

  /// `turn` by `mover`, with each hex
  /// among its bonuses on its action's
  /// target laid before the action, not
  /// after, so that hit lands on it too;
  /// unless it would be wasted there (a
  /// shield the action breaks first).
  func hexFirst(
    _ turn: Turn,
    by mover: BattleUnit
  ) -> Turn {
    let all = mover.unit.abilities
    let early = turn.bonuses.filter {
      $0.target == turn.action?.target
        && all[$0.ability].grants?.kind
        == .hex
        && !wastes(
          all[$0.ability],
          on: units[$0.target]
        )
    }
    var first = turn
    first.opens += early
    first.bonuses.removeAll(
      where: early.contains
    )
    return first
  }
}
