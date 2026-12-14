import RuleSteward

extension Forecast {
  /// What it says, a line each, for the row
  /// of `target` (an id) in `battle`.
  func lines(
    for target: Int,
    in battle: Battle
  ) -> [String] {
    guard let strike else {
      return []
    }
    if let line = notice(strike, battle) {
      return [line]
    }
    let hit = strike.hit
    if let wall = battle.wall(of: hit) {
      return Self.lines(
        strike, on: battle.arena.walls[wall]
      )
    }
    var lines: [String] = []
    let struck = battle.units[strike.hit]
    if strike.hit != target {
      let name = struck.unit.name
      lines.append(String(
        localized: "\(name) takes it instead"
      ))
    }
    for loss in strike.losses {
      lines.append(struck.says(
        loss.layer,
        losing: loss.lost,
        left: loss.left
      ))
    }
    for gain in strike.gains {
      lines.append(struck.says(
        gain.layer,
        gaining: gain.gained,
        now: gain.now
      ))
    }
    if strike.knocksOut {
      lines.append(
        String(localized: "Knocked out")
      )
    } else if strike.exposes {
      lines.append(String(localized: """
        Exposed: the next hit knocks out
        """))
    }
    if winner == .party {
      lines.append(
        String(localized: "Wins the battle")
      )
    }
    return lines
  }

  /// What `strike` does to `wall`: points
  /// exact (walls hide nothing), and
  /// whether it breaks.
  private static func lines(
    _ strike: Strike,
    on wall: Wall
  ) -> [String] {
    let name = wall.name
    let lines = strike.losses.map {
      let lost = $0.lost
      let left = $0.left
      return String(localized: """
        \(name) −\(lost), \(left) left
        """)
    }
    let breaks = strike.knocksOut
      ? [String(localized: "Breaks")] : []
    return lines + breaks
  }

  /// What a strike that does nothing
  /// says: immune, countered or dodged;
  /// none if it does something.
  private func notice(
    _ strike: Strike,
    _ battle: Battle
  ) -> String? {
    if strike.immune {
      return String(localized: "Immune")
    }
    if strike.countered {
      return String(localized: "Countered")
    }
    guard strike.dodged else {
      return nil
    }
    let name = battle.units[strike.hit]
      .unit.name
    return String(
      localized: "\(name) dodges it"
    )
  }
}

extension Weight {
  /// What it does to the unit's next turn,
  /// shown when it isn't the usual wait.
  var label: String? {
    switch self {
    case .light:
      String(localized: "Light")
    case .normal:
      nil
    case .heavy:
      String(localized: "Heavy")
    }
  }
}

extension Measure {
  /// `centimetres` in this measure, to a
  /// tenth: "7 steps", "1.5 casts".
  func says(_ centimetres: Int) -> String {
    let tenths = centimetres * 10
      / self.centimetres
    let amount = (Double(tenths) / 10)
      .formatted()
    let name = tenths == 10 ? one : many
    return String(
      localized: "\(amount) \(name)"
    )
  }
}

extension Ability {
  /// What it costs, a line per pool, by
  /// the pools' names.
  var costLines: [String] {
    costs
      .sorted { $0.key.name < $1.key.name }
      .map {
        String(localized: """
          Costs \($0.value) \($0.key.name)
          """)
      }
  }

  /// How far it reaches, for its row, in
  /// steps like a move (from 0.0.48's
  /// feedback: "1 reach" beside "6 steps"
  /// read as two measures).
  var reachLabel: String {
    let step = Measure.step
    return switch reach {
    case let .melee(reach):
      String(localized: """
        Melee, \(step.says(reach))
        """)
    case let .ranged(reach):
      String(localized: """
        Range \(step.says(reach))
        """)
    }
  }

  /// How its kind meets each layer, a
  /// line each (from 0.0.48's feedback,
  /// D2d's last item): what it's strong
  /// or weak on, what it can't touch,
  /// what it carries on through once
  /// broken, where it lands and what it
  /// passes through.
  var kindLines: [String] {
    let table = kind.matchups
    let strong = table.list {
      $0.percent > 100
    }
    let weak = table.list {
      (1..<100).contains($0.percent)
    }
    let none = table.list {
      $0.percent == 0
    }
    let lines = [
      strong.map {
        String(localized: "Strong on \($0)")
      },
      weak.map(weakLine),
      none.map(noneLine),
      carryLine,
      depthLine,
      Self.list(ignores).map {
        String(localized: """
          Passes through \($0)
          """)
      },
    ]
    return lines.compactMap(\.self)
  }

