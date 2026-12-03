public extension Arena {
  /// Two lookout towers, mirrored across
  /// the field. Each has a ladder on its
  /// west and east faces. The lane between
  /// the towers stays open to every size.
  static let towers = Self(
    width: 1500,
    height: 800,
    grounds: [20, 580].map {
      Ground(
        x: 660,
        y: $0,
        width: 180,
        height: 200,
        name: "Tower",
        footing: .tower(100)
      )
    }
  )
}

extension Ground {
  /// The faces that stop walkers. A unit
  /// too large for ladders must walk
  /// around the whole tower. These shapes
  /// block movement only, leaving sight
  /// and attacks from the roof clear.
  func barriers(climbs: Bool) -> [Wall] {
    guard case .tower = footing else {
      return []
    }
    guard climbs else {
      let base = Wall(
        x: x,
        y: y,
        width: width,
        height: height
      )
      return [base]
    }
    return [y, y + height].map {
      Wall(
        x: x,
        y: $0,
        width: width,
        height: 0
      )
    }
  }
}
