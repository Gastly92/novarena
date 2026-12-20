/// Height: platforms raise those on them.
/// A unit's height is its ground's, never
/// stored: places stay flat, and reach
/// counts the difference (`inRange`).
extension Ground {
  /// How far up it raises those on it, in
  /// centimetres; 0 unless raised.
  public var rise: Int {
    switch footing {
    case let .raised(height),
      let .tower(height):
      height
    case .rough, .burning, .plain:
      0
    }
  }

  /// What the straight line from `start`
  /// to `end` pays to climb onto it: its
  /// rise if the line gets on it from off
  /// it, else nothing.
  func climb(
    from start: Point,
    to end: Point
  ) -> Int {
    let onto = contains(end)
      || span(from: start, to: end) > 0
    return onto && !contains(start)
      ? rise : 0
  }
}

extension Arena {
  /// How far up the ground at `point` is.
  func rise(at point: Point) -> Int {
    ground(at: point)?.rise ?? 0
  }
}

/// What walking onto a spot of the grid
/// costs: its pace, in percent of the
/// usual (100 or more), and its height,
/// which climbing onto costs.
struct Footstep: Equatable {
  /// In percent of the usual.
  let pace: Int
  /// In centimetres.
  let rise: Int

  /// Plain, flat ground.
  static let plain = Self(
    pace: 100, rise: 0
  )
}

extension Size {
  /// Whether a unit this big can climb
  /// onto raised ground: not if large or
  /// bigger.
  var climbs: Bool {
    radius < Self.large.radius
  }
}

public extension Arena {
  /// The 15 by 8 m arena with two
  /// ramparts, 2 by 1.5 m and a metre up,
  /// between the sides, near the top and
  /// bottom walls, mirrored both ways:
  /// climbing on costs a metre of
  /// movement, and large units can't.
  static let ramparts = Self(
    width: 1500,
    height: 800,
    grounds: [60, 590].map {
      Ground(
        x: 650,
        y: $0,
        width: 200,
        height: 150,
        name: "Rampart",
        footing: .raised(100)
      )
    }
  )
}
