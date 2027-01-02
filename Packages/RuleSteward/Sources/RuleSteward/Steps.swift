/// How far the unit on turn is through its
/// turn.
struct Progress: Sendable {
  /// The unit's id: a turn begun stays
  /// its own, though it comes to lose a
  /// tie (a burn wears its layers).
  let actor: Int
  /// Its main action's weight, once it has
  /// taken it.
  var weight: Weight?
  /// Bonus uses so far, by group.
  var bonuses: [String: Int] = [:]
  /// Whether it has chosen which way to
  /// face.
  var faced = false

  /// Whether it has used nothing.
  var rested: Bool {
    weight == nil && bonuses.isEmpty
  }
}

/// A turn, a step at a time: the unit on
/// turn moves (in as many straight legs as
/// its movement pool pays for), takes at
/// most one main action and the bonus
/// actions its groups allow, and ends its
/// turn. The turn begins with its first
/// step. A step that can't be taken throws
/// and changes nothing.
public extension Battle {
  /// What's left of the unit on turn's
  /// movement, in centimetres; 0 if it
  /// can't move.
  var moveLeft: Int {
    (try? ready())?
      .spendable(in: .movement) ?? 0
  }

  /// Whether the unit on turn has taken its
  /// main action.
  var hasActed: Bool {
    progress?.weight != nil
  }

  /// What walking the unit on turn to
  /// `spot` costs of its movement: the
  /// length of its path (`path(to:)`), each
  /// leg rounded up to whole centimetres,
  /// so legs never add up to more than
  /// they walk; or all it has left, if
  /// less than a tenth of its measure
  /// would be over (a walk to the edge of
  /// its range spends it all). More than
  /// any unit has if there's no way.
  func cost(to spot: Point) -> Int {
    guard let actor = next else {
      return 0
    }
    guard let legs = path(
      for: units[actor], to: spot
    ) else { return .max }
    return cost(of: legs, for: actor)
  }

  /// What walking `legs` costs unit
  /// `actor` (`cost(to:)`).
  private func cost(
    of legs: [Point],
    for actor: Int
  ) -> Int {
    let mover = units[actor]
    let distance = length(
      of: legs, for: mover
    )
    let measure = units[actor].unit.pools
      .first { $0.kind == .movement }?
      .measure ?? .step
    let crumb = measure.centimetres / 10
    let left = moveLeft
    let spare = (distance..<distance + crumb)
    return spare.contains(left)
      ? left : distance
  }

  /// Walks the unit on turn to `spot`
  /// along its path (`path(to:)`), if it
  /// fits there, there's a way, and it has
  /// the movement left, turning it the way
  /// its last leg walks (`look`). Burning
  /// ground on the way burns it
  /// (`cross`): knocked out, its turn is
  /// over.
  mutating func move(
    to spot: Point
  ) throws(Mistake) {
    let mover = try ready()
    guard fits(mover, at: spot) else {
      throw .blocked
    }
    guard let legs = path(
      for: mover, to: spot
    ) else { throw .tooFar }
    let cost = cost(of: legs, for: mover.id)
    guard cost <= moveLeft else {
      throw .tooFar
    }
    begin(mover)
    units[mover.id].spend(
      cost, from: .movement
    )
    log.append(.moves(mover.unit.name, spot))
    cross(mover.id, along: legs)
    guard units[mover.id].isUp else {
      fall()
      return
    }
    look(
      mover.id,
      from: legs.dropLast().last
        ?? mover.place
    )
    units[mover.id].moving += cost
    units[mover.id].furthest = max(
      units[mover.id].furthest,
      units[mover.id].moving
    )
  }

  /// The unit on turn, knocked out as it
  /// walks: its turn is over, and the
  /// battle if that ends it.
  private mutating func fall() {
    progress = nil
    if let side = winner {
      log.append(.wins(side))
    }
    settle()
  }

  /// The unit on turn uses `ability` (its
  /// index in the unit's list) on `target`
  /// (an id: a unit's, or a wall's,
  /// `target(wall:)`), from where it
  /// stands: its
  /// main action, or a bonus one if its
  /// group has uses left this turn,
  /// turned to a unit it's used on
  /// (`look`). A foe
  /// who can counter it does, unless
  /// `reacting` is off (its side said no).
  mutating func use(
    _ ability: Int,
    on target: Int,
    reacting: Bool = true
  ) throws(Mistake) {
    let mover = try ready()
    let chosen = try check(
      Action(ability, on: target),
      by: mover,
      at: mover.place
    )
    guard isFree(chosen) else {
      throw .acted
    }
    let counter = reacting
      ? counter(ability, on: target) : nil
    begin(mover)
    if wall(of: target) == nil {
      look(
        mover.id,
        toward: units[target].place
      )
    }
    count(chosen)
    units[mover.id].pay(for: chosen)
    units[mover.id].shown.insert(ability)
    log.append(.uses(
      mover.unit.name,
      chosen.name,
      target: aimName(chosen, on: target)
    ))
    if let counter {
      countered(by: counter)
    } else if let wall = wall(of: target) {
      chip(
        wall, with: chosen, from: mover.id
      )
    } else if chosen.aim == .around {
      sweep(chosen, from: mover.id)
    } else if let status = chosen.grants {
      grant(status, to: target)
    } else if chosen.kind.heals {
      heal(target, with: chosen)
    } else {
      hit(
        units[target],
        with: chosen,
        from: mover.id
      )
    }
    if let side = winner {
      progress = nil
      log.append(.wins(side))
    }
  }

