/// Where a plan can stop: the spot
/// asked for, or the nearest one the unit
/// on turn can reach.
public extension Battle {
  /// The nearest spot to `spot` the unit
  /// on turn can stop at: `spot` itself if
  /// it's in range, in the arena and
  /// clear; else where sliding to it ends
  /// (`slide`), unless a spot of its move
  /// area (`moveArea`) is nearer it by
  /// more than the area's spacing (a
  /// slide stuck on a wall or a unit, or
  /// none: `spot` on someone's middle),
  /// then that (of those as near, the
  /// nearest the unit), carried on toward
  /// `spot` as far as what's left of the
  /// movement goes (`closer`), so a plan
  /// isn't left a grid square short. None
  /// if nobody is on turn.
  func reachable(
    toward spot: Point
  ) -> Point? {
    guard let mover = try? ready() else {
      return nil
    }
    let slid = slide(toward: spot, by: mover)
    if slid == spot {
      return spot
    }
    let gap = { (point: Point) in
      Geometry.rootUp(
        point.squared(to: spot)
      )
    }
    let start = mover.place
    let near = moveArea.min {
      (gap($0), $0.squared(to: start))
        < (gap($1), $1.squared(to: start))
    }
    let cell = Self.areaCell
    if let slid, let near,
      gap(near) + cell >= gap(slid) {
      return slid
    }
    return near.map {
      closer(
        from: $0, toward: spot, by: mover
      )
    }
  }

  /// `start` carried straight on toward
  /// `spot`, up to two of the move area's
  /// spacings, trying every 5 cm back: the
  /// furthest spot `mover` fits at and can
  /// still afford; `start` if none.
  private func closer(
    from start: Point,
    toward spot: Point,
    by mover: BattleUnit
  ) -> Point {
    let most = 2 * Self.areaCell
    return stride(from: most, to: 0, by: -5)
      .lazy
      .map { start.toward(spot, by: $0) }
      .first {
        $0 != start && fits(mover, at: $0)
          && cost(to: $0) <= moveLeft
      } ?? start
  }

  /// Where a plan sliding toward `spot`
  /// stops: `spot` itself if `mover` can
  /// stop there; else pulled into the
  /// arena and its range (along its path
  /// there), and pushed clear of a wall
  /// and whoever is in the way, so a plan
  /// slides along those edges, a few times
  /// over. None if that finds nothing.
  private func slide(
    toward spot: Point,
    by mover: BattleUnit
  ) -> Point? {
    let radius = mover.unit.size.radius
    var stop = spot
    for _ in 0..<4 {
      if fits(mover, at: stop),
        cost(to: stop) <= moveLeft {
        return stop
      }
      stop = arena.clamp(
        stop, radius: radius
      )
      if cost(to: stop) > moveLeft {
        stop = toward(
          stop, for: mover, by: moveLeft
        )
      }
      if let wall = arena.wall(
        at: stop, size: mover.unit.size
      ) {
        stop = wall.pushed(
          stop, radius: radius
        )
      }
      if let other = blocker(
        of: mover, at: stop
      ) {
        let apart = radius
          + other.unit.size.radius
        guard let out = stop.away(
          from: other.place, by: apart
        ) else { break }
        stop = out
      }
    }
    return nil
  }
}
