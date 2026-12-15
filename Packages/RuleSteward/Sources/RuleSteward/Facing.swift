/// How a blow's place on its target's
/// circle changes it (D4). There are no
/// fixed sides: each ability says, by a
/// formula over `Rules.rear` (0 where the
/// target faces, 100 straight behind).
public enum Angle: Sendable, Equatable {
  /// Up to this many percent more, rising
  /// smoothly the further round from the
  /// target's front it lands, the whole of
  /// it straight behind (a sword swing).
  case sweep(Int)
  /// This many percent more on the
  /// target's back: the third of its
  /// circle opposite its facing (`rear` at
  /// least `Rules.back`); nothing more
  /// elsewhere.
  case backstab(Int)

  /// The extra, in percent, for a blow
  /// that lands `rear` round.
  public func extra(rear: Int) -> Int {
    switch self {
    case let .sweep(most):
      most * rear / 100
    case let .backstab(more):
      rear >= Rules.back ? more : 0
    }
  }
}

extension Rules {
  /// Where a target's back starts, in
  /// `rear`: 120° either way from its
  /// facing, the third of its circle
  /// behind it.
  static let back = 75

  /// How far round from `facing` (a
  /// direction on the ground) a blow
  /// from `offset` (its attacker's place
  /// less its target's) lands: 0 dead
  /// ahead, 50 square on a side, 100
  /// straight behind, rising smoothly
  /// with the angle (half of one less its
  /// cosine), from whole numbers alone.
  /// 0 with no direction to go by.
  static func rear(
    facing: Point,
    offset: Point
  ) -> Int {
    let length = Geometry.rootUp(
      facing.x * facing.x
        + facing.y * facing.y
    ) * Geometry.rootUp(
      offset.x * offset.x
        + offset.y * offset.y
    )
    guard length > 0 else {
      return 0
    }
    let dot = facing.x * offset.x
      + facing.y * offset.y
    return (length - dot) * 50 / length
  }
}

public extension Battle {
  /// How far round from `target`'s front
  /// a blow from `spot` lands
  /// (`Rules.rear`).
  func rear(
    of target: Int,
    from spot: Point
  ) -> Int {
    let unit = units[target]
    return Rules.rear(
      facing: unit.facing,
      offset: Point(
        x: spot.x - unit.place.x,
        y: spot.y - unit.place.y
      )
    )
  }

  /// The extra, in percent, `ability`
  /// does on `target` from `spot`, by
  /// where on its circle it lands; 0 if
  /// it doesn't care.
  func extra(
    _ ability: Ability,
    on target: Int,
    from spot: Point
  ) -> Int {
    ability.angle?.extra(
      rear: rear(of: target, from: spot)
    ) ?? 0
  }

  /// Turns the unit on turn to face
  /// `spot`: free, at any point in its
  /// turn, and as often as it likes. Its
  /// own spot gives no way to face, so it
  /// keeps the way it faced.
  mutating func face(
    _ spot: Point
  ) throws(Mistake) {
    let mover = try ready()
    begin(mover)
    turn(
      mover.id, toward: spot, chosen: true
    )
    progress?.faced = true
  }
}

extension Battle {
  /// Turns unit `id` to the nearest foe
  /// still up, if any: where everyone
  /// starts, and where a unit that didn't
  /// choose ends its turn facing.
  mutating func faceFoe(_ id: Int) {
    let unit = units[id]
    let foe = units
      .filter {
        $0.isUp && $0.side != unit.side
      }
      .min {
        unit.place.squared(to: $0.place)
          < unit.place.squared(to: $1.place)
      }
    if let foe {
      turn(id, toward: foe.place)
    }
  }

  /// Turns unit `id` to face `spot`;
  /// `chosen`, it's logged if that's a
  /// new way to face (a turn to the
  /// nearest foe isn't: every turn would
  /// say so). Its own spot leaves it as
  /// it was.
  private mutating func turn(
    _ id: Int,
    toward spot: Point,
    chosen: Bool = false
  ) {
    let was = units[id].facing
    let place = units[id].place
    let now = Point(
      x: spot.x - place.x,
      y: spot.y - place.y
    )
    guard now.x != 0 || now.y != 0 else {
      return
    }
    units[id].facing = now
    let across = was.x * now.y
      - was.y * now.x
    let along = was.x * now.x
      + was.y * now.y
    let turned = across != 0 || along <= 0
    let there = units.first {
      $0.isUp && $0.place == spot
    }
    if turned, chosen {
      log.append(.turns(
        units[id].unit.name,
        toward: there?.unit.name
          ?? "\(spot)"
      ))
    }
  }
}
