import RuleSteward

/// One row of a unit's layer bars (D3):
/// a layer shown, or a run of layers a
/// foe hasn't shown yet.
enum LayerRow: Equatable {
  case layer(LayerBar)
  /// How many layers in the run.
  case unseen(Int)
}

/// A layer's bar: its points, what's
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
  /// sees all of its own; a foe shows the
  /// layers seen so far, the rest a count
  /// for each run: a strike on a hidden
  /// layer doesn't show it (0.0.49's
  /// feedback; `hitsHidden` says so).
  func rows(
    with strike: Strike? = nil
  ) -> [LayerRow] {
    let after = strike?.hit == id
      ? strike.map(Self.after) ?? [:] : [:]
    var rows: [LayerRow] = []
    for (index, layer) in
      unit.layers.enumerated() {
      let shown = side == .party
        || seen.contains(index)
      guard shown else {
        rows.countUnseen()
        continue
      }
      rows.append(.layer(LayerBar(
        index: index,
        whole: layer.points,
        left: layers[index],
        after: after[index]
      )))
    }
    return rows
  }

  /// Whether `strike` lands on a layer
  /// the other side hasn't seen yet.
  func hitsHidden(
    _ strike: Strike?
  ) -> Bool {
    guard let strike, strike.hit == id,
      side == .foes
    else { return false }
    return strike.losses.contains {
      !seen.contains($0.layer)
    }
  }

  /// What `strike` would leave it, if
  /// more than worn: knocked out, or
  /// exposed. Or, landing on a layer not
  /// seen yet, that it does (0.0.53: the
  /// layer itself stays hidden).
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
    return hitsHidden(strike)
      ? String(localized: """
        Hits a hidden layer
        """) : nil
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

extension [LayerRow] {
  /// Counts one more unseen layer: on the
  /// run that ends the rows, or a new one.
  mutating func countUnseen() {
    if case let .unseen(count) = last {
      self[endIndex - 1] = .unseen(count + 1)
    } else {
      append(.unseen(1))
    }
  }
}
