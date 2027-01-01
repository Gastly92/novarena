import RuleSteward

// What the skills say of a skill: on its
// row, and in its Info (from 0.0.54, in
// place of the list).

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

  /// What it does to the unit's next
  /// turn, for a skill's Info.
  var says: String {
    switch self {
    case .light:
      String(localized: """
        Light: the next turn comes sooner
        """)
    case .normal:
      String(localized: "Normal")
    case .heavy:
      String(localized: """
        Heavy: the next turn comes later
        """)
    }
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

  /// What it costs, for its Info: a pool
  /// each, as a list, or "Free".
  var costSays: String {
    let each = costs
      .sorted { $0.key.name < $1.key.name }
      .map {
        String(localized: """
          \($0.value) \($0.key.name)
          """)
      }
    return each.isEmpty
      ? String(localized: "Free")
      : each.formatted(.list(type: .and))
  }

  /// Whether it's the turn's main action
  /// or a bonus one, how many a turn, and
  /// which of `all` (its unit's skills)
  /// share those uses: Isolde's two
  /// cantrips spend one a turn between
  /// them (Dot, on 0.0.54).
  func actionSays(
    among all: [Ability]
  ) -> String {
    guard let bonus else {
      return String(localized: "Main action")
    }
    let uses = String(localized: """
      Bonus action, \(bonus.perTurn) a turn
      """)
    let others = all.filter {
      $0.name != name
        && $0.bonus?.group == bonus.group
    }
    guard !others.isEmpty else {
      return uses
    }
    let names = others.map(\.name)
      .formatted(.list(type: .and))
    return String(localized: """
      \(uses), shared with \(names)
      """)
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
  /// or weak on, and what it can't touch.
  /// In its Info (0.0.49's feedback; from
  /// 0.0.54, in place of the list).
  var matchupLines: [String] {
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
      none.map {
        String(localized: """
          No effect on \($0)
          """)
      },
    ]
    return lines.compactMap(\.self)
  }

  /// What it does besides, a line each:
  /// what it carries on through once
  /// broken, where it lands, what it
  /// passes through, the status it
  /// leaves, its area, what it takes
  /// off and what it preys on; "None"
  /// if nothing.
  func effectLines(
    at intensity: Intensity
  ) -> [String] {
    let plain = [
      aimLine,
      carryLine,
      depthLine,
      Self.list(ignores).map {
        String(localized: """
          Passes through \($0)
          """)
      },
    ]
    .compactMap(\.self)
    let leaves = inflicts?
      .lines(at: intensity)
    let gives = grants?
      .gives(at: intensity)
    let lines = plain
      + (leaves ?? [])
      + (gives ?? [])
      + [
        splash?.line, pushLine, drain?.line,
        stripLine, preyLine,
      ]
      .compactMap(\.self)
    return lines.isEmpty
      ? [String(localized: "None")] : lines
  }

  /// What a blow off the front does
  /// (D4), or that it's the same from
  /// every side.
  var facingLine: String {
    angleLine ?? String(localized: """
      The same from every side
      """)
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

  /// What a blow off the front does (D4).
  private var angleLine: String? {
    switch angle {
    case nil:
      nil
    case let .sweep(most):
      String(localized: """
        Up to \(most)% more the further \
        round from the front it lands
        """)
    case let .backstab(more):
      String(localized: """
        \(more)% more from behind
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