  /// Counts `chosen` against the turn: its
  /// main action's weight, or a use of
  /// its bonus group.
  private mutating func count(
    _ chosen: Ability
  ) {
    if let bonus = chosen.bonus {
      let group = bonus.group
      let used = progress?.bonuses[group]
        ?? 0
      progress?.bonuses[group] = used + 1
    } else {
      progress?.weight = chosen.weight
    }
  }

  /// Begins the next unit's turn without
  /// moving or acting yet: its refill and
  /// passives take hold (`begin`), as a
  /// step of its own. Nothing more
  /// happens if it has begun.
  mutating func beginTurn() throws(Mistake) {
    begin(try ready())
  }

  /// Ends the unit on turn's turn: its
  /// next comes after the usual wait,
  /// scaled by its main action's weight
  /// and by how much of its movement it
  /// used (`Rules.pace`), or, if it did
  /// nothing, the shortest wait there is
  /// (`Rules.rest`). Burning ground
  /// it ends on burns it (`scorch`), its
  /// burns burn, then it stokes the
  /// battle if it does (`stoke`). If
  /// it didn't choose which way to face,
  /// it faces the nearest foe.
  mutating func endTurn() throws(Mistake) {
    let mover = try ready()
    begin(mover)
    if progress?.faced != true {
      faceFoe(mover.id)
    }
    let range = mover.unit.pools.first {
      $0.kind == .movement
    }?.maximum ?? 0
    let moved = units[mover.id].moving
    let rested = moved == 0
      && progress?.rested == true
    let pace = rested
      ? Rules.rest
      : Rules.pace(moved: moved, of: range)
    units[mover.id].nextTurn += Rules.wait(
      speed: mover.unit.stats.speed,
      weight: progress?.weight ?? .normal,
      pace: pace
    ) * units[mover.id].taxed / 100
    units[mover.id].delayed = false
    progress = nil
    scorch(mover.id)
    if winner == nil,
      units[mover.id].isUp {
      suffer(mover.id)
    }
    stoke(by: mover.id)
    settle()
  }

  /// Unit `id`, its turn over and still
  /// up, raises the intensity by what its
  /// passives stoke, logged.
  private mutating func stoke(by id: Int) {
    let unit = units[id]
    let more = unit.unit.stokes
    guard more > 0, unit.isUp else {
      return
    }
    intensity.skills += more
    log.append(.stokes(
      unit.unit.name,
      adds: more,
      now: intensity.percent
    ))
  }

  /// Plays the rest of the unit on turn's
  /// turn: a move, an action, bonus
  /// actions, another move, a facing and
  /// the end, each if given. It all
  /// happens or, if a step can't be taken,
  /// none of it; knocked out by fire it
  /// walks through, it does no more.
  mutating func act(
    _ turn: Turn
  ) throws(Mistake) {
    var after = self
    if let spot = turn.before {
      try after.move(to: spot)
    }
    guard after.next == next else {
      self = after
      return
    }
    for open in turn.opens {
      try after.use(
        open.ability, on: open.target
      )
    }
    if let action = turn.action {
      try after.use(
        action.ability, on: action.target
      )
    }
    for bonus in turn.bonuses
    where after.winner == nil {
      try after.use(
        bonus.ability, on: bonus.target
      )
    }
    if after.winner == nil {
      if let spot = turn.after {
        try after.move(to: spot)
      }
      guard after.next == next else {
        self = after
        return
      }
      if let spot = turn.face {
        try after.face(spot)
      }
      try after.endTurn()
    }
    self = after
  }
}

extension Battle {
  /// The unit on turn as its turn has it:
  /// refilled at the start, if the turn
  /// hasn't begun yet. Units wait while
  /// the commander is up.
  func ready()
    throws(Mistake) -> BattleUnit {
    guard let actor = next else {
      throw .over
    }
    guard !commanderUp else {
      throw .commanding
    }
    var unit = units[actor]
    if progress == nil {
      unit.startTurn()
    }
    return unit
  }

  /// Whether the unit on turn may still use
  /// `ability` this turn: the main action
  /// if it hasn't taken it, a bonus while
  /// its group has uses left.
  func isFree(_ ability: Ability) -> Bool {
    guard let bonus = ability.bonus else {
      return !hasActed
    }
    let used = progress?.bonuses[bonus.group]
      ?? 0
    return used < bonus.perTurn
  }

  /// Begins `mover`'s turn, if it hasn't
  /// begun: the clock moves to it, and its
  /// refill and passives take hold, each
  /// layer that regrows or recharges
  /// logged.
  mutating func begin(_ mover: BattleUnit) {
    guard progress == nil else {
      return
    }
    let before = units[mover.id].layers
    units[mover.id] = mover
    tick = mover.nextTurn
    log.append(.turn(
      mover.unit.name, tick: tick
    ))
    for (index, was) in before.enumerated()
    where mover.layers[index] > was {
      log.append(Self.restoring(
        mover, layer: index, from: was
      ))
    }
    progress = Progress(actor: mover.id)
  }
}
