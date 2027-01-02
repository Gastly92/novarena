public extension Battle {
  /// The next unit's turn for using
  /// `ability` on unit `target`, walking
  /// just into reach first (or as far
  /// toward it as it can); none once it's
  /// over, or for a wall.
  func approach(
    _ ability: Int,
    on target: Int
  ) -> Turn? {
    guard units.indices.contains(target)
    else { return nil }
    return (try? ready()).map {
      advance(ability, on: target, by: $0)
    }
  }

  /// Where the unit on turn would stand to
  /// keep `target` (an id) at the edge of
  /// `ability`'s reach, or with none, of
  /// the longest reach among its abilities
  /// it can still use on it this turn
  /// (not a bonus already spent): on the
  /// straight line through the two,
  /// backing away if nearer, closing in
  /// if further, as near that as it can
  /// go this turn (`reachable`). If it
  /// wouldn't reach from there (a wall
  /// hides the target, or the walk round
  /// is too long), the first spot on its
  /// way that reaches (`approach`), if it
  /// gets to one this turn. None if
  /// nobody is on turn, nothing reaches,
  /// or they stand on one spot. The line
  /// runs through `start` (a planned
  /// spot), else where the unit stands.
  func standoff(
    on target: Int,
    with ability: Int? = nil,
    from start: Point? = nil
  ) -> Point? {
    guard let mover = try? ready(),
      units.indices.contains(target)
    else { return nil }
    let foe = units[target]
    let all = mover.unit.abilities
    let picks = ability.map { [$0] }
      ?? Array(all.indices)
    let reach = { (index: Int) in
      all[index].reach.limit(
        from: mover.unit.size.radius,
        to: foe.unit.size.radius
      )
    }
    let best = picks
      .filter(canUse)
      .filter {
        isTarget(foe, of: all[$0], by: mover)
          && all[$0].aim == .unit
      }
      .max { reach($0) < reach($1) }
    guard let best,
      let edge = (start ?? mover.place).away(
        from: foe.place, by: reach(best) - 2
      )
    else { return nil }
    let spot = reachable(toward: edge)
    if let spot, reaches(
      all[best],
      from: spot,
      by: mover,
      to: foe
    ) {
      return spot
    }
    let turn = approach(
      best, on: target, by: mover
    )
    return turn.action == nil
      ? spot : turn.before
  }

  /// The next unit's plain choice: of the
  /// affordable abilities and their
  /// targets (foes to hit, allies to
  /// heal), the one that knocks out, or
  /// else wears off or mends the most
  /// (bodyguards aside), among
  /// those it can reach this turn, walking
  /// up to it; if none, it walks toward the
  /// one that would. The first on a tie.
  /// A hex among its bonuses goes on the
  /// action's target first (`hexFirst`). A
  /// stand-in for real tactics, so whole
  /// battles can be played and read.
  var plainChoice: Turn? {
    guard let mover = try? ready() else {
      return nil
    }
    var best: Turn?
    var most = (0, -1)
    let ways = Ways()
    let abilities = mover.unit.abilities
    for index in abilities.indices
    where canUse(index)
      && abilities[index].bonus == nil {
      let marks = marks(
        of: abilities[index], by: mover
      )
      for target in marks {
        let (turn, amount) = option(
          index,
          toward: target,
          by: mover,
          ways: ways
        )
        let score = (
          turn.action == nil ? 0 : 1, amount
        )
        if score > most {
          most = score
          best = turn
        }
      }
    }
    return best.map {
      var turn = $0
      turn.bonuses = plainBonuses(
        after: turn
      )
      return hexFirst(turn, by: mover)
    }
  }

  /// The commander's plain order: restore
  /// the ally most worn (by its layers, in
  /// percent) that has a layer to restore,
  /// else pass.
  var plainOrder: Order {
    let worn = units.indices.filter {
      canCommand(.restore($0))
    }
    let most = worn.min {
      units[$0].percent < units[$1].percent
    }
    return most.map(Order.restore) ?? .pass
  }

  /// Plays every turn, each side as its
  /// mind chooses (`choice(by:)`, the plain
  /// choice unless given), the commander by
  /// `plainOrder`, until one side wins, or
  /// `turns` run out.
  mutating func playPlainly(
    turns: Int = 200,
    party: Mind = .basic,
    foes: Mind = .basic
  ) {
    for _ in 0..<turns {
      if commanderUp {
        try? command(plainOrder)
        continue
      }
      let side = next.map {
        units[$0].side
      }
      let mind = side == .party
        ? party : foes
      guard let turn = choice(by: mind)
      else { return }
      try? act(turn)
    }
  }

  /// How much `ability` by `mover` from
  /// `spot` would wear off `target`'s
  /// layers, or for a heal mend, as
  /// things stand: what the hit would
  /// do on its turn (`damage`: the
  /// intensity then, its might, a steady
  /// aim if it stays put), more for
  /// where on the target's circle it
  /// lands, less for a shelter on it; a
  /// knockout beats any amount.
  private func estimate(
    _ ability: Ability,
    by mover: BattleUnit,
    on target: BattleUnit,
    from spot: Point
  ) -> Int {
    var struck = target
    let angled = 100 + extra(
      ability, on: target.id, from: spot
    )
    guard !ability.kind.heals else {
      let gains = struck.mend(
        Rules.damage(
          ability, intensity: 100
        ) * angled / 100,
        from: ability
      )
      return gains.map(\.gained).reduce(0, +)
    }
    let prey = prey(of: ability, on: target)
    let amount = damage(
      ability,
      by: mover,
      moved: mover.moving > 0
        || spot != mover.place,
      at: max(tick, mover.nextTurn)
    ) * angled / 100
      * (100 + (prey?.extra ?? 0)) / 100
    let losses = struck.take(
      amount * target.sheltered / 100,
      from: ability
    )
    return struck.isOut ? 100_000
      : losses.map(\.lost).reduce(0, +)
  }

  /// The bonus actions the unit on turn
  /// would add after `turn`'s move and main
  /// action: each bonus skill, while its
  /// group has uses and its pools can pay,
  /// on the foe in reach it hurts most.
  func plainBonuses(
    after turn: Turn
  ) -> [Action] {
    var after = partway(turn)
    var picks: [Action] = []
    guard let actor = after.next,
      actor == next
    else { return picks }
    let all = after.units[actor].unit
      .abilities
    for index in all.indices
    where all[index].bonus != nil {
      while let foe = after.plainTarget(
        index, by: actor
      ), (try? after.use(
        index, on: foe
      )) != nil {
        picks.append(Action(index, on: foe))
      }
    }
    return picks
  }

  /// The target in reach of `actor`'s
  /// ability at `index`, where it stands,
  /// that it would hurt (or heal) most, if
  /// it can use it; never a foe its hex
  /// would be wasted on (`wastes`), nor
  /// one it would do nothing for (a
  /// stun taken off too late to help).
  private func plainTarget(
    _ index: Int,
    by actor: Int
  ) -> Int? {
    guard canUse(index) else {
      return nil
    }
    let mover = units[actor]
    let ability = mover.unit.abilities[index]
    return units
      .filter {
        $0.isUp
          && isTarget(
            $0, of: ability, by: mover
          )
          && !wastes(
            ability, on: $0, by: mover
          )
          && reaches(
            ability,
            from: mover.place,
            by: mover,
            to: $0
          )
          && gain(index, by: mover, on: $0)
          > 0
      }
      .max {
        gain(index, by: mover, on: $0)
          < gain(index, by: mover, on: $1)
      }?
      .id
  }

  /// `estimate` for `mover`'s ability
  /// at `index` where it stands, and
  /// what its strip takes off is worth
  /// (`relief`): a heal's always; a
  /// hit's only if it wears a layer and
  /// leaves the unit up, as only then
  /// it dispels (not through a ward,
  /// nor if immune; Dot's review). And
  /// for such a hit, what the status it
  /// would leave is worth (`leaves`,
  /// 0.0.93).
  private func gain(
    _ index: Int,
    by mover: BattleUnit,
    on target: BattleUnit
  ) -> Int {
    let ability = mover.unit.abilities[index]
    guard ability.grants == nil else {
      return 101 - target.percent
    }
    let amount = estimate(
      ability,
      by: mover,
      on: target,
      from: mover.place
    )
    let lands = ability.kind.heals
      || (1..<100_000).contains(amount)
    guard lands else {
      return amount
    }
    let left = ability.inflicts == nil
      ? 0 : leaves(index, on: target)
    return amount + left + relief(
      of: strippable(ability, from: target),
      on: target,
      at: intensity.percent
    )
  }

  /// What the statuses the ability at
  /// `index`, used now on `target`,
  /// would leave are worth (`worth`):
  /// nothing for one a layer stops, or
  /// a hit that's dodged (Dot's review:
  /// Wren's poisoned dagger goes to a
  /// foe who takes the poison).
  private func leaves(
    _ index: Int,
    on target: BattleUnit
  ) -> Int {
    var after = self
    try? after.use(index, on: target.id)
    return after.log.dropFirst(log.count)
      .map { event in
        guard
          case let .afflicted(_, status) =
            event
        else { return 0 }
        return status.worth(
          at: intensity.percent, on: target
        )
      }
      .reduce(0, +)
  }
}

extension Battle {
  /// The turn that walks `mover` into
  /// reach of `target` and uses ability
  /// `index` (aimed around, on itself,
  /// catching `target`), or walks toward
  /// it; and how much that would wear
  /// away (`estimate`), on everyone
  /// caught.
  func option(
    _ index: Int,
    toward target: BattleUnit,
    by mover: BattleUnit,
    ways: Ways
  ) -> (turn: Turn, amount: Int) {
    let ability = mover.unit.abilities[index]
    var turn = approach(
      index,
      on: target.id,
      by: mover,
      ways: ways
    )
    let spot = turn.before ?? mover.place
    var hit = [target]
    if ability.aim == .around {
      turn.action = turn.action.map { _ in
        Action(index, on: mover.id)
      }
      hit = swept(
        ability, from: spot, by: mover
      )
    }
    let amounts = hit.map {
      estimate(
        ability,
        by: mover,
        on: $0,
        from: spot
      )
    }
    return (turn, amounts.reduce(0, +))
  }
}
