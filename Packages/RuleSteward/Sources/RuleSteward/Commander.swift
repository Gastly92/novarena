/// The player, off the field: a place in
/// the turn order, and on its turns an
/// order from afar to one of its side.
/// (A boss's master, later, the same for
/// the foes.)
public struct Commander: Sendable,
  Equatable {
  /// Whose commander it is.
  public let side: Side
  /// The tick its next turn comes at.
  public internal(set) var nextTurn: Int
  /// The units it has warded: once each a
  /// battle.
  public internal(set) var warded: Set<Int>

  /// A commander, its first turn after a
  /// usual wait.
  init(side: Side) {
    self.side = side
    nextTurn = Rules.wait(
      speed: 100, weight: .normal
    )
    warded = []
  }
}

/// What a commander does on its turn.
public enum Order: Sendable, Equatable {
  /// Gives back a quarter of the unit's
  /// outermost layer that isn't whole, a
  /// broken one too, up to whole, and
  /// what's left over to the layers
  /// under it. An exposed unit's body
  /// comes first.
  case restore(Int)
  /// A ward for the unit: its next three
  /// hits soaked whole: attacks and
  /// skills, not burns or the ground.
  /// Once a unit a battle.
  case ward(Int)
  /// Nothing this turn.
  case pass
}

public extension Battle {
  /// Hits a ward soaks.
  static let wardHits = 3

  /// Whether it's the commander's turn:
  /// its turn comes no later than the next
  /// unit's, and no unit's turn is under
  /// way. Units wait until it's done.
  var commanderUp: Bool {
    guard let commander, progress == nil,
      let next
    else { return false }
    return commander.nextTurn
      <= units[next].nextTurn
  }

  /// Where the commander's next turn falls
  /// among `queue` (unit ids): before the
  /// first unit whose turn comes after
  /// it. None without a commander.
  func commanderSlot(
    in queue: [Int]
  ) -> Int? {
    commander.map { commander in
      let soon = queue.filter {
        units[$0].nextTurn
          < commander.nextTurn
      }
      return soon.count
    }
  }

  /// Whether the commander could give
  /// `order` now.
  func canCommand(_ order: Order) -> Bool {
    var after = self
    return (try? after.command(order)) != nil
  }

  /// The commander gives `order` on its
  /// turn: the clock moves to it, the
  /// order takes hold, and its next turn
  /// comes after a usual wait.
  mutating func command(
    _ order: Order
  ) throws(Mistake) {
    guard commanderUp,
      var leader = commander
    else { throw .notCommanding }
    guard allows(order, by: leader) else {
      throw .badTarget
    }
    tick = leader.nextTurn
    log.append(
      .turn("Commander", tick: tick)
    )
    switch order {
    case let .restore(id):
      log.append(
        .restores(units[id].unit.name)
      )
      restore(id)
    case let .ward(id):
      leader.warded.insert(id)
      units[id].wards = Self.wardHits
      log.append(.warded(
        units[id].unit.name,
        hits: Self.wardHits
      ))
    case .pass:
      log.append(.passes)
    }
    // Passing waits as a unit that doesn't
    // move does (pace 90).
    leader.nextTurn += Rules.wait(
      speed: 100,
      weight: .normal,
      pace: order == .pass ? 90 : 100
    )
    commander = leader
    settle()
  }
}

extension Battle {
  /// Whether `leader` may give `order`: a
  /// restore to an ally with a layer to
  /// restore, a ward to an ally
  /// it hasn't warded yet.
  private func allows(
    _ order: Order,
    by leader: Commander
  ) -> Bool {
    switch order {
    case let .restore(id):
      ally(id, of: leader.side)
        && restorable(id) != nil
    case let .ward(id):
      ally(id, of: leader.side)
        && !leader.warded.contains(id)
    case .pass:
      true
    }
  }

  /// Whether unit `id` is up on `side`.
  private func ally(
    _ id: Int,
    of side: Side
  ) -> Bool {
    units.indices.contains(id)
      && units[id].isUp
      && units[id].side == side
  }

  /// Unit `id`'s outermost layer that
  /// isn't whole, worn or broken (from
  /// 0.0.64's notes: with the outer one
  /// broken and the next whole, there was
  /// nothing to restore; before, from
  /// 0.0.46, a broken layer was passed
  /// over), or its body if it's exposed
  /// (from 0.0.89: a shield given back
  /// left it to fall to the next hit);
  /// none if every layer is whole.
  private func restorable(
    _ id: Int
  ) -> Int? {
    let left = units[id].layers
    let full = units[id].unit.layers
      .map(\.points)
    guard !units[id].isExposed else {
      return left.indices.last
    }
    return left.indices.first {
      left[$0] < full[$0]
    }
  }

  /// Gives back a quarter of unit `id`'s
  /// layer to restore (`restorable`),
  /// up to whole; what's left over goes
  /// on to the next layer in, and so on
  /// (0.0.76's notes: a nearly whole
  /// layer wasted most of it).
  private mutating func restore(_ id: Int) {
    if let first = restorable(id) {
      let layers = units[id].unit.layers
      var budget = layers[first].points / 4
      for index in first..<layers.count {
        let left = units[id].layers[index]
        let gained = min(
          layers[index].points - left, budget
        )
        if gained > 0 {
          budget -= gained
          units[id].layers[index] += gained
          log.append(.mends(
            Struck(
              name: units[id].unit.name,
              id: id
            ),
            layers[index].name,
            gained: gained,
            now: left + gained
          ))
        }
      }
    }
  }
}
