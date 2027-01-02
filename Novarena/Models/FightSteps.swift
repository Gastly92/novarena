import ArenaArt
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

/// Playing the foes' turns, and with
/// auto battle the party's, a step at a
/// time.
extension Fight {
  /// Whether the game plays the turn up,
  /// a step at a time: a foe's, or, with
  /// auto battle (`Settings.autoParty`,
  /// from 0.0.56), a party unit's. The
  /// commander's is always the player's.
  var isPlayed: Bool {
    guard !battle.commanderUp, let actor
    else { return false }
    return actor.side == .foes
      || settings.autoParty
  }

  /// Whether the turns play by
  /// themselves (`playOn`): with auto
  /// battle, on a played turn, once the
  /// matchup is closed (Begin), not
  /// paused (0.0.56's notes: Next then
  /// steps through), nothing asked and
  /// the battle not over.
  var playsOn: Bool {
    settings.autoParty && isPlayed
      && !opening && !paused
      && question == nil && outcome == nil
  }

  /// The speed the turns play on at, none
  /// while they don't: the screen starts
  /// playing afresh when it changes, so a
  /// new speed cuts short a wait begun at
  /// the old one (Dot's review). A wait
  /// cut short takes no step, and the
  /// fresh one waits from now.
  var playback: Settings.Speed? {
    playsOn ? settings.speed : nil
  }

  /// How long to wait before the next
  /// step, in seconds: until what the
  /// arena still has to show has played
  /// (`BattleMotion.settles`), then a
  /// moment to read what it did, as long
  /// as the speed says.
  func pause(at now: Double) -> Double {
    max(motion.settles - now, 0)
      + settings.speed.gap
  }

  /// Moves auto battle on to the next
  /// speed, kept for later fights.
  func faster() {
    settings.keep(settings.speed.next)
  }

  /// Plays the turns by themselves, a
  /// step after each `wait` (in seconds,
  /// `pause`), while it `playsOn` and
  /// `wait` says to go on (false once the
  /// screen has gone). A step taken
  /// during the wait (Next) starts the
  /// wait again, from that step, so it
  /// gets its whole pause.
  func playOn(
    now: @Sendable () -> Double,
    wait: @Sendable (Double) async -> Bool
  ) async {
    while playsOn {
      let mark = battle.log.count
      guard await wait(pause(at: now()))
      else { return }
      if playsOn, battle.log.count == mark {
        advance()
      }
    }
  }

  /// The party's unit who could counter
  /// the foe's next step, a spell, what
  /// it is and the reaction it would
  /// counter with (the one the rules
  /// would pay): the party is asked
  /// before it's cast, if the settings
  /// say to ask. None otherwise.
  var question: CounterAsk? {
    guard settings.counters == .ask,
      isPlayed, let actor,
      case let .use(action) = steps.first,
      let found = battle.countering(
        action.ability, on: action.target
      ),
      battle.units[found.id].side == .party
    else { return nil }
    let spell = actor.unit
      .abilities[action.ability].name
    return CounterAsk(
      reactor: battle.units[found.id],
      spell: spell,
      with: found.with
    )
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
  /// shows something; an action is said
  /// over the arena too (`announced`).
  /// Nothing on a turn played by hand.
  /// The party counters a foe's spell it
  /// can unless the settings say never
  /// (`reacts`).
  func advance() {
    advance(reacting: reacts)
  }

  /// Whether the step up may be met by a
  /// reaction: always on a party unit's
  /// turn (playing itself, a foe's
  /// counter isn't the party's to turn
  /// down); on a foe's, unless the
  /// settings say never.
  var reacts: Bool {
    actor?.side != .foes
      || settings.counters != .never
  }

  /// The same, the party countering a
  /// spell it can only if `reacting`.
  func advance(reacting: Bool) {
    announced = nil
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
    let step = steps.removeFirst()
    let line = announce(step)
    take(step, reacting: reacting)
    announced = line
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
  /// only that the foe is (0.0.54), or
  /// that it shrugs a status off.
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
    if isHidden(layer, of: unit.id) {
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
      let .repairs(unit, layer, _, _),
      let .stops(unit, layer, _):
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
    if case let .stops(_, _, what) = event {
      let status = what.name
      return String(localized: """
        \(name) shrugs off \(status)
        """)
    }
    return String(localized: """
      \(name) is mended
      """)
  }

  /// Plays the foes' turns through, to the
  /// party's turn (or the end), stopping
  /// to ask about a counterspell. Not
  /// while watching: those play by
  /// themselves (`playOn`).
  func skip() {
    guard isPlayed, !settings.autoParty,
      question == nil
    else { return }
    // Keep the party's queued action.
    var saved = motion
    saved.skipFocus()
    while isPlayed, question == nil {
      advance()
    }
    saved.focus(centre)
    motion = saved
  }

  /// The party's answer to `question`:
  /// counter the spell, or not. Foes'
  /// turns go on as the settings say
  /// (watching, they play on by
  /// themselves).
  func answer(_ counters: Bool) {
    advance(reacting: counters)
    if !settings.stepsFoes,
      !settings.autoParty {
      skip()
    }
  }

  /// The choice of the unit on turn, a
  /// foe's by the foes' mind, a party
  /// unit's (auto battle) tactical, as
  /// steps; none on a turn the player
  /// plays.
  private func plan() -> [Step] {
    let side = actor?.side == .foes
      ? mind : .tactical
    guard isPlayed,
      let turn = battle.choice(by: side)
    else { return [] }
    var steps = [Step.begin]
    steps += [turn.before].compactMap(\.self)
      .map(Step.move)
    steps += turn.opens.map(Step.use)
    steps += [turn.action].compactMap(\.self)
      .map(Step.use)
    steps += turn.bonuses.map(Step.use)
    steps += [turn.after].compactMap(\.self)
      .map(Step.move)
    return steps + [.end]
  }
}
