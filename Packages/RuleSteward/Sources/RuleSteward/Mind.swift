/// How a side chooses its turns: harder
/// levels play better, never with stronger
/// numbers, and know only what they've
/// seen of the other side.
public enum Mind: Sendable, CaseIterable {
  /// The plain choice (`plainChoice`): the
  /// biggest hit it can reach.
  case basic
  /// Weighs every hit it can reach from a
  /// few spots (`tacticalChoice`).
  case tactical
}

public extension Battle {
  /// The next unit's turn as `mind`
  /// chooses; none once it's over.
  func choice(by mind: Mind) -> Turn? {
    switch mind {
    case .basic:
      plainChoice
    case .tactical:
      tacticalChoice
    }
  }

  /// The next unit's tactical choice: of
  /// every main ability it can use on every
  /// target, from where it stands, just in
  /// reach (`approach`) or at the edge of
  /// reach (`standoff`), each with and
  /// without a stance first that makes
  /// it hit harder (`primed`), the one
  /// that knocks out; else that does the
  /// most (wears off, or mends, and what
  /// else it's worth: `worth`); then
  /// that ends in the
  /// fewest foes' known danger zones; then
  /// on the most worn target (focusing
  /// fire). With nothing in reach, the
  /// plain choice's walk. Bonuses after,
  /// as the plain choice's (a hex on
  /// the target first, `hexFirst`).
  var tacticalChoice: Turn? {
    guard let mover = try? ready() else {
      return nil
    }
    var best: (turn: Turn, score: [Int])?
    for turn in primed(
      options(for: mover), by: mover
    ) {
      guard let score = score(
        turn, by: mover
      ) else { continue }
      if best.map({
        $0.score.lexicographicallyPrecedes(
          score
        )
      }) ?? true {
        best = (turn, score)
      }
    }
    guard var turn = best?.turn else {
      return plainChoice
    }
    turn.bonuses = plainBonuses(after: turn)
    return hexFirst(turn, by: mover)
  }
}

extension Battle {
  /// Every main ability `mover` can use on
  /// every target, as a turn just in reach
  /// and one at the edge of reach.
  private func options(
    for mover: BattleUnit
  ) -> [Turn] {
    let abilities = mover.unit.abilities
    let ways = Ways()
    return abilities.indices.filter {
      canUse($0)
        && abilities[$0].bonus == nil
    }
    .flatMap { index in
      marks(
        of: abilities[index], by: mover
      )
      .flatMap { target in
        let near = option(
          index,
          toward: target,
          by: mover,
          ways: ways
        ).turn
        let action = Action(
          index, on: target.id
        )
        let edge = standoff(
          on: target.id, with: index
        )
        let far = edge.map {
          Turn(
            before: $0 == mover.place
              ? nil : $0,
            action: action
          )
        }
        let both = [near, far]
        return both.compactMap(\.self)
      }
    }
  }

  /// How good `turn` is for `mover`, to
  /// compare in order: whether it knocks
  /// out (less its own knockout, by the
  /// ground it ends on or a counter),
  /// how much it does (less the fire it
  /// walks through), how few known
  /// dangers it ends in, how worn its
  /// target is. None if it acts on nobody.
  private func score(
    _ turn: Turn,
    by mover: BattleUnit
  ) -> [Int]? {
    var after = self
    guard let action = turn.action,
      (try? after.act(turn)) != nil
    else { return nil }
    let forecast = forecast(
      turn, after: after
    )
    let hits = forecast.hits
    let lost = hits.flatMap(\.losses)
      .map(\.lost)
    let gained = hits.prefix(1)
      .flatMap(\.gains)
      .map(\.gained)
    let done = (lost + gained).reduce(0, +)
      + worth(
        of: forecast, after: after, by: mover
      )
    let end = turn.before ?? mover.place
    let burned = toll(of: end, to: mover)
    let fell = after.units[mover.id].isUp
      ? 0 : 1
    return [
      hits.count { $0.knocksOut } - fell,
      done - burned,
      -threats(at: end, to: mover),
      -units[action.target].percent,
    ]
  }

  /// How many of `mover`'s foes could reach
  /// it at `spot` next turn, as far as its
  /// side has seen (`danger`, to its edge).
  private func threats(
    at spot: Point,
    to mover: BattleUnit
  ) -> Int {
    units.filter { foe in
      guard foe.side != mover.side,
        let zone = danger(
          from: foe.id, seenBy: mover.side
        )
      else { return false }
      let reach = zone
        + mover.unit.size.radius
      return foe.place.squared(to: spot)
        <= reach * reach
    }.count
  }
}
