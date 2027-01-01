/// Statuses that help (0.0.74): given by
/// an ability to an ally or its own
/// unit, not left by a hit.
public extension Status {
  /// Eyes on the mark: its hits do a
  /// quarter more. A stance.
  static let focused = Self(
    "Focused",
    effect: .might(125),
    turns: 2,
    kind: .stance
  )

  /// Wrapped in a nano swarm: it takes a
  /// quarter less. An enchantment.
  static let shrouded = Self(
    "Shrouded",
    effect: .shelter(75),
    turns: 2,
    kind: .enchantment
  )
}

extension BattleUnit {
  /// What its hits do, in percent of the
  /// usual: every might on it, one on
  /// another.
  var might: Int {
    statuses.reduce(100) {
      guard case let .might(percent) =
        $1.status.effect
      else { return $0 }
      return $0 * percent / 100
    }
  }

  /// What it takes of a hit, in percent:
  /// every shelter on it.
  var sheltered: Int {
    statuses.reduce(100) {
      guard case let .shelter(percent) =
        $1.status.effect
      else { return $0 }
      return $0 * percent / 100
    }
  }
}

extension Battle {
  /// Whether `mover` can give `status`
  /// to `target` (up): one of its side
  /// that hasn't it already (it can't
  /// be topped up while it lasts), and
  /// for a stance, only itself. A hex
  /// is for a foe, who may have it
  /// already (it starts afresh).
  func canGrant(
    _ status: Status,
    to target: BattleUnit,
    by mover: BattleUnit
  ) -> Bool {
    guard status.kind != .hex else {
      return target.side != mover.side
    }
    return target.side == mover.side
      && !target.has(status)
      && (status.kind != .stance
        || target.id == mover.id)
  }

  /// Unit `target` gets `status`, for
  /// its full turns. A stance counts the
  /// turn it's taken on, as it helps
  /// already; an enchantment a unit
  /// gives itself doesn't, so it lasts
  /// as it would on an ally (from
  /// 0.0.90). A stance ends any other
  /// stance on it. A hex is laid
  /// instead (`curse`).
  mutating func grant(
    _ status: Status,
    to target: Int
  ) {
    guard status.kind != .hex else {
      curse(status, on: target)
      return
    }
    if status.kind == .stance {
      units[target].statuses.removeAll {
        $0.status.kind == .stance
      }
    }
    units[target].statuses.append(
      Afflicted(
        status: status,
        turns: status.turns,
        fresh: status.kind == .enchantment
          && target == progress?.actor
      )
    )
    log.append(.afflicted(
      units[target].unit.name, status
    ))
  }
}
