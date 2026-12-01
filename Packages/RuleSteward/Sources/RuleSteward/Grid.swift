/// The hidden grid walks are found on: a
/// spot every 20 cm, open where a unit's
/// circle fits, at the pace of the ground
/// there. A route goes spot to spot,
/// straight or diagonally (never cutting a
/// closed corner), the cheapest way (A*):
/// 10 a step, 14 a diagonal one, times the
/// pace of the ground at both ends (in
/// percent, averaged), and a climb up
/// onto higher ground costs its height
/// (in centimetres, half a point each).
/// It looks
/// no further than 3 m round the box its
/// ends make, so a search with no way
/// ends soon.
struct Grid {
  /// Centimetres between spots.
  static let cell = 20
  /// How far round its ends a search
  /// looks, in centimetres.
  static let margin = 300

  /// Where the part searched starts.
  private let corner: Point
  private let columns: Int
  private let rows: Int
  private let start: Int
  private let goal: Int
  /// What's known of each spot.
  private var known: [Known]
  /// The cheapest way to each spot so far.
  private var cost: [Int]
  /// The spot each was reached from.
  private var from: [Int]
  /// Spots still to look from, cheapest
  /// guess first.
  private var queue = Queue()

  /// The spots from the one nearest
  /// `start` to the one nearest `end`, on
  /// a field `width` by `height`, open where
  /// `fits` says (the two ends always), not
  /// counting the first; none if there's
  /// no way. `pace` says what walking
  /// across a spot costs (`Footstep`), or
  /// none where the unit doesn't fit.
  static func route(
    width: Int,
    height: Int,
    from start: Point,
    to end: Point,
    pace: (Point) -> Footstep?
  ) -> [Point]? {
    var grid = Self(
      width: width,
      height: height,
      from: start,
      to: end,
      reach: margin
    )
    return grid.search(pace: pace)
  }

  /// Every spot within `budget`
  /// centimetres' walk of `start` along
  /// the grid, on a field `width` by
  /// `height`, open where `pace` gives one
  /// (the start always), with what the
  /// walk there costs in centimetres.
  static func field(
    width: Int,
    height: Int,
    from start: Point,
    budget: Int,
    pace: (Point) -> Footstep?
  ) -> [(Point, Int)] {
    var grid = Self(
      width: width,
      height: height,
      from: start,
      to: start,
      reach: budget
    )
    return grid.spread(
      budget: budget, pace: pace
    )
  }

  private init(
    width: Int,
    height: Int,
    from start: Point,
    to end: Point,
    reach: Int
  ) {
    let step = Self.cell
    let left = max(
      min(start.x, end.x) - reach, 0
    ) / step * step
    let top = max(
      min(start.y, end.y) - reach, 0
    ) / step * step
    let right = min(
      max(start.x, end.x) + reach, width
    )
    let bottom = min(
      max(start.y, end.y) + reach, height
    )
    corner = Point(x: left, y: top)
    columns = (right - left) / step + 1
    rows = (bottom - top) / step + 1
    let count = columns * rows
    known = Array(
      repeating: .unknown, count: count
    )
    cost = Array(
      repeating: .max, count: count
    )
    from = Array(repeating: -1, count: count)
    let size = (columns, rows)
    self.start = Self.index(
      of: start, from: corner, size: size
    )
    goal = Self.index(
      of: end, from: corner, size: size
    )
  }

  /// The spot nearest `point` on a part
  /// from `corner`, `size` spots across
  /// and down, kept on it.
  private static func index(
    of point: Point,
    from corner: Point,
    size: (Int, Int)
  ) -> Int {
    let half = cell / 2
    let across = point.x - corner.x + half
    let down = point.y - corner.y + half
    let column = min(
      max(across / cell, 0), size.0 - 1
    )
    let row = min(
      max(down / cell, 0), size.1 - 1
    )
    return row * size.0 + column
  }

  /// Where spot `index` is.
  private func point(_ index: Int) -> Point {
    let step = Self.cell
    return Point(
      x: corner.x + index % columns * step,
      y: corner.y + index / columns * step
    )
  }

  /// A* from the start to the goal.
  private mutating func search(
    pace: (Point) -> Footstep?
  ) -> [Point]? {
    cost[start] = 0
    queue.push(guess(start), start)
    while let (_, here) = queue.pop() {
      if here == goal {
        return path()
      }
      for (next, step) in steps(
        from: here, pace: pace
      ) {
        let total = cost[here] + step
        if total < cost[next] {
          cost[next] = total
          from[next] = here
          queue.push(
            total + guess(next), next
          )
        }
      }
    }
    return nil
  }

