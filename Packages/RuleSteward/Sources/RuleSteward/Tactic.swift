extension Battle {
  /// `mover`'s turn for using `ability` on
  /// `target`: straight there, just far
  /// enough to reach, then the ability if
  /// it reaches by then; round what's in
  /// the way (`detour`) if the straight
  /// way or the spot isn't clear, crosses
  /// rough ground or ends on burning
  /// ground, or a wall would hide the
  /// target there, the way there looked
  /// up in `ways`.
  func approach(
    _ ability: Int,
    on target: Int,
    by mover: BattleUnit,
    ways: Ways = Ways()
  ) -> Turn {
    let foe = units[target]
    let chosen = mover.unit
      .abilities[ability]
    let action = Action(ability, on: target)
    let start = mover.place
    if reaches(
      chosen, from: start, by: mover, to: foe
    ) {
      return Turn(action: action)
    }
    let limit = chosen.reach.limit(
      from: mover.unit.size.radius,
      to: foe.unit.size.radius
    )
    // 2 more than the gap, so the rounding
    // in `toward` still ends in reach.
    let gap = Geometry.rootUp(
      start.squared(to: foe.place)
    ) - limit + 2
    let spot = start.toward(
      foe.place,
      by: min(
        gap, mover.amount(in: .movement)
      )
    )
    let near = reaches(
      chosen, from: spot, by: mover, to: foe
    )
    // In range there but behind a wall (or
    // already in range here): no use
    // walking straight in.
    let hidden = !near && inRange(
      chosen, from: spot, by: mover, to: foe
    )
    let affords = arena.walk(
      from: start, to: spot
    ) <= mover.amount(in: .movement)
    guard gap > 0, !hidden, affords, isClear(
      from: start, to: spot, for: mover
    ), fits(mover, at: spot),
      !arena.burns(spot) else {
      return detour(
        action, by: mover, ways: ways
      )
    }
    return Turn(
      before: spot,
      action: near ? action : nil
    )
  }
}

extension Battle {
  /// `mover`'s turn for `action` round
  /// what's in the way: along its path
  /// toward the target, to the first spot
  /// (every 5 cm) it fits and reaches
  /// from, off burning ground if it can,
  /// then the action; else as far as it
  /// can go and fits, off burning ground,
  /// without it; else it stays put.
  private func detour(
    _ action: Action,
    by mover: BattleUnit,
    ways: Ways
  ) -> Turn {
    let foe = units[action.target]
    let chosen = mover.unit
      .abilities[action.ability]
    let movement = mover.amount(
      in: .movement
    )
    guard let legs = ways.path(
      to: foe.id, by: mover, in: self
    ) else { return Turn() }
    let most = min(
      length(of: legs, for: mover), movement
    )
    let walkable = { (spot: Point) in
      guard fits(mover, at: spot),
        let way = path(for: mover, to: spot)
      else { return false }
      return length(of: way, for: mover)
        <= movement
    }
    let spots = stride(
      from: 5, through: most, by: 5
    ).map {
      along(legs, for: mover, by: $0)
    }
    let reaching = spots.lazy.filter {
      reaches(
        chosen, from: $0, by: mover, to: foe
      ) && walkable($0)
    }
    let cool = reaching.first {
      !arena.burns($0)
    }
    if let spot = cool ?? reaching.first {
      return Turn(
        before: spot, action: action
      )
    }
    let spot = spots.reversed().first {
      !arena.burns($0) && walkable($0)
    }
    return Turn(before: spot)
  }
}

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
      approach(ability, on: target, by: $0)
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
  /// or they stand on one spot.
  func standoff(
    on target: Int,
    with ability: Int? = nil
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
      }
      .max { reach($0) < reach($1) }
    guard let best,
      let edge = mover.place.away(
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
  /// one that would. The first on a tie. A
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
      let ability = abilities[index]
      for target in units where target.isUp
        && isTarget(
          target, of: ability, by: mover
        ) {
        let turn = approach(
          index,
          on: target.id,
          by: mover,
          ways: ways
        )
        let amount = Self.estimate(
          ability, by: mover.unit, on: target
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
      return turn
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

  /// How much `ability` by `unit` would
  /// wear off `target`'s layers, or for a
  /// heal mend, as things stand; a
  /// knockout beats any amount.
  private static func estimate(
    _ ability: Ability,
    by unit: Unit,
    on target: BattleUnit
  ) -> Int {
    var struck = target
    let amount = Rules.damage(
      ability, by: unit, intensity: 100
    )
    guard !ability.kind.heals else {
      let gains = struck.mend(
        amount, from: ability
      )
      return gains.map(\.gained).reduce(0, +)
    }
    let losses = struck.take(
      amount, from: ability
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
    var after = self
    if let spot = turn.before {
      try? after.move(to: spot)
    }
    if let action = turn.action {
      try? after.use(
        action.ability, on: action.target
      )
    }
    var picks: [Action] = []
    guard let actor = after.next else {
      return picks
    }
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
  /// it can use it.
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
          && reaches(
            ability,
            from: mover.place,
            by: mover,
            to: $0
          )
      }
      .max {
        Self.estimate(
          ability, by: mover.unit, on: $0
        ) < Self.estimate(
          ability, by: mover.unit, on: $1
        )
      }?
      .id
  }
}
