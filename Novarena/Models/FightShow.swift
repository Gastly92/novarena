import RuleSteward

/// How the arena shows a step taken: its
/// motion, the numbers over units hit or
/// mended, and a played action said
/// first (0.0.76's notes: a foe's attack
/// felt abrupt).
extension Fight {
  /// Shows `step`, taken from `before`:
  /// the walk, the camera following a
  /// `played` one; the action, the view
  /// first holding both units if
  /// `played`, then back on the unit on
  /// turn, in case it does more; a
  /// turn's end, on to the next unit.
  /// What it cost or mended goes over
  /// each unit before the view moves on.
  /// A unit that fell walking takes no
  /// more steps.
  func stage(
    _ step: Step,
    from before: Battle,
    played: Bool
  ) {
    var returns = step == .end
    if fell(from: before) {
      steps = []
      returns = true
    }
    switch step {
    case .begin, .end:
      break
    case .move:
      motion.walk(
        from: before,
        to: battle,
        follows: played
      )
    case let .use(action):
      motion.perform(
        action,
        from: before,
        to: battle,
        framed: played
      )
      returns = played
    }
    number(from: before.log.count)
    if returns {
      motion.focus(centre)
    }
  }

  /// Whether the unit on turn in `before`
  /// is out by now (fire it walked into).
  private func fell(
    from before: Battle
  ) -> Bool {
    before.next.map {
      !battle.units[$0].isUp
    } == true
  }

  /// Shows a turn ended by hand, from
  /// `before`: its walk, what its end
  /// cost (fire underfoot, a burn), then
  /// on to the next unit.
  func settle(from before: Battle) {
    motion.walk(from: before, to: battle)
    number(from: before.log.count)
    motion.focus(centre)
  }

  /// Puts the numbers of the log's
  /// events from `mark` on over units
  /// (`pops`).
  func number(from mark: Int) {
    let events = battle.log.dropFirst(mark)
    motion.regrow(events, in: battle)
    for pop in pops(events) {
      motion.pop(pop.amount, over: pop.id)
    }
  }

  /// The numbers `events` put over
  /// units, in the units' order: what
  /// each lost (below zero), then what
  /// each was mended, by a skill or the
  /// commander's Restore. Only
  /// over layers the party has seen: the
  /// log doesn't say how hard a hidden
  /// one was hit either (`logged`).
  func pops(
    _ events: ArraySlice<Event>
  ) -> [(id: Int, amount: Int)] {
    var lost = [Int: Int]()
    var mended = [Int: Int]()
    for event in events {
      if case let .layer(
        unit, layer, took, _
      ) = event,
        !isHidden(layer, of: unit.id) {
        lost[unit.id, default: 0] += took
      }
      if case let .mends(
        unit, layer, gained, _
      ) = event,
        !isHidden(layer, of: unit.id) {
        mended[unit.id, default: 0] += gained
      }
    }
    let hits = lost.map { ($0, -$1) }
    return (hits + mended.map { ($0, $1) })
      .filter { $0.1 != 0 }
      .sorted { $0 < $1 }
      .map { (id: $0.0, amount: $0.1) }
  }

  /// Whether unit `id`'s layer named
  /// `layer` is one the party hasn't
  /// seen yet.
  func isHidden(
    _ layer: String, of id: Int
  ) -> Bool {
    let unit = battle.units[id]
    let index = unit.unit.layers
      .firstIndex { $0.name == layer }
    return index.map {
      !unit.shows($0)
    } ?? false
  }

  /// What a played `step` says over the
  /// arena as it's taken: who uses which
  /// skill, and on whom if it's another
  /// (a wall too). None for a step that
  /// isn't an action.
  func announce(_ step: Step) -> String? {
    guard case let .use(action) = step,
      let actor
    else { return nil }
    let name = actor.unit.name
    let skill = actor.unit
      .abilities[action.ability]
    let does = skill.name
    if skill.aim == .around
      || action.target == actor.id {
      return String(
        localized: "\(name) uses \(does)"
      )
    }
    let target = battle.name(
      of: action.target
    )
    return String(localized: """
      \(name) targets \(target) \
      with \(does)
      """)
  }
}
