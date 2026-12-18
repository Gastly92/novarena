import RuleSteward

/// A layer's bar (D3): its points, what's
/// left, and what the planned strike or
/// heal would leave (none if it doesn't
/// touch it).
struct LayerBar: Equatable {
  /// Which layer, outermost 0.
  let index: Int
  let whole: Int
  let left: Int
  let after: Int?

  /// The share it keeps either way, 0 to
  /// 1: what's left, or less after a hit.
  var kept: Double {
    share(min(left, after ?? left))
  }

  /// The share the strike would take, or
  /// the heal mend: the part that blinks.
  var change: Double {
    share(abs((after ?? left) - left))
  }

  /// Whether that part is mended, not
  /// lost.
  var mends: Bool {
    (after ?? left) > left
  }

  /// Whether the strike would break it.
  var breaks: Bool {
    after == 0 && left > 0
  }

  /// `points` of the whole, 0 to 1.
  private func share(
    _ points: Int
  ) -> Double {
    Double(points) / Double(max(whole, 1))
  }
}

extension BattleUnit {
  /// Its layers as bars, outermost first,
  /// with what `strike` would do to them
  /// if it lands on this unit. The party
  /// sees all of its own; a foe shows only
  /// the layers seen so far, nothing for
  /// the rest, not even a count (0.0.54's
  /// feedback): each shows up once the
  /// one above it breaks, and stays.
  func rows(
    with strike: Strike? = nil
  ) -> [LayerBar] {
    let after = strike?.hit == id
      ? strike.map(Self.after) ?? [:] : [:]
    return unit.layers.indices
      .filter(shows)
      .map {
        LayerBar(
          index: $0,
          whole: unit.layers[$0].points,
          left: layers[$0],
          after: after[$0]
        )
      }
  }

  /// Where its pools the party sees are,
  /// but movement (the move shows that):
  /// all of its own; none of a foe's
  /// (0.0.55's notes: a foe's pools aren't
  /// known, until a skill some day shows
  /// them).
  var shownPools: [Int] {
    guard side == .party else {
      return []
    }
    return unit.pools.indices.filter {
      unit.pools[$0].kind != .movement
    }
  }

  /// Whether the party sees its layer at
  /// `index`: all of its own, a foe's
  /// once seen.
  func shows(_ index: Int) -> Bool {
    side == .party || seen.contains(index)
  }

  /// Whether `strike` lands on it but
  /// only on layers not seen yet, so no
  /// bar shows it.
  func landsUnseen(
    _ strike: Strike?
  ) -> Bool {
    guard let strike, strike.hit == id,
      !strike.losses.isEmpty
    else { return false }
    return !strike.losses.contains {
      shows($0.layer)
    }
  }

  /// What `strike` would leave it, if
  /// more than worn: knocked out, or
  /// exposed. Or, landing only on layers
  /// not seen yet, that it lands, without
  /// a word on what's under (0.0.54).
  func outcome(
    of strike: Strike?
  ) -> String? {
    guard let strike, strike.hit == id
    else { return nil }
    if strike.knocksOut {
      return String(localized: "Knocked out")
    }
    if strike.exposes {
      return String(localized: "Exposed")
    }
    return landsUnseen(strike)
      ? String(localized: "Lands a hit")
      : nil
  }

  /// What `strike` leaves in each layer
  /// it touches.
  private static func after(
    _ strike: Strike
  ) -> [Int: Int] {
    var after: [Int: Int] = [:]
    for loss in strike.losses {
      after[loss.layer] = loss.left
    }
    for gain in strike.gains {
      after[gain.layer] = gain.now
    }
    return after
  }
}