  /// What it does less to `names`: mends
  /// less for a heal, else is weak on.
  private func weakLine(
    _ names: String
  ) -> String {
    kind.heals
      ? String(
        localized: "Mends less: \(names)"
      )
      : String(
        localized: "Weak on \(names)"
      )
  }

  /// What it does nothing to: can't mend
  /// for a heal, else nothing on.
  private func noneLine(
    _ names: String
  ) -> String {
    kind.heals
      ? String(
        localized: "Can't mend: \(names)"
      )
      : String(
        localized: "Nothing on \(names)"
      )
  }

  /// What it carries on through, once a
  /// layer breaks: every layer if it
  /// pierces, else the materials its kind
  /// carries through; none for a heal.
  private var carryLine: String? {
    guard !kind.heals else {
      return nil
    }
    if pierces {
      return String(localized: """
        Carries on through every layer it \
        breaks
        """)
    }
    return kind.matchups
      .list(\.carries)
      .map {
        String(localized: """
          Carries on through \($0)
          """)
      }
  }

  /// Where it lands, if under the
  /// outermost layer.
  private var depthLine: String? {
    switch depth {
    case 0:
      nil
    case 1:
      String(localized: """
        Lands under the outermost layer
        """)
    default:
      String(localized: """
        Lands \(depth) layers under the \
        outermost
        """)
    }
  }

  /// `materials` by name, as a list ("metal
  /// and stone"); none if empty.
  static func list(
    _ materials: some Collection<Material>
  ) -> String? {
    guard !materials.isEmpty else {
      return nil
    }
    let names = materials.map(\.name)
    let sorted = names.sorted()
    return sorted.formatted(
      .list(type: .and)
    )
  }
}

extension [Material: Matchup] {
  /// The materials whose matchup `keeps`,
  /// as a list; none if no one.
  func list(
    _ keeps: (Matchup) -> Bool
  ) -> String? {
    Ability.list(
      filter { keeps($0.value) }.keys
    )
  }
}

extension BattleUnit {
  /// Its layer at `index`, with `left` of
  /// its points: exact for the party, a
  /// percentage for foes ("Plate 45 of
  /// 60", "Plate 75%").
  func says(
    _ index: Int,
    left: Int
  ) -> String {
    let layer = unit.layers[index]
    let name = layer.name
    guard side == .foes else {
      return String(localized: """
        \(name) \(left) of \(layer.points)
        """)
    }
    let part = Self.percent(
      left, of: layer.points
    )
    return String(localized: """
      \(name) \(part.formatted(.percent))
      """)
  }

  /// What a hit takes from its layer at
  /// `index`, `lost` of it with `left`
  /// after: exact for the party, a
  /// percentage of the layer for foes
  /// ("Plate −15, 45 left", "Plate −25%,
  /// 75% left").
  func says(
    _ index: Int,
    losing lost: Int,
    left: Int
  ) -> String {
    let layer = unit.layers[index]
    let name = layer.name
    guard side == .foes else {
      return String(localized: """
        \(name) −\(lost), \(left) left
        """)
    }
    let after = Self.percent(
      left, of: layer.points
    )
    let before = Self.percent(
      left + lost, of: layer.points
    )
    let gone = (before - after)
      .formatted(.percent)
    return String(localized: """
      \(name) −\(gone), \
      \(after.formatted(.percent)) left
      """)
  }

  /// What a heal mends in its layer at
  /// `index`: `gained`, from what it has
  /// to `now`, of its whole. Always
  /// exact: the party heals its own.
  func says(
    _ index: Int,
    gaining gained: Int,
    now: Int
  ) -> String {
    let layer = unit.layers[index]
    let name = layer.name
    let was = now - gained
    let full = layer.points
    return String(localized: """
      \(name) +\(gained): \(was) → \(now) \
      of \(full)
      """)
  }

  /// `part` of `whole` in percent, rounded
  /// down, but never 0 while some is left.
  static func percent(
    _ part: Int,
    of whole: Int
  ) -> Int {
    part == 0
      ? 0 : max(1, part * 100 / whole)
  }
}

extension Passive {
  /// What it does, for a unit's row.
  var says: String {
    switch self {
    case .bodyguard:
      String(localized: """
        Bodyguard: takes the first hit each \
        round on an ally within 1 m
        """)
    case let .repairs(points):
      String(localized: """
        Repairs \(points) of its most worn \
        layer each turn
        """)
    case .lastStand:
      String(localized: """
        Last stand: with its body broken, \
        only exposed, not knocked out
        """)
    case let .steadyAim(percent):
      String(localized: """
        Steady aim: ranged hits \
        +\(percent)% when it hasn't moved \
        this turn
        """)
    }
  }
}
