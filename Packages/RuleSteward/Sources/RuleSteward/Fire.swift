/// Burning ground: it burns whoever comes
/// onto it, walking or pushed, and whoever
/// ends a turn on it (from 0.0.90; before,
/// only the end, so a push onto the vents
/// did nothing: the foe walked off).
extension Ground {
  /// The first spot on it, going straight
  /// from `start` (off it) to `end`, a
  /// spot every 5 cm; none if it's never
  /// on it (a corner grazed by less
  /// doesn't count).
  func entry(
    from start: Point,
    to end: Point
  ) -> Point? {
    let long = Geometry.rootUp(
      start.squared(to: end)
    )
    let steps = stride(
      from: 5, to: long, by: 5
    )
    return (Array(steps) + [long]).lazy
      .map { start.toward(end, by: $0) }
      .first(where: contains)
  }
}

extension Arena {
  /// The burning patches a straight walk
  /// from `start` to `end` comes onto,
  /// each where it does, in the order
  /// walked. Not the one it starts on.
  func fires(
    from start: Point,
    to end: Point
  ) -> [(ground: Ground, spot: Point)] {
    grounds.filter {
      $0.power > 0 && !$0.contains(start)
    }
    .compactMap { patch in
      patch.entry(from: start, to: end)
        .map { (patch, $0) }
    }
    .sorted {
      $0.spot.squared(to: start)
        < $1.spot.squared(to: start)
    }
  }

  /// The same for a walk along `legs`.
  func fires(
    from start: Point,
    along legs: [Point]
  ) -> [(ground: Ground, spot: Point)] {
    zip([start] + legs, legs).flatMap {
      fires(from: $0, to: $1)
    }
  }
}

public extension Battle {
  /// Whether fire on the way would knock
  /// the unit on turn out, walking to
  /// `spot`: its turn ends there, before
  /// it does anything more.
  func falls(walkingTo spot: Point) -> Bool {
    var after = self
    try? after.move(to: spot)
    return after.next != next
  }
}

extension Battle {
  /// Unit `id` goes along `legs`, each
  /// burning patch it comes onto burning
  /// it. If that knocks it out it falls
  /// there, and goes no further.
  mutating func cross(
    _ id: Int,
    along legs: [Point]
  ) {
    let fires = arena.fires(
      from: units[id].place, along: legs
    )
    for fire in fires where units[id].isUp {
      units[id].place = fire.spot
      burn(id, on: fire.ground)
    }
    for spot in legs.suffix(1)
    where units[id].isUp {
      units[id].place = spot
    }
  }

  /// Burns unit `id`, its turn ending, if
  /// it stands on burning ground. Logs
  /// the win if that ends the battle.
  mutating func scorch(_ id: Int) {
    guard let ground = arena.ground(
      at: units[id].place
    ), ground.power > 0 else {
      return
    }
    burn(id, on: ground)
    if let side = winner {
      log.append(.wins(side))
    }
  }

  /// `ground` burns unit `id`: its power,
  /// by the battle's intensity, as a burn
  /// through its layers, past any ward
  /// (that's for attacks).
  private mutating func burn(
    _ id: Int,
    on ground: Ground
  ) {
    log.append(.burns(
      units[id].unit.name,
      ground: ground.name
    ))
    let fire = Ability(
      ground.name,
      power: ground.power,
      kind: .burn,
      discipline: .fire
    )
    strike(
      id,
      by: intensity.scaled(ground.power),
      with: fire,
      soaks: false
    )
  }
}
