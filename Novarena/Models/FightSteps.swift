import Foundation
import RuleSteward

/// A step of a turn, for playing foes'
/// turns one at a time, so the screen can
/// show (and later animate) each: the
/// turn starting (passives take hold), a
/// move, an action, the end.
enum Step: Equatable {
  case begin
  case move(Point)
  case use(Action)
  case end
}

/// Playing the foes' turns a step at a
/// time.
extension Fight {
  /// Whether it's a foe's turn, to be
  /// played a step at a time.
  var isFoesTurn: Bool {
    !battle.commanderUp
      && actor?.side == .foes
  }

  /// The party's unit who could counter
  /// the foe's next step, a spell, and
  /// what it is: the party is asked
  /// before it's cast, if the settings
  /// say to ask. None otherwise.
  var question: (
    reactor: BattleUnit, spell: String
  )? {
    guard settings.counters == .ask,
      isFoesTurn, let actor,
      case let .use(action) = steps.first,
      let id = battle.counter(
        action.ability, on: action.target
      ),
      battle.units[id].side == .party
    else { return nil }
    let spell = actor.unit
      .abilities[action.ability].name
    return (battle.units[id], spell)
  }

  /// Whether it's the party's commander's
  /// turn.
  var isCommanding: Bool {
    battle.commanderUp
  }

  /// Plays the next step of the foes'
  /// turns, planning the next foe's turn
  /// once one ends; what it logged goes in
  /// `shown`. A turn's end, which shows
  /// nothing, goes with the step after
  /// (the next turn's start), so each step
  /// shows something. Nothing on the
  /// party's turn. The party counters a
  /// spell it can unless the settings say
  /// never.
  func advance() {
    advance(
      reacting: settings.counters != .never
    )
  }

  /// The same, the party countering a
  /// spell it can only if `reacting`.
  func advance(reacting: Bool) {
    if steps.first == .end {
      take(steps.removeFirst())
    }
    if steps.isEmpty {
      steps = plan()
    }
    guard !steps.isEmpty else {
      return
    }
    let mark = battle.log.count
    take(
      steps.removeFirst(), reacting: reacting
    )
    shown = battle.log[mark...]
      .map(says)
  }

  /// What `event` says on screen: a turn's
  /// start in words, the rest as logged
  /// (`logged`).
  func says(_ event: Event) -> String {
    if case let .turn(name, _) = event {
      return String(
        localized: "\(name)'s turn begins"
      )
    }
    return logged(event)
  }

  /// `event`'s log line, with what's left
  /// of an ally's layer, in percent, once
  /// it takes a hit ("Gerald's Plate -1004
  /// (1556), 60% left"; from 0.0.47). A
  /// foe's layer not seen yet isn't
  /// named, hit or mended: the line says
  /// only that the foe is (0.0.54).
  func logged(_ event: Event) -> String {
    let line = event.description
      .trimmingCharacters(in: .whitespaces)
    guard
      case let (unit, layer)? =
        Self.layer(of: event),
      let index = battle.units[unit.id].unit
        .layers
        .firstIndex(where: {
          $0.name == layer
        })
    else {
      return line
    }
    let struck = battle.units[unit.id]
    if !struck.shows(index) {
      return Self.hidden(
        unit.name, event: event
      )
    }
    guard struck.side == .party,
      case let .layer(_, _, _, left) = event
    else {
      return line
    }
    let whole = struck.unit.layers[index]
    let part = BattleUnit.percent(
      left, of: whole.points
    )
    .formatted(.percent)
    return String(
      localized: "\(line), \(part) left"
    )
  }

  /// The unit and layer `event` hits or
  /// mends, if it's about one layer.
  static func layer(
    of event: Event
  ) -> (Struck, String)? {
    switch event {
    case let .layer(unit, layer, _, _),
      let .mends(unit, layer, _, _),
      let .regrows(unit, layer, _, _),
      let .recharges(unit, layer, _, _),
      let .repairs(unit, layer, _, _):
      (unit, layer)
    default:
      nil
    }
  }

  /// What `event` on `name`'s layer not
  /// seen yet says: that `name` is hit
  /// or mended, not where or by how much,
  /// nor that there's a layer there.
  static func hidden(
    _ name: String,
    event: Event
  ) -> String {
    if case .layer = event {
      return String(localized: """
        \(name) is hit
        """)
    }
    return String(localized: """
      \(name) is mended
      """)
  }

  /// Plays the foes' turns through, to the
  /// party's turn (or the end), stopping
  /// to ask about a counterspell.
  func skip() {
    guard isFoesTurn, question == nil else {
      return
    }
    // Keep the party's queued action.
    var saved = motion
    saved.skipFocus()
    while isFoesTurn, question == nil {
      advance()
    }
    saved.focus(centre)
    motion = saved
  }

  /// The party's answer to `question`:
  /// counter the spell, or not. Foes'
  /// turns go on as the settings say.
  func answer(_ counters: Bool) {
    advance(reacting: counters)
    if !settings.stepsFoes {
      skip()
    }
  }

  /// The foe on turn's choice, by the
  /// foes' mind, as steps; none on the
  /// party's turn.
  private func plan() -> [Step] {
    guard isFoesTurn,
      let turn = battle.choice(by: mind)
    else { return [] }
    var steps = [Step.begin]
    steps += [turn.before].compactMap(\.self)
      .map(Step.move)
    steps += [turn.action].compactMap(\.self)
      .map(Step.use)
    steps += turn.bonuses.map(Step.use)
    steps += [turn.after].compactMap(\.self)
      .map(Step.move)
    return steps + [.end]
  }
}
