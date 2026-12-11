import CoreGraphics
import RuleSteward

/// The move area drawn as a smooth outline,
/// not a cell a spot (D2): the edge round
/// the area's cells, traced into loops (one
/// round the area, one round each hole: a
/// wall or a unit inside), its corners then
/// cut smooth. Only a guide: where the
/// ghost can stop is the rules' call
/// (`Battle.reachable`).
enum ArenaOutline {
  /// A corner of the cells, in cells from
  /// the arena's top left: cell (x, y)
  /// spans corners (x, y) to (x + 1,
  /// y + 1).
  private struct Corner: Hashable {
    let x: Int
    let y: Int
  }

  /// A side of a cell on the area's edge,
  /// from one corner to the next, the
  /// cell on its right going round the
  /// way the screen draws (clockwise).
  private struct Side: Hashable {
    let from: Corner
    let end: Corner
  }

  /// The loops round `spots` (each the
  /// middle of a `cell` cm square, on a
  /// lattice of `cell` cm from the arena's
  /// top left), in centimetres, each
  /// corner cut `rounds` times.
  static func loops(
    _ spots: [Point],
    cell: Int,
    rounds: Int = 3
  ) -> [[CGPoint]] {
    let cells = Set(
      spots.map {
        Corner(
          x: $0.x / cell, y: $0.y / cell
        )
      }
    )
    let half = Double(cell) / 2
    return traced(sides(of: cells))
      .flatMap(split)
      .map {
        smoothed(
          corners(of: $0).map {
            CGPoint(
              x: Double($0.x * cell) - half,
              y: Double($0.y * cell) - half
            )
          },
          rounds: rounds
        )
      }
  }

  /// The sides of `cells` that no other
  /// cell shares, each going clockwise
  /// round its own cell.
  private static func sides(
    of cells: Set<Corner>
  ) -> [Side] {
    cells.flatMap { cell -> [Side] in
      let x = cell.x
      let y = cell.y
      let tops = Corner(x: x, y: y)
      let right = Corner(x: x + 1, y: y)
      let low = Corner(x: x + 1, y: y + 1)
      let left = Corner(x: x, y: y + 1)
      let above = Corner(x: x, y: y - 1)
      let after = Corner(x: x + 1, y: y)
      let below = Corner(x: x, y: y + 1)
      let ahead = Corner(x: x - 1, y: y)
      let around = [
        (above, tops, right),
        (after, right, low),
        (below, low, left),
        (ahead, left, tops),
      ]
      return around
        .filter { !cells.contains($0.0) }
        .map { Side(from: $0.1, end: $0.2) }
    }
  }

  /// `sides` joined end to start into
  /// closed loops of corners, started from
  /// the top left side left, so the same
  /// area always gives the same loops.
  /// Where two loops touch at a corner,
  /// either way round makes a loop: the
  /// first way, by `before`, so one loop
  /// can pass a corner twice (`split`).
  private static func traced(
    _ sides: [Side]
  ) -> [[Corner]] {
    var next: [Corner: [Corner]] = [:]
    for side in sides {
      next[side.from, default: []]
        .append(side.end)
    }
    for key in next.keys {
      next[key]?.sort(by: before)
    }
    var loops: [[Corner]] = []
    while let start = next.keys
      .filter({ next[$0]?.isEmpty == false })
      .min(by: before) {
      var loop = [start]
      var here = start
      while let end = next[here]?.first {
        next[here]?.removeFirst()
        guard end != start else {
          break
        }
        loop.append(end)
        here = end
      }
      loops.append(loop)
    }
    return loops
  }

  /// `loop` cut where it comes back to a
  /// corner it passed, into loops that
  /// pass each corner once: two holes (or
  /// pieces of the area) touching corner to
  /// corner are traced as one loop or two,
  /// as the area is turned, and cutting
  /// one loop's corners would join them.
  private static func split(
    _ loop: [Corner]
  ) -> [[Corner]] {
    var seen: [Corner: Int] = [:]
    for (index, corner) in loop.enumerated() {
      if let first = seen[corner] {
        let inner = Array(loop[first..<index])
        let rest = Array(
          loop[..<first] + loop[index...]
        )
        return split(inner) + split(rest)
      }
      seen[corner] = index
    }
    return [loop]
  }

  /// Whether `one` comes before `other`:
  /// higher up, then further left.
  private static func before(
    _ one: Corner,
    _ other: Corner
  ) -> Bool {
    (one.y, one.x) < (other.y, other.x)
  }

  /// `loop` with only the corners where it
  /// turns.
  private static func corners(
    of loop: [Corner]
  ) -> [Corner] {
    let count = loop.count
    return loop.indices.filter { index in
      let last = loop[
        (index + count - 1) % count
      ]
      let here = loop[index]
      let next = loop[(index + 1) % count]
      let across = here.x - last.x
      let down = here.y - last.y
      return across != next.x - here.x
        || down != next.y - here.y
    }
    .map { loop[$0] }
  }

  /// `loop` with its corners cut `rounds`
  /// times: each side keeps its middle
  /// half, the points a quarter of the way
  /// along from each end (Chaikin's).
  static func smoothed(
    _ loop: [CGPoint],
    rounds: Int
  ) -> [CGPoint] {
    guard rounds > 0, loop.count > 2 else {
      return loop
    }
    let cut = loop.indices.flatMap {
      let from = loop[$0]
      let end = loop[($0 + 1) % loop.count]
      return [
        mix(from, end, 0.25),
        mix(from, end, 0.75),
      ]
    }
    return smoothed(cut, rounds: rounds - 1)
  }

  /// The point `share` of the way from
  /// `from` to `end`.
  private static func mix(
    _ from: CGPoint,
    _ end: CGPoint,
    _ share: Double
  ) -> CGPoint {
    CGPoint(
      x: from.x + (end.x - from.x) * share,
      y: from.y + (end.y - from.y) * share
    )
  }
}
