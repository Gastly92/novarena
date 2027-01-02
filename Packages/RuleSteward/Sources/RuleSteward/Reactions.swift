/// Reactions: what units do out of turn.
public extension Battle {
  /// How near an ally a bodyguard steps
  /// in, edge to edge, in cm.
  static let guardRange = 100

  /// Who would counter the unit on turn
  /// using `ability` on `target` (an id):
  /// the first foe of it that can, if it's
  /// a spell; none if nobody can, or it
  /// can't be used.
  func counter(
    _ ability: Int,
    on target: Int
  ) -> Int? {
    countering(ability, on: target)?.id
  }
}

public extension Unit {
  /// Its counterspell (what it costs,
  /// from which pool): its first
  /// reaction that answers a spell;
  /// none if it has none.
  var counterspell: Reaction? {
    reactions.first {
      $0.trigger != .attack
    }
  }
}

extension Battle {
  /// `counter`, with the reaction it
  /// would counter with.
  func countering(
    _ ability: Int,
    on target: Int
  ) -> (id: Int, with: Reaction)? {
    guard let mover = try? ready(),
      let chosen = try? check(
        Action(ability, on: target),
        by: mover,
        at: mover.place
      ),
      chosen.spell
    else { return nil }
    return units
      .filter { $0.side != mover.side }
      .lazy
      .compactMap { unit in
        reaction(
          of: unit, to: chosen, by: mover
        )
        .map { (unit.id, $0) }
      }
      .first
  }

  /// The reaction `unit` would answer
  /// `ability` with now, used on it or,
  /// a spell, by `caster`: the first it
  /// has that answers it, if it's up,
  /// hasn't reacted this round, can pay
  /// (not from a locked pool) and, for a
  /// spell, is near enough the caster.
  func reaction(
    of unit: BattleUnit,
    to ability: Ability,
    by caster: BattleUnit? = nil
  ) -> Reaction? {
    guard unit.isUp,
      unit.reacted != tick / 100
    else { return nil }
    return unit.unit.reactions.first {
      guard $0.answers(ability),
        unit.spendable(in: $0.pool)
        >= $0.cost
      else { return false }
      guard
        case let .spell(range) = $0.trigger,
        let caster
      else { return true }
      return near(
        unit, caster, within: range
      )
    }
  }

  /// Whether `unit` is within `range` of
  /// `other`, edge to edge.
  func near(
    _ unit: BattleUnit,
    _ other: BattleUnit,
    within range: Int
  ) -> Bool {
    let reach = range
      + unit.unit.size.radius
      + other.unit.size.radius
    return unit.place.squared(
      to: other.place
    ) <= reach * reach
  }

  /// A unit counters the spell being
  /// used (`countering`: its id and its
  /// reaction): it pays and has
  /// reacted.
  mutating func countered(
    _ counter: (id: Int, with: Reaction)
  ) {
    let id = counter.id
    units[id].pay(
      counter.with.cost,
      from: counter.with.pool
    )
    units[id].reacted = tick / 100
    let name = units[id].unit.name
    log.append(.counters(name))
  }

  /// Unit `id` dodges `ability`, if it's
  /// an attack it can dodge: it pays and
  /// has reacted. Whether it did.
  mutating func dodge(
    _ id: Int,
    _ ability: Ability
  ) -> Bool {
    guard !ability.spell,
      let reaction = reaction(
        of: units[id], to: ability
      )
    else { return false }
    units[id].pay(
      reaction.cost, from: reaction.pool
    )
    units[id].reacted = tick / 100
    let name = units[id].unit.name
    log.append(.dodges(name))
    return true
  }
}
