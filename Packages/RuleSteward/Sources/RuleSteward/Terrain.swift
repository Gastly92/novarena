/// What a patch of ground does to those on
/// it.
public enum Footing: Sendable, Equatable {
  /// Slow going (mud, deep water): walking
  /// across costs this percent of the
  /// usual movement.
  case rough(Int)
  /// Burning (vents, embers): a unit
  /// ending its turn on it takes a burn
  /// of this power, before layers.
  case burning(Int)
  /// Raised this many centimetres (a
  /// platform, a rampart): climbing on
  /// costs that much more movement, and
  /// large units can't (`Height.swift`).
  case raised(Int)
  /// A roof at this height. Walkers use
  /// ladders on its west and east sides.
  case tower(Int)
  /// Nothing, as plain ground: a patch
  /// that only does something once it
  /// changes (reeds that can burn).
  case plain
}

/// A patch of ground: a rectangle in whole
/// centimetres from its top left corner,
/// which units walk on (unlike a wall).
/// Where a unit's middle is says what it
/// stands on. Patches don't overlap.
public struct Ground: Sendable, Equatable {
  /// Its left side.
  public let x: Int
  /// Its top side.
  public let y: Int
  /// Left to right.
  public let width: Int
  /// Top to bottom.
  public let height: Int
  /// What the log and screen call it.
  public let name: String
  /// What it does.
  public let footing: Footing
  /// What it turns into when a hit of
  /// some kind lands on a unit standing
  /// on it (`Reacting.swift`).
  public let changes: [Change]

  /// A patch.
  public init(
    x: Int,
    y: Int,
    width: Int,
    height: Int,
    name: String,
    footing: Footing,
    changes: [Change] = []
  ) {
    self.x = x
    self.y = y
    self.width = width
    self.height = height
    self.name = name
    self.footing = footing
    self.changes = changes
  }

  /// Whether `point` is on it.
  public func contains(
    _ point: Point
  ) -> Bool {
    (x...x + width).contains(point.x)
      && (y...y + height).contains(point.y)
  }

  /// What walking across it costs, in
  /// percent of the usual.
  var pace: Int {
    if case let .rough(percent) = footing {
      return percent
    }
    return 100
  }

  /// How much of the straight line from
  /// `start` to `end` lies on it, in
  /// centimetres, rounded down: the line
  /// clipped to its sides, each end a
  /// fraction of the way along.
  func span(
    from start: Point,
    to end: Point
  ) -> Int {
    // From `low` to `high` along the line,
    // each a fraction (top, bottom).
    var low = (0, 1)
    var high = (1, 1)
    let sides = [
      (start.x, end.x - start.x, x, width),
      (start.y, end.y - start.y, y, height),
    ]
    for (from, run, edge, size) in sides {
      if run == 0 {
        guard (edge...edge + size)
          .contains(from)
        else { return 0 }
        continue
      }
      // Where the line meets each side.
      var near = (edge - from, run)
      var far = (edge + size - from, run)
      if run < 0 {
        near = (from - edge - size, -run)
        far = (from - edge, -run)
      }
      if near.0 * low.1 > low.0 * near.1 {
        low = near
      }
      if far.0 * high.1 < high.0 * far.1 {
        high = far
      }
    }
    let inside = high.0 * low.1
      - low.0 * high.1
    guard inside > 0 else {
      return 0
    }
    let length = Geometry.rootUp(
      start.squared(to: end)
    )
    return length * inside
      / (high.1 * low.1)
  }
}

public extension Change {
  /// Reeds catching fire from a burn:
  /// they burn for three rounds (300 to
  /// whoever ends a turn in them), then
  /// they're ash.
  static let alight = Self(
    on: .burn,
    to: "Burning reeds",
    footing: .burning(300),
    lasts: 300,
    after: "Ash"
  )
}

public extension Arena {
  /// The 15 by 8 m arena with the
  /// pillars, a bog of mud between them
  /// (double the movement to cross),
  /// reeds either side of it (a burn
  /// landing on someone in them sets
  /// them alight) and fire vents above
  /// and below it (a burn of 600 to
  /// whoever ends a turn on them),
  /// mirrored both ways.
  static let fen = Self(
    width: 1500,
    height: 800,
    walls: pillars.walls,
    grounds: [
      Ground(
        x: 650,
        y: 250,
        width: 200,
        height: 300,
        name: "Bog",
        footing: .rough(200)
      ),
    ] + [490, 860].map {
      Ground(
        x: $0,
        y: 250,
        width: 150,
        height: 300,
        name: "Reeds",
        footing: .plain,
        changes: [.alight]
      )
    } + [40, 660].map {
      Ground(
        x: 675,
        y: $0,
        width: 150,
        height: 100,
        name: "Vents",
        footing: .burning(600)
      )
    }
  )

  /// The patch under `point`; none on
  /// plain ground.
  func ground(at point: Point) -> Ground? {
    grounds.first { $0.contains(point) }
  }
}

extension Arena {
  /// Whether `point` is on burning ground.
  func burns(_ point: Point) -> Bool {
    if case .burning = ground(at: point)?
      .footing {
      return true
    }
    return false
  }

  /// What walking across `point` costs,
  /// in percent of the usual.
  func pace(at point: Point) -> Int {
    ground(at: point)?.pace ?? 100
  }

  /// What walking straight from `start` to
  /// `end` costs of a unit's movement:
  /// its length, rounded up, more for the
  /// stretches across rough ground
  /// (rounded down), and each platform's
  /// height for climbing onto it
  /// (`climb`).
  func walk(
    from start: Point,
    to end: Point
  ) -> Int {
    grounds.reduce(
      Geometry.rootUp(start.squared(to: end))
    ) {
      $0 + $1.span(from: start, to: end)
        * ($1.pace - 100) / 100
        + $1.climb(from: start, to: end)
    }
  }
}

extension Battle {
  /// Burns unit `id` if it stands on
  /// burning ground: the ground's power,
  /// by the round's intensity, as a burn
  /// through its layers, past any ward
  /// (that's for attacks). Logs the
  /// win if that ends the battle.
  mutating func scorch(_ id: Int) {
    let place = units[id].place
    guard let ground = arena.ground(
      at: place
    ), case let .burning(power) =
      ground.footing
    else { return }
    log.append(.burns(
      units[id].unit.name,
      ground: ground.name
    ))
    let fire = Ability(
      ground.name,
      power: power,
      kind: .burn,
      discipline: .fire
    )
    strike(
      id,
      by: intensity.scaled(power),
      with: fire,
      soaks: false
    )
    if let side = winner {
      log.append(.wins(side))
    }
  }
}
