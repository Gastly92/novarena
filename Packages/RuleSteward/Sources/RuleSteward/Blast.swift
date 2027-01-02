/// Skills aimed at a spot (0.0.95):
/// empty ground or not, they land on
/// every foe near it.
extension Battle {
  /// `chosen`, aimed at a spot, if
  /// `mover` (who can pay for it) can
  /// use it on `aim` from `spot`: a
  /// spot inside the arena, within its
  /// reach (measured to the spot as to
  /// a unit of no size, `inRange`) and
  /// in sight. Nobody need be there.
  func check(
    blast chosen: Ability,
    at aim: Point?,
    by mover: BattleUnit,
    from spot: Point
  ) throws(Mistake) -> Ability {
    guard let aim,
      arena.encloses(aim, radius: 0)
    else { throw .badTarget }
    guard inRange(
      chosen, from: spot, by: mover, at: aim
    ) else { throw .outOfReach }
    guard sees(from: spot, to: aim) else {
      throw .unseen
    }
    return chosen
  }

  /// The foes of `mover` up that a
  /// blast of `radius` at `spot`
  /// catches: each within the radius of
  /// the spot, edge to edge, in list
  /// order, whatever stands between (a
  /// blast goes round a wall).
  func caught(
    within radius: Int,
    of spot: Point,
    by mover: BattleUnit
  ) -> [BattleUnit] {
    units.filter {
      let reach = radius
        + $0.unit.size.radius
      return $0.isUp && $0.side != mover.side
        && $0.place.squared(to: spot)
        <= reach * reach
    }
  }

  /// `ability`, aimed at `spot`, lands
  /// there: the ground under the spot
  /// reacts to its kind, anyone on it
  /// or not (`react(at:to:)`), then
  /// everyone caught takes it, each as
  /// a hit of its own (a dodge, the
  /// angle from `actor`, a push, a
  /// drain), said in the log first. As
  /// a sweep: no bodyguard steps in
  /// front of it.
  mutating func blast(
    _ ability: Ability,
    within radius: Int,
    of spot: Point,
    from actor: Int
  ) {
    react(at: spot, to: ability.kind)
    let all = caught(
      within: radius,
      of: spot,
      by: units[actor]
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
}

public extension Battle {
  /// The next unit's turn for using
  /// `ability`, one aimed at a spot, on
  /// `spot`: from where it stands if it
  /// reaches; else walking straight
  /// toward it, just into reach, as
  /// near that as it can stop this turn
  /// (`reachable`), with the action if
  /// it reaches from there, without if
  /// not. None once it's over.
  func approach(
    _ ability: Int,
    at spot: Point
  ) -> Turn? {
    guard let mover = try? ready() else {
      return nil
    }
    let action = Action(
      ability, on: mover.id, at: spot
    )
    let reaches = { (from: Point) in
      (try? check(
        action, by: mover, at: from
      )) != nil
    }
    if reaches(mover.place) {
      return Turn(action: action)
    }
    let all = mover.unit.abilities
    guard all.indices.contains(ability)
    else { return Turn() }
    let limit = all[ability].reach.limit(
      from: mover.unit.size.radius, to: 0
    )
    let stop = reachable(
      toward: spot.toward(
        mover.place, by: limit - 2
      )
    )
    guard let stop, stop != mover.place
    else { return Turn() }
    return Turn(
      before: stop,
      action: reaches(stop) ? action : nil
    )
  }
}

/// Where a mind aims a blast, and what
/// it does there.
struct BlastPick {
  /// The spot; none if it reaches none
  /// that catches anyone.
  var spot: Point?
  /// What it does to everyone caught.
  var amount = 0
}

extension Battle {
  /// The spot `mover`, standing at
  /// `stand`, would aim its ability at
  /// `index`, a blast of `radius`, at:
  /// of the foes' places, the spots
  /// halfway between each two, and the
  /// nearest spots that still catch
  /// each foe (in sight when a wall
  /// hides the foe), each pulled
  /// toward `stand` into its reach,
  /// the one it can use it on
  /// that does the most to everyone
  /// caught (`amount`, of each); the
  /// first on a tie.
  func blastSpot(
    _ index: Int,
    within radius: Int,
    by mover: BattleUnit,
    from stand: Point,
    amount: (BattleUnit) -> Int
  ) -> BlastPick {
    let chosen = mover.unit.abilities[index]
    let limit = chosen.reach.limit(
      from: mover.unit.size.radius, to: 0
    )
    let foes = units.filter {
      $0.isUp && $0.side != mover.side
    }
    let places = foes.map(\.place)
    let nears = foes.map {
      let short = radius
        + $0.unit.size.radius - 2
      return $0.place.toward(
        stand, by: short
      )
    }
    let ids = places.indices
    let pairs = ids.flatMap { one in
      ids.filter { $0 > one }.map {
        places[one].midway(places[$0])
      }
    }
    var best = BlastPick()
    for place in places + pairs + nears {
      let gap = Geometry.rootUp(
        stand.squared(to: place)
      )
      let spot = place.toward(
        stand, by: max(gap - limit + 2, 0)
      )
      let action = Action(
        index, on: mover.id, at: spot
      )
      guard (try? check(
        action, by: mover, at: stand
      )) != nil else { continue }
      let total = caught(
        within: radius, of: spot, by: mover
      )
      .map(amount)
      .reduce(0, +)
      if total > best.amount {
        best = BlastPick(
          spot: spot, amount: total
        )
      }
    }
    return best
  }
}

extension Point {
  /// The spot halfway to `other`.
  func midway(_ other: Self) -> Self {
    Self(
      x: (x + other.x) / 2,
      y: (y + other.y) / 2
    )
  }
}