  /// Dijkstra from the start: every spot
  /// it reaches within `budget`
  /// centimetres, with its cost in them.
  private mutating func spread(
    budget: Int,
    pace: (Point) -> Footstep?
  ) -> [(Point, Int)] {
    let most = budget * 10 / Self.cell
    cost[start] = 0
    queue.push(0, start)
    // A spot queued again since comes out
    // again: looking from it finds
    // nothing cheaper.
    while let (_, here) = queue.pop() {
      for (next, step) in steps(
        from: here, pace: pace
      ) {
        let total = cost[here] + step
        let better = total < cost[next]
        if total <= most, better {
          cost[next] = total
          queue.push(total, next)
        }
      }
    }
    return cost.indices
      .filter { cost[$0] <= most }
      .map {
        let walk = cost[$0] * Self.cell / 10
        return (point($0), walk)
      }
  }

  /// The spots back from the goal to the
  /// start, in walking order, without the
  /// start.
  private func path() -> [Point] {
    var spots: [Point] = []
    var here = goal
    while here != start {
      spots.append(point(here))
      here = from[here]
    }
    return spots.reversed()
  }

  /// The open spots next to `here`, with
  /// what each step costs; a diagonal one
  /// only if both spots beside it are open.
  private mutating func steps(
    from here: Int,
    pace: (Point) -> Footstep?
  ) -> [(Int, Int)] {
    let column = here % columns
    let row = here / columns
    // The 3 by 3 block round `here`, row
    // by row, `here` in the middle.
    var paces: [Footstep?] = []
    for down in -1...1 {
      for across in -1...1 {
        paces.append(self.pace(
          column + across, row + down, pace
        ))
      }
    }
    let open = paces.map { $0 != nil }
    var near: [(Int, Int)] = []
    for down in -1...1 {
      for across in -1...1
      where (across != 0 || down != 0)
        && open[4 + 3 * down + across]
        && open[4 + across]
        && open[4 + 3 * down] {
        let flat = across == 0 || down == 0
        let next = (row + down) * columns
          + column + across
        let ends = [
          paces[4],
          paces[4 + 3 * down + across],
        ].compactMap(\.self)
        let both = ends.map(\.pace)
          .reduce(0, +)
        let climb = ends.map(\.rise)
          .reduce(0) { $1 - $0 }
        let step = (flat ? 10 : 14) * both
          / 200
          + max(climb, 0) * 10 / Self.cell
        near.append((next, step))
      }
    }
    return near
  }

  /// The footing at the spot at `column`,
  /// `row`, if it's on the grid and open
  /// (the ends always are, plain if the
  /// unit doesn't fit there).
  private mutating func pace(
    _ column: Int,
    _ row: Int,
    _ pace: (Point) -> Footstep?
  ) -> Footstep? {
    guard (0..<columns).contains(column),
      (0..<rows).contains(row)
    else { return nil }
    let index = row * columns + column
    if case let .known(answer) =
      known[index] {
      return answer
    }
    let end = index == start || index == goal
    let answer = pace(point(index))
      ?? (end ? .plain : nil)
    known[index] = .known(answer)
    return answer
  }

  /// The least a walk from spot `index` to
  /// the goal could cost.
  private func guess(_ index: Int) -> Int {
    let across = abs(
      index % columns - goal % columns
    )
    let down = abs(
      index / columns - goal / columns
    )
    return 10 * max(across, down)
      + 4 * min(across, down)
  }
}

/// What a search knows of a spot: its
/// footing, or none if it's closed.
private enum Known {
  case unknown
  case known(Footstep?)
}

/// Spots to look from, cheapest guess
/// first (ties to the lower index): a
/// binary heap.
private struct Queue {
  private var heap: [(Int, Int)] = []

  /// Adds spot `index` at `guess`.
  mutating func push(
    _ guess: Int,
    _ index: Int
  ) {
    heap.append((guess, index))
    var child = heap.count - 1
    while child > 0 {
      let parent = (child - 1) / 2
      guard heap[child] < heap[parent] else {
        return
      }
      heap.swapAt(child, parent)
      child = parent
    }
  }

  /// Takes the cheapest spot; none once
  /// empty. A spot pushed again since
  /// comes out again: looking from it a
  /// second time finds nothing cheaper.
  mutating func pop() -> (Int, Int)? {
    guard let top = heap.first else {
      return nil
    }
    let last = heap.removeLast()
    if !heap.isEmpty {
      heap[0] = last
      sink()
    }
    return top
  }

  /// Moves the top down to its place.
  private mutating func sink() {
    var parent = 0
    var least = smallest(at: parent)
    while least != parent {
      heap.swapAt(parent, least)
      parent = least
      least = smallest(at: parent)
    }
  }

  /// Of `parent` and its two children, the
  /// one with the cheapest guess.
  private func smallest(
    at parent: Int
  ) -> Int {
    var least = parent
    let first = 2 * parent + 1
    for child in [first, first + 1]
    where child < heap.count
      && heap[child] < heap[least] {
      least = child
    }
    return least
  }
}
