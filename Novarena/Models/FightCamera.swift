import RuleSteward

/// The arena's camera, drags that pan it,
/// and opening a unit's card.
extension Fight {
  /// The spot the arena shows in its
  /// middle: where it was panned to, while
  /// the unit on turn (a foe too, as it
  /// acts) stands where it did then; else
  /// that unit, so the camera follows it;
  /// with none, the arena's middle.
  var centre: Point {
    let focus = actor?.place
    if let panned, pannedFrom == focus {
      return panned
    }
    let arena = battle.arena
    return focus ?? Point(
      x: arena.width / 2,
      y: arena.height / 2
    )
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
  func grabs(_ point: Point) -> Bool {
    guard showsRange, let actor else {
      return false
    }
    let mine = Self.covers(
      actor, point, by: 30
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

  /// Opens unit `id`'s card.
  func inspect(_ id: Int) {
    inspected = id
    showsCard = true
  }

  /// Opens the card of the unit at
  /// `point` (up or knocked out, give or
  /// take 30 cm), if there's one there.
  func inspect(at point: Point) {
    let unit = battle.units.first {
      Self.covers($0, point, by: 30)
    }
    if let unit {
      inspect(unit.id)
    }
  }
}

/// Which card Info opens.
extension Fight {
  /// The unit last picked, else the unit
  /// on turn, else the first.
  var card: Int {
    inspected ?? actor?.id ?? 0
  }

  /// Opens the card (`card`).
  func openCard() {
    inspect(card)
  }
}
