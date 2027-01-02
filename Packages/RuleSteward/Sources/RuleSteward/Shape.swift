/// Skills aimed along a way (0.0.96): a
/// cone or a line from the unit using
/// it toward a spot, out to its reach.
extension Aim {
  /// Whether it's a cone or a line.
  var isShape: Bool {
    switch self {
    case .cone, .line:
      true
    case .unit, .around, .blast:
      false
    }
  }
}

extension Battle {
  /// `chosen`, a cone or a line, if
  /// `mover` (who can pay for it) can
  /// use it toward `aim` from `spot`: a
  /// spot inside the arena, not where
  /// it stands (it gives the way, so
  /// it needn't be in reach or in
  /// sight), with someone caught.
  func check(
    shape chosen: Ability,
    toward aim: Point?,
    by mover: BattleUnit,
    from spot: Point
  ) throws(Mistake) -> Ability {
    guard let aim,
      Self.way(from: spot, to: aim) != nil,
      arena.encloses(aim, radius: 0)
    else { throw .badTarget }
    let all = shaped(
      chosen,
      toward: aim,
      from: spot,
      by: mover
    )
    guard !all.isEmpty else {
      throw .outOfReach
    }
    return chosen
  }

  /// The way from `spot` to `aim` on the
  /// ground, as its smallest whole
  /// step; none if they're one spot.
  static func way(
    from spot: Point,
    to aim: Point
  ) -> Point? {
    let step = Rules.ray(Point(
      x: aim.x - spot.x, y: aim.y - spot.y
    ))
    return step == Point(x: 0, y: 0)
      ? nil : step
  }

  /// How far `chosen`, a cone or a
  /// line, goes out from `mover`'s
  /// middle: its reach, as to a spot.
  func length(
    of chosen: Ability,
    by mover: BattleUnit
  ) -> Int {
    chosen.reach.limit(
      from: mover.unit.size.radius, to: 0
    )
  }

  /// The foes of `mover` up that
  /// `chosen`, a cone or a line used
  /// from `stand` toward `aim`, catches,
  /// in list order (`inCone`, `inLine`);
  /// none for any other, or with no
  /// way to go by.
  func shaped(
    _ chosen: Ability,
    toward aim: Point,
    from stand: Point,
    by mover: BattleUnit
  ) -> [BattleUnit] {
    guard let way = Self.way(
      from: stand, to: aim
    ) else { return [] }
    let foes = units.filter {
      $0.isUp && $0.side != mover.side
    }
    switch chosen.aim {
    case let .cone(spread):
      return foes.filter {
        reaches(
          chosen,
          from: stand,
          by: mover,
          to: $0
        ) && Self.inCone(
          $0, of: spread, from: stand, way
        )
      }
    case let .line(width):
      let end = lineEnd(
        chosen,
        along: way,
        from: stand,
        by: mover
      )
      return foes.filter {
        Self.inLine(
          $0, of: width, from: stand, to: end
        )
      }
    case .unit, .around, .blast:
      return []
    }
  }

  /// Whether `unit` is in a cone from
  /// `stand` along `way` that widens, to
  /// each side, by `spread` centimetres
  /// for every 100 out: ahead of
  /// `stand`, and no further to the
  /// side than that, edge to edge. How
  /// far out is the skill's reach
  /// (`reaches`: in range and in
  /// sight), not measured here.
  static func inCone(
    _ unit: BattleUnit,
    of spread: Int,
    from stand: Point,
    _ way: Point
  ) -> Bool {
    let across = unit.place.x - stand.x
    let down = unit.place.y - stand.y
    let ahead = across * way.x + down * way.y
    let aside = abs(
      across * way.y - down * way.x
    )
    let step = Geometry.rootUp(
      way.x * way.x + way.y * way.y
    )
    let radius = unit.unit.size.radius
    return ahead > 0
      && aside * 100
      <= ahead * spread + radius * step * 100
  }

  /// Where a line of `chosen` from
  /// `stand` along `way` ends: as far
  /// as it reaches (`length`), or short
  /// of the first standing wall in its
  /// way, which stops it (the furthest
  /// spot along it that `stand` sees).
  func lineEnd(
    _ chosen: Ability,
    along way: Point,
    from stand: Point,
    by mover: BattleUnit
  ) -> Point {
    let most = length(of: chosen, by: mover)
    let far = Point(
      x: stand.x + way.x * most,
      y: stand.y + way.y * most,
      z: stand.z
    )
    var low = 0
    var high = most + 1
    // The furthest it sees: sight
    // along one line only gets
    // blocked, never cleared.
    while high - low > 1 {
      let middle = (low + high) / 2
      let spot = stand.toward(
        far, by: middle
      )
      if sees(from: stand, to: spot) {
        low = middle
      } else {
        high = middle
      }
    }
    return stand.toward(far, by: low)
  }

  /// Whether `unit` is in a line
  /// `width` centimetres wide from
  /// `stand` to `end`: within half the
  /// width of the nearest spot on it,
  /// edge to edge.
  static func inLine(
    _ unit: BattleUnit,
    of width: Int,
    from stand: Point,
    to end: Point
  ) -> Bool {
    let long = Geometry.rootUp(
      stand.squared(to: end)
    )
    let ahead = (unit.place.x - stand.x)
      * (end.x - stand.x)
      + (unit.place.y - stand.y)
      * (end.y - stand.y)
    let along = long > 0
      ? max(ahead, 0) / long : 0
    let near = stand.toward(end, by: along)
    let reach = width / 2
      + unit.unit.size.radius
    return unit.place.squared(to: near)
      <= reach * reach
  }

  /// `ability`, a cone or a line toward
  /// `spot`, lands on everyone `actor`
  /// catches, each as a hit of its own
  /// (a dodge, the angle, a push, a
  /// drain), said in the log first. As
  /// a sweep: no bodyguard steps in
  /// front of it.
  mutating func shape(
    _ ability: Ability,
    toward spot: Point,
    from actor: Int
  ) {
    let mover = units[actor]
    let all = shaped(
      ability,
      toward: spot,
      from: mover.place,
      by: mover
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
