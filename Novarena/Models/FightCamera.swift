import RuleSteward

/// The arena's camera, drags that pan it,
/// and opening a unit's card.
extension Fight {
  /// The spot the arena shows in its
  /// middle: the arena's middle while the
  /// matchup opens the battle (`opening`);
  /// else where it was panned to, if it
  /// still is (`follow`); else the unit
  /// on turn (a foe too, as it acts), so
  /// the camera follows it; with none,
  /// the arena's middle.
  var centre: Point {
    let arena = battle.arena
    let middle = Point(
      x: arena.width / 2,
      y: arena.height / 2
    )
    guard !opening else {
      return middle
    }
    return panned ?? actor?.place ?? middle
  }

  /// After any change to the battle: once
  /// the unit on turn has moved, or
  /// another's turn has begun, the camera
  /// follows it again, and the pan is
  /// forgotten, so it can't come back if
  /// the unit returns to that spot.
  func follow() {
    if actor?.place != pannedFrom {
      forgetPan()
    }
  }

  /// This fight, opening on the matchup:
  /// for a screen that shows it first.
  func onMatchup() -> Fight {
    opening = true
    return self
  }

  /// Closes the matchup that opens the
  /// battle: the camera goes from the
  /// arena's middle to the first unit.
  func open() {
    opening = false
    motion.focus(centre)
  }

  /// Forgets where the arena was panned
  /// to (on a fresh start too).
  func forgetPan() {
    panned = nil
    pannedFrom = nil
  }

  /// Pans the arena to show `spot` in its
  /// middle.
  func pan(to spot: Point) {
    panned = spot
    pannedFrom = actor?.place
  }

  /// Whether a drag starting at `point`
  /// moves the planned spot rather than
  /// panning: it starts on the unit on
  /// turn or its ghost (give or take 30
  /// cm), while it can plan a move (Move
  /// on, or a skill picked).
  func grabs(
    _ point: Point,
    feet: [Int: Point] = [:]
  ) -> Bool {
    guard showsRange, let actor else {
      return false
    }
    let mine = Self.covers(
      actor, point, by: 30, feet: feet
    )
    guard !mine, let ghost else {
      return mine
    }
    let reach = actor.unit.size.radius + 30
    let across = point.x - ghost.x
    let down = point.y - ghost.y
    return across * across + down * down
      <= reach * reach
  }

  /// Whether a drag starting on `hit`
  /// moves the planned spot: on where the
  /// unit on turn stands, or on the floor
  /// as `grabs(_:)` says.
  func grabs(
    on hit: ArenaCamera.Hit,
    feet: [Int: Point] = [:]
  ) -> Bool {
    switch hit {
    case let .unit(id, _):
      id == actor?.id && showsRange
    case let .floor(spot):
      grabs(spot, feet: feet)
    }
  }

  /// Opens unit `id`'s card.
  func inspect(_ id: Int) {
    inspected = id
    carded = nil
    showsCard = true
  }

  /// Opens the card of the unit at
  /// `point` (up or knocked out): the one
  /// whose circle it's in, else one within
  /// 30 cm, if there's one there. A hold
  /// on a unit's circle opens its card,
  /// though a neighbour's is within 30 cm.
  func inspect(
    at point: Point,
    feet: [Int: Point] = [:]
  ) {
    let units = battle.units
    let held = units.first {
      Self.covers(
        $0, point, by: 0, feet: feet
      )
    } ?? units.first {
      Self.covers(
        $0, point, by: 30, feet: feet
      )
    }
    if let held {
      inspect(held.id)
    }
  }
}

/// Which card is up, and which Status
/// opens.
extension Fight {
  /// The unit Status opened the card of,
  /// else the unit last picked, else the
  /// unit on turn, else the first.
  var card: Int {
    carded ?? inspected ?? actor?.id ?? 0
  }

  /// Opens the card of the unit last
  /// picked, else the unit on turn's,
  /// else the first's.
  func openCard() {
    carded = nil
    inspect(card)
  }
}
