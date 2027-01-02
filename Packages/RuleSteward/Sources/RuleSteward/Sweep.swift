/// How an ability picks what it hits.
public enum Aim: Sendable, Equatable {
  /// One target: a unit or a wall.
  case unit
  /// No target (0.0.72): every foe up
  /// within its reach of the unit using
  /// it, all round. Its action names the
  /// unit itself.
  case around
  /// A spot (0.0.95) within its reach,
  /// in sight, anyone there or not:
  /// every foe up within `radius`
  /// centimetres of the spot, edge to
  /// edge (`Blast.swift`). Its action
  /// names the unit itself, and the
  /// spot.
  case blast(radius: Int)
  /// A cone (0.0.96) from the unit using
  /// it toward a spot, out to its reach:
  /// every foe up in it, that it sees,
  /// widening to each side by `spread`
  /// centimetres for every 100 out
  /// (`Shape.swift`; 50 is a little
  /// over 50° across). Its action names
  /// the unit itself, and the spot.
  case cone(spread: Int)
  /// A line (0.0.96) `width`
  /// centimetres wide from the unit
  /// using it toward a spot, out to its
  /// reach or the first wall in its
  /// way, which stops it: every foe up
  /// in it. Its action names the unit
  /// itself, and the spot.
  case line(width: Int)
}

extension Battle {
  /// The foes up that `chosen`, aimed
  /// around, catches when `mover` uses it
  /// from `spot`: each it reaches
  /// (`reaches`: in range and in sight),
  /// in list order.
  func swept(
    _ chosen: Ability,
    from spot: Point,
    by mover: BattleUnit
  ) -> [BattleUnit] {
    units.filter {
      $0.isUp && $0.side != mover.side
        && reaches(
          chosen,
          from: spot,
          by: mover,
          to: $0
        )
    }
  }

  /// `ability`, aimed around, lands on
  /// every foe `actor` catches, each as
  /// a hit of its own (a dodge, the
  /// angle, a push, a drain), said in the
  /// log first. No bodyguard steps in
  /// front of it, and its own splash, if
  /// it had one, is left out.
  mutating func sweep(
    _ ability: Ability,
    from actor: Int
  ) {
    let mover = units[actor]
    let all = swept(
      ability, from: mover.place, by: mover
    )
    for unit in all {
      log.append(.splashes(Struck(
        name: unit.unit.name, id: unit.id
      )))
      land(
        ability,
        on: unit.id,
        from: actor,
        splashes: false
      )
    }
  }

  /// What the log calls the target of
  /// `chosen` used as `action`: its
  /// name; aimed around, everyone
  /// caught; aimed at a spot, the patch
  /// of ground there, or "the ground";
  /// a cone or a line, everyone in it.
  func aimName(
    _ chosen: Ability,
    _ action: Action
  ) -> String {
    switch chosen.aim {
    case .unit:
      name(of: action.target)
    case .around:
      "all in reach"
    case .blast:
      action.spot
        .flatMap(arena.ground(at:))?
        .name ?? "the ground"
    case .cone, .line:
      "all in its path"
    }
  }

  /// The units up that `mover` walks
  /// `ability` toward: those it can be
  /// used on, or, aimed around or at a
  /// spot, the foes.
  func marks(
    of ability: Ability,
    by mover: BattleUnit
  ) -> [BattleUnit] {
    units.filter {
      guard $0.isUp else {
        return false
      }
      guard ability.aim != .unit else {
        return isTarget(
          $0, of: ability, by: mover
        )
      }
      return $0.side != mover.side
    }
  }
}

extension Battle {
  /// `chosen`, not aimed at one target,
  /// if `mover` (who can pay for it) can
  /// use it as `action` from `spot`: by
  /// how it's aimed.
  func check(
    area chosen: Ability,
    _ action: Action,
    by mover: BattleUnit,
    at spot: Point
  ) throws(Mistake) -> Ability {
    switch chosen.aim {
    case .blast:
      try check(
        blast: chosen,
        at: action.spot,
        by: mover,
        from: spot
      )
    case .cone, .line:
      try check(
        shape: chosen,
        toward: action.spot,
        by: mover,
        from: spot
      )
    case .unit, .around:
      try check(
        around: chosen, by: mover, at: spot
      )
    }
  }

  /// `chosen`, aimed around, if `mover`
  /// (who can pay for it) would catch
  /// anyone with it from `spot`.
  func check(
    around chosen: Ability,
    by mover: BattleUnit,
    at spot: Point
  ) throws(Mistake) -> Ability {
    let all = swept(
      chosen, from: spot, by: mover
    )
    guard !all.isEmpty else {
      throw .outOfReach
    }
    return chosen
  }
}

extension Battle {
  /// The walk into reach for ability
  /// `ability` on `target`
  /// (`approach`); aimed around, the walk
  /// that catches the nearest foe it can
  /// this turn, else toward the nearest.
  func advance(
    _ ability: Int,
    on target: Int,
    by mover: BattleUnit
  ) -> Turn {
    let chosen = mover.unit
      .abilities[ability]
    guard chosen.aim == .around else {
      return approach(
        ability, on: target, by: mover
      )
    }
    let ways = Ways()
    let gap = { (foe: BattleUnit) in
      mover.place.squared(to: foe.place)
    }
    let turns = marks(of: chosen, by: mover)
      .sorted { gap($0) < gap($1) }
      .map {
        option(
          ability,
          toward: $0,
          by: mover,
          ways: ways
        ).turn
      }
    let first = turns.first {
      $0.action != nil
    }
    return first ?? turns.first ?? Turn()
  }
}

extension Battle {
  /// The battle partway through `turn`:
  /// after its first move, its opening
  /// bonus actions and its main action,
  /// each if it can be done,
  /// before its bonus actions and its
  /// end.
  func partway(_ turn: Turn) -> Self {
    var mid = self
    if let spot = turn.before {
      try? mid.move(to: spot)
    }
    guard mid.next == next else {
      return mid
    }
    for open in turn.opens {
      try? mid.use(open)
    }
    if let action = turn.action {
      try? mid.use(action)
    }
    return mid
  }
}
