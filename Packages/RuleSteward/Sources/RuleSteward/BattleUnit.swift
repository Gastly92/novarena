/// Which side of a battle a unit is on.
public enum Side: Sendable {
  /// The player's party.
  case party
  /// The units it faces.
  case foes
}

/// A unit during a battle: what's left of
/// its layers, its pools, its place on
/// the timeline and its spot in the arena.
public struct BattleUnit: Sendable,
  Identifiable {
  /// Its place in the battle's list.
  public let id: Int
  /// Its side.
  public let side: Side
  /// Who it is.
  public let unit: Unit
  /// Points left in each of its layers,
  /// outermost first.
  public internal(set) var layers: [Int]
  /// Knocked out: out of the fight.
  public internal(set) var isOut = false
  /// What's in each of its pools, in the
  /// unit's order.
  public internal(set) var pools: [Int]
  /// The tick its next turn comes at.
  public internal(set) var nextTurn: Int
  /// Where it stands.
  public internal(set) var place: Point
  /// Which way it faces (D4): a direction
  /// on the ground, in the arena's own
  /// terms (x across, y down), whatever
  /// way a screen turns the drawing; any
  /// length. It starts toward the nearest
  /// foe.
  public internal(set) var facing =
    Point(x: 0, y: 1)
  /// The furthest it has moved in one
  /// turn, as the other side has seen.
  public internal(set) var furthest = 0
  /// What it has moved this turn.
  var moving = 0
  /// The abilities it has used (indices
  /// into its list), as the other side
  /// has seen.
  public internal(set) var shown: Set<Int> =
    []
  /// Hits its ward will still soak whole.
  public internal(set) var wards = 0
  /// Whether it took any damage since its
  /// last turn (a recharging layer waits).
  var wasHit = false
  /// The pools it paid from since its
  /// last turn began (one it didn't has
  /// rested).
  var spent: Set<PoolKind> = []
  /// The round it last stood in for an
  /// ally (`Passive.bodyguard`).
  public internal(set) var guarded: Int?
  /// The round it last reacted (a
  /// bodyguard's step in included).
  var reacted: Int?
  /// Whether its next turn was pushed
  /// back since it last acted: set as a
  /// stun's delay lands, cleared only as
  /// its own turn ends. While it's set
  /// no stun's delay lands (`afflict`),
  /// so it's never locked out.
  public internal(set) var delayed = false

  /// The statuses on it, in the order
  /// they landed.
  public internal(set) var statuses:
    [Afflicted] = []

  /// Still in the fight.
  public var isUp: Bool { !isOut }

  /// Its body (the last layer) broken, or
  /// it has none, but still up: the next
  /// hit that does any damage knocks it
  /// out. From D3 (0.0.49), only a unit
  /// with a last stand is ever left so;
  /// for the rest, a broken body knocks
  /// out in the same hit.
  public var isExposed: Bool {
    isUp && bodyBroken
  }

  /// Its body broken, or none at all.
  var bodyBroken: Bool {
    (layers.last ?? 0) == 0
  }

  /// Its layers the other side has seen,
  /// by index: the outermost from the
  /// start, and each one under a layer
  /// once that layer breaks, seen from
  /// then on, mended or not (0.0.53: a
  /// hit or a mend on a layer still hidden
  /// doesn't show it). Its own side knows
  /// them all.
  public internal(set) var seen: Set<Int>
    = []

  init(
    id: Int,
    side: Side,
    unit: Unit,
    place: Point
  ) {
    self.id = id
    self.side = side
    self.unit = unit
    self.place = place
    layers = unit.layers.map(\.points)
    pools = unit.pools.map(\.maximum)
    nextTurn = Rules.wait(
      speed: unit.stats.speed,
      weight: .normal
    )
    notice()
  }

  /// Marks seen the outermost layer and
  /// each one under a broken layer.
  private mutating func notice() {
    for index in layers.indices
    where index == 0
      || layers[index - 1] == 0 {
      seen.insert(index)
    }
  }

  /// What's left of its layers in percent,
  /// for breaking ties on the timeline.
  var percent: Int {
    let whole = unit.layers.map(\.points)
      .reduce(0, +)
    return whole == 0 ? 0
      : layers.reduce(0, +) * 100 / whole
  }

  /// Whether it can pay for `ability`
  /// from its pools, none of them
  /// locked (`spendable`).
  func affords(_ ability: Ability) -> Bool {
    ability.costs.allSatisfy {
      spendable(in: $0.key) >= $0.value
    }
  }

  /// What's in its pool of `kind`; 0 if it
  /// has none.
  public func amount(
    in kind: PoolKind
  ) -> Int {
    unit.pools.firstIndex { $0.kind == kind }
      .map { pools[$0] } ?? 0
  }

  /// Takes what `ability` costs from its
  /// pools.
  mutating func pay(for ability: Ability) {
    for (index, pool) in unit.pools
      .enumerated() {
      let cost = ability.costs[pool.kind]
      pools[index] -= cost ?? 0
      if cost != nil {
        spent.insert(pool.kind)
      }
    }
  }

  /// Pays `amount` from its pool of
  /// `kind`, its own choice (a
  /// reaction): the pool counts as
  /// spent, so it doesn't rest (R1).
  mutating func pay(
    _ amount: Int,
    from kind: PoolKind
  ) {
    spend(amount, from: kind)
    spent.insert(kind)
  }

  /// Takes `amount` from its pool of
  /// `kind`.
  mutating func spend(
    _ amount: Int,
    from kind: PoolKind
  ) {
    for (index, pool) in unit.pools
      .enumerated() where pool.kind == kind {
      pools[index] -= amount
    }
  }

  /// Takes up to `amount` from its pool
  /// of `kind`, a foe's doing (it still
  /// counts as rested), and how much it
  /// lost: 0 with no such pool.
  mutating func lose(
    _ amount: Int,
    from kind: PoolKind
  ) -> Int {
    let held = self.amount(in: kind)
    spend(min(amount, held), from: kind)
    return min(amount, held)
  }

  /// The start of its turn: its pools
  /// refill (more for one it didn't
  /// spend from since its last turn
  /// began), recharging layers fill if it
  /// wasn't hit since its last turn, and
  /// layers that regrow do, unless broken.
  mutating func startTurn() {
    pools = zip(unit.pools, pools).map {
      $0.refilled(
        $1, rested: !spent.contains($0.kind)
      )
    }
    spent = []
    for (index, layer) in unit.layers
      .enumerated() {
      let grows = wasHit ? 0 : layer.recharge
      let heals = layers[index] > 0
        ? layer.regrows : 0
      layers[index] = min(
        layer.points,
        layers[index] + grows + heals
      )
    }
    repair(unit.repairs)
    for (index, pool) in unit.pools
      .enumerated()
    where pool.kind == .movement {
      pools[index] = pools[index] * hobbled
        / 100
    }
    wasHit = false
    moving = 0
  }

  /// Repairs `amount` points of its most
  /// worn layer, worn but not broken (the
  /// lowest share left, the outer on a
  /// tie); nothing if none is.
  private mutating func repair(
    _ amount: Int
  ) {
    let full = unit.layers.map(\.points)
    let worn = layers.indices.filter {
      layers[$0] > 0 && layers[$0] < full[$0]
    }
    let most = worn.min {
      layers[$0] * full[$1]
        < layers[$1] * full[$0]
    }
    guard let most else {
      return
    }
    layers[most] = min(
      full[most], layers[most] + amount
    )
  }

  /// Takes `amount` of `ability`'s damage,
  /// unless its ward `soaks` it whole.
  /// It lands on the outermost layer left,
  /// or as many under it as the ability's
  /// depth (skipping materials the ability
  /// ignores), scaled by how its kind meets
  /// the layer, and wears it down. What's
  /// left of a hit that breaks a layer
  /// goes on to the next one down only if
  /// the matchup carries or the ability
  /// pierces. A broken body knocks it out,
  /// unless it makes a last stand: then
  /// it's exposed, and any damage after
  /// knocks it out. Returns what each layer
  /// lost.
  mutating func take(
    _ amount: Int,
    from ability: Ability,
    soaks: Bool = true
  ) -> [(layer: Int, lost: Int)] {
    if soaks, wards > 0 {
      wards -= 1
      return []
    }
    let exposed = bodyBroken
    if exposed, layers.allSatisfy({
      $0 == 0
    }) {
      let body = unit.layers.last?
        .matchup(ability.kind) ?? .normal
      isOut = amount * body.percent / 100 > 0
      return []
    }
    let losses = wear(amount, by: ability)
    wasHit = wasHit || !losses.isEmpty
    notice()
    if exposed {
      isOut = !losses.isEmpty
    } else if bodyBroken, !unit.holdsOn {
      isOut = true
    }
    return losses
  }

  /// Wears its layers down by `amount` of
  /// `ability`, from the layer it lands
  /// on (`take`). Returns what each lost.
  private mutating func wear(
    _ amount: Int,
    by ability: Ability
  ) -> [(layer: Int, lost: Int)] {
    let open = layers.indices.filter {
      layers[$0] > 0 && !ability.ignores
        .contains(unit.layers[$0].material)
    }
    let first = min(
      ability.depth, max(open.count - 1, 0)
    )
    var left = amount
    var losses: [(layer: Int, lost: Int)]
    losses = []
    for index in open.dropFirst(first) {
      let matchup = unit.layers[index]
        .matchup(ability.kind)
      let dealt = left * matchup.percent
        / 100
      let lost = min(layers[index], dealt)
      guard lost > 0 else {
        break
      }
      layers[index] -= lost
      losses.append((index, lost))
      guard lost < dealt,
        matchup.carries || ability.pierces
      else { break }
      left = left * (dealt - lost) / dealt
    }
    return losses
  }

  /// The outermost layer `kind` can mend:
  /// worn but not broken (a broken layer,
  /// like one that regrows, stays broken),
  /// or the body (the last) even broken,
  /// so an exposed unit can be healed; and
  /// of a material it works on.
  func mendable(_ kind: Kind) -> Int? {
    layers.indices.first {
      let least = $0 == layers.count - 1
        ? 0 : 1
      return (least..<unit.layers[$0].points)
        .contains(layers[$0])
        && unit.layers[$0].matchup(kind)
          .percent > 0
    }
  }

  /// Mends `amount` of `ability`'s healing
  /// into the outermost layer it can mend,
  /// scaled by how its kind meets the
  /// layer, up to whole. Returns what it
  /// gained, like `take`.
  mutating func mend(
    _ amount: Int,
    from ability: Ability
  ) -> [(layer: Int, gained: Int)] {
    guard let index = mendable(ability.kind)
    else { return [] }
    let layer = unit.layers[index]
    let scaled = amount
      * layer.matchup(ability.kind).percent
      / 100
    let gained = min(
      layer.points - layers[index], scaled
    )
    layers[index] += gained
    return [(index, gained)]
  }
}
