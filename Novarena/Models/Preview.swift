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
      // A ward is the unit's who takes
      // it: a bodyguard's is named.
      let first = strike.warded.map { _ in
        instead(strike, target, battle)
      }
      return (first ?? []) + [line]
        + caught(in: battle)
    }
    let hit = strike.hit
    if let wall = battle.wall(of: hit) {
      return Self.lines(
        strike, on: battle.arena.walls[wall]
      )
    }
    let struck = battle.units[strike.hit]
    return instead(strike, target, battle)
      + Self.worn(strike, struck)
      + caught(in: battle)
  }

  /// Who takes `strike` in place of
  /// `target`, as a line: a bodyguard
  /// who steps in; none if it lands on
  /// `target` itself.
  private func instead(
    _ strike: Strike,
    _ target: Int,
    _ battle: Battle
  ) -> [String] {
    guard strike.hit != target else {
      return []
    }
    let name = battle.units[strike.hit]
      .unit.name
    return [
      String(
        localized: "\(name) takes it instead"
      ),
    ]
  }

  /// What its area does, a line each:
  /// each unit caught and what it loses,
  /// or that it's immune; then whether
  /// that wins the battle. Said even
  /// when the target itself is immune
  /// (Dot's review).
  private func caught(
    in battle: Battle
  ) -> [String] {
    var lines: [String] = []
    for splash in splashes {
      let unit = battle.units[splash.hit]
      let name = unit.unit.name
      lines.append(String(localized: """
        The blast catches \(name)
        """))
      lines += notice(splash, battle)
        .map { [$0] }
        ?? Self.worn(splash, unit)
    }
    if winner == .party {
      lines.append(
        String(localized: "Wins the battle")
      )
    }
    return lines
  }

  /// What `strike` does to `struck`, a
  /// line each: its layers worn or
  /// mended (those the party sees), how
  /// it's left, and the skill's status,
  /// said only when the layer it lands
  /// on is seen (a status a skill gives
  /// lands on none: always said); last,
  /// each status it takes off.
  private static func worn(
    _ strike: Strike,
    _ struck: BattleUnit
  ) -> [String] {
    var lines: [String] = []
    for loss in strike.losses
    where struck.shows(loss.layer) {
      lines.append(struck.says(
        loss.layer,
        losing: loss.lost,
        left: loss.left
      ))
    }
    for gain in strike.gains
    where struck.shows(gain.layer) {
      lines.append(struck.says(
        gain.layer,
        gaining: gain.gained,
        now: gain.now
      ))
    }
    if let end = Self.end(strike, struck) {
      lines.append(end)
    }
    let seen = strike.losses.first.map {
      struck.shows($0.layer)
    } ?? true
    if seen {
      lines += [strike.statusLine]
        .compactMap(\.self)
    }
    if let spot = strike.pushed {
      lines.append(struck.pushLine(to: spot))
    }
    lines += [strike.drains?.takes]
      .compactMap(\.self)
    return lines + strike.stripLines
  }

  /// What `strike` leaves `struck`, if
  /// more than worn: knocked out,
  /// exposed, or, landing only on layers
  /// not seen yet, that it lands.
  private static func end(
    _ strike: Strike,
    _ struck: BattleUnit
  ) -> String? {
    if strike.knocksOut {
      return String(localized: "Knocked out")
    }
    if strike.exposes {
      return String(localized: """
        Exposed: the next hit knocks out
        """)
    }
    return struck.landsUnseen(strike)
      ? String(localized: "Lands a hit")
      : nil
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
  /// says: immune, countered, soaked by
  /// a ward (with the hits left in it)
  /// or dodged; none if it does
  /// something.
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
    if let left = strike.warded {
      return String(localized: """
        Its ward soaks it (\(left) left)
        """)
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
  /// 75% left"). Only for a layer shown
  /// (`shows`).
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
