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
  /// cosine), from whole numbers alone:
  /// `facing` as its smallest step and
  /// one root of the two lengths
  /// squared, so it hangs on the way
  /// faced, not how long `facing` is
  /// (Dot's review). 0 with no direction
  /// to go by.
  static func rear(
    facing way: Point,
    offset: Point
  ) -> Int {
    let facing = ray(way)
    let length = Geometry.rootUp(
      (facing.x * facing.x
        + facing.y * facing.y)
        * (offset.x * offset.x
          + offset.y * offset.y)
    )
    guard length > 0 else {
      return 0
    }
    let dot = facing.x * offset.x
      + facing.y * offset.y
    return (length - dot) * 50 / length
  }
}

extension Rules {
  /// `step` as the smallest whole step
  /// the same way; (0, 0) as it is.
  static func ray(_ step: Point) -> Point {
    let most = divisor(
      abs(step.x), abs(step.y)
    )
    guard most > 0 else {
      return step
    }
    return Point(
      x: step.x / most, y: step.y / most
    )
  }

  /// The greatest common divisor of
  /// `first` and `second`.
  private static func divisor(
    _ first: Int, _ second: Int
  ) -> Int {
    second == 0 ? first
      : divisor(second, first % second)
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
  /// Turns unit `id`, on turn, toward
  /// `spot` as it walks or strikes there,
  /// unless it chose a way to face this
  /// turn, as its figure turns (0.0.57's
  /// notes: the arrow kept the way it
  /// faced till the turn ended). It ends
  /// its turn facing the nearest foe all
  /// the same, so nothing else changes.
  mutating func look(
    _ id: Int,
    toward spot: Point
  ) {
    if progress?.faced != true {
      turn(id, toward: spot)
    }
  }

  /// The same, as it arrives walking from
  /// `start`: on along that way.
  mutating func look(
    _ id: Int,
    from start: Point
  ) {
    let place = units[id].place
    look(id, toward: Point(
      x: 2 * place.x - start.x,
      y: 2 * place.y - start.y
    ))
  }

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

  /// Turns unit `id` to face `spot`, as
  /// the smallest whole step along that
  /// ray, so one way to face is always
  /// the same `facing` however far the
  /// spot (Dot's review);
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
    let ray = Rules.ray(now)
    units[id].facing = ray
    let across = was.x * ray.y
      - was.y * ray.x
    let along = was.x * ray.x
      + was.y * ray.y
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
