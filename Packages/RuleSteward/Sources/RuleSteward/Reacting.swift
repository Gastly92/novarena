/// Ground that reacts (0.0.71): what a
/// patch turns into when a hit of one
/// kind lands on a unit standing on it
/// (fire on reeds), for how long, and
/// what's left once that's over. An open
/// list: any patch can react to any
/// kind. Only ground at ground level
/// changes, and only into ground at
/// ground level: a platform or a tower
/// never does, nor does anything turn
/// into one (the arena works out what
/// they block once, as it's made).
public struct Change: Sendable, Equatable {
  /// The kind of hit that starts it.
  public let kind: Kind
  /// What the patch is called meanwhile.
  public let name: String
  /// What it does meanwhile.
  public let footing: Footing
  /// How long it lasts, in ticks.
  public let lasts: Int
  /// What's left after, by name: plain
  /// ground that changes no more.
  public let after: String

  /// A change.
  public init(
    on kind: Kind,
    to name: String,
    footing: Footing,
    lasts: Int,
    after: String
  ) {
    self.kind = kind
    self.name = name
    self.footing = footing
    self.lasts = lasts
    self.after = after
  }
}

/// A patch that has changed for a while.
struct Changed: Sendable {
  /// Its place in the arena's list.
  let index: Int
  /// The tick it's over.
  let ends: Int
  /// What it's called after.
  let after: String
}

extension Footing {
  /// Whether it's ground at ground
  /// level, which may change: not a
  /// platform or a tower, however low
  /// (even one of no height has walls
  /// and a base; Dot's review).
  var isLevel: Bool {
    switch self {
    case .rough, .burning, .plain:
      true
    case .raised, .tower:
      false
    }
  }
}

extension Ground {
  /// It, called `name` and doing
  /// `footing`, changing no more.
  func turned(
    to name: String,
    _ footing: Footing
  ) -> Self {
    Self(
      x: x,
      y: y,
      width: width,
      height: height,
      name: name,
      footing: footing
    )
  }
}

extension Battle {
  /// A hit of `kind` lands on a unit
  /// standing at `point`: the patch
  /// under it changes, if it reacts to
  /// that kind, logged; whether or not
  /// the hit wears anything. Raised
  /// ground doesn't change, and nothing
  /// becomes raised.
  mutating func react(
    at point: Point,
    to kind: Kind
  ) {
    let grounds = arena.grounds
    guard let index = grounds.firstIndex(
      where: { $0.contains(point) }
    ), let change = grounds[index].changes
      .first(where: { $0.kind == kind })
    else { return }
    let turned = grounds[index].turned(
      to: change.name, change.footing
    )
    guard grounds[index].footing.isLevel,
      change.footing.isLevel
    else { return }
    arena.grounds[index] = turned
    changed.append(Changed(
      index: index,
      ends: tick + change.lasts,
      after: change.after
    ))
    log.append(.ground(
      grounds[index].name,
      becomes: change.name
    ))
  }

  /// When the next turn comes: the next
  /// unit's, or the commander's if
  /// that's sooner; never, once the
  /// battle is over (nothing settles
  /// after the win).
  var upcoming: Int {
    let unit = next.map {
      units[$0].nextTurn
    } ?? Int.min
    return min(
      unit, commander?.nextTurn ?? unit
    )
  }

  /// The patches whose change is over by
  /// the next turn turn into what's
  /// left, plain ground, logged. As a
  /// turn ends, so whoever is up next
  /// sees the ground as it is on their
  /// turn (Dot's review: fire that was
  /// out still showed for the turn).
  mutating func settle() {
    let tick = upcoming
    for done in changed
    where done.ends <= tick {
      let was = arena.grounds[done.index]
      arena.grounds[done.index] = was
        .turned(to: done.after, .plain)
      log.append(.ground(
        was.name, becomes: done.after
      ))
    }
    changed.removeAll { $0.ends <= tick }
  }
}
