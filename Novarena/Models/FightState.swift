import Foundation
import RuleSteward

/// What a fight shows of the battle, and
/// what follows a step by itself: the turn
/// ending once nothing's left, the foes'
/// turns beginning.
extension Fight {
  /// The unit whose turn it is.
  var actor: BattleUnit? {
    battle.next.map { battle.units[$0] }
  }

  /// Whether the arena shades where the
  /// unit on turn can move: with Move on
  /// (the cue that taps plan a walk), or
  /// a skill picked (drags move the ghost
  /// into reach).
  var showsRange: Bool {
    actor != nil && (moving || chosen != nil)
  }

  /// The unit ringed as on turn: none
  /// while the commander acts.
  var ringed: Int? {
    isCommanding ? nil : actor?.id
  }

  /// Everyone up, in turn order.
  var queue: [BattleUnit] {
    battle.queue.map { battle.units[$0] }
  }

  /// One side's units, in list order.
  func units(_ side: Side) -> [BattleUnit] {
    battle.units.filter { $0.side == side }
  }

  /// One side's units still up.
  func standing(
    _ side: Side
  ) -> [BattleUnit] {
    units(side).filter(\.isUp)
  }

  /// Everyone knocked out, party first.
  var fallen: [BattleUnit] {
    battle.units.filter { !$0.isUp }
  }

  /// The log's lines, newest first.
  var latest: [String] {
    battle.log.reversed().map(logged)
  }

  /// The Use button's words for the planned
  /// skill: "Use Pillar of Light on Rosie",
  /// or on the unit itself, "Use Mend Wounds
  /// on self", or with no target, "Use
  /// Seismic Slam"; none without a plan.
  var useTitle: String? {
    guard let aimed, let actor else {
      return nil
    }
    let skill = actor.unit
      .abilities[aimed.ability].name
    guard !sweeps(aimed.ability),
      aimed.spot == nil
    else {
      return String(
        localized: "Use \(skill)"
      )
    }
    guard aimed.target != actor.id else {
      return String(
        localized: "Use \(skill) on self"
      )
    }
    let name = battle.name(of: aimed.target)
    return String(
      localized: "Use \(skill) on \(name)"
    )
  }

  /// What the commander restoring ally
  /// `id` would mend, as its row says it
  /// ("Plate +475: 900 → 1,375 of 1,900"),
  /// a line for each layer it reaches;
  /// none if it can't.
  func restoreSays(_ id: Int) -> String? {
    let unit = battle.units[id]
    return battle.forecast(.restore(id))?
      .gains
      .map {
        unit.says(
          $0.layer,
          gaining: $0.gained,
          now: $0.now
        )
      }
      .joined(separator: "\n")
  }

  /// Whether Leave asks first: while the
  /// battle is still being fought.
  var asksToLeave: Bool {
    outcome == nil
  }

  /// Who won, once someone has.
  var outcome: String? {
    battle.winner.map {
      $0 == .party
        ? String(localized: "The party wins")
        : String(localized: "The foes win")
    }
  }

  /// What the planned move would cost, in
  /// centimetres, if one is planned.
  var planned: Int? {
    ghost.map { battle.cost(to: $0) }
  }

  /// What's left of the unit on turn's
  /// movement, before the planned move.
  var moveLeft: Int {
    battle.moveLeft
  }

  /// Whether the planned skill reaches its
  /// target from the planned spot.
  var canUse: Bool {
    aimed.map { inReach($0.target) }
      ?? false
  }

  /// Whether the planned skill reaches its
  /// target from the planned spot: "In
  /// reach", or how far short it falls in
  /// the unit's own measure, and whether
  /// no walk this turn gets there; in
  /// range but blocked, why ("Out of
  /// sight" for a wall between), so the
  /// foot says it with Info open too (Dot,
  /// on 0.0.54). None without a plan.
  var reachSays: String? {
    guard let aimed, let actor else {
      return nil
    }
    guard !canUse else {
      return String(localized: "In reach")
    }
    guard let short = battle.shortfall(
      aimed.ability,
      from: ghost ?? actor.place,
      to: aimed.target
    ), short > 0 else {
      return preview(of: aimed.target).first
    }
    let measure = actor.unit.pools.first {
      $0.kind == .movement
    }?.measure ?? .step
    let gap = measure.says(short)
    let later = battle.approach(
      aimed.ability, on: aimed.target
    )?.action == nil
    guard later else {
      return String(localized: """
        Out of reach: \(gap) short
        """)
    }
    return String(localized: """
      Out of reach this turn: \(gap) short
      """)
  }

  /// Ends the turn, if the settings say so
  /// and the unit on turn has no skill it
  /// can use on anyone from where it
  /// stands (none it can pay for, or none
  /// that reaches) and no movement left.
  func endIfDone() {
    guard settings.endsTurns, !isPlayed,
      !isCommanding, let actor
    else { return }
    let left = actor.unit.abilities.indices
      .contains(where: reachesAnyone)
    if !left, battle.moveLeft == 0 {
      endTurn()
    }
  }

  /// After a step by hand: ends the turn
  /// if nothing's left to do, or, if the
  /// unit fell walking and a foe is up,
  /// plays that.
  func goOn() {
    if isPlayed {
      foesGo()
    } else {
      endIfDone()
    }
  }

  /// Whether the unit on turn can still
  /// use a skill (`Battle.canUse`).
  var hasSkillLeft: Bool {
    actor.map {
      $0.unit.abilities.indices
        .contains(where: battle.canUse)
    } == true
  }

  /// What tells one turn from the next
  /// (`turnKey`): whose, when, and
  /// whether it's the commander's.
  var turnNow: [Int]? {
    actor.map {
      [
        $0.id, $0.nextTurn,
        isCommanding ? 1 : 0,
      ]
    }
  }

  /// Whether the unit on turn can use
  /// `ability` on someone from where it
  /// stands; one aimed at a spot, on
  /// the ground at its feet, as it
  /// needs nobody there (Dot's review
  /// of 0.0.95); a cone or a line,
  /// toward someone (`action(_:on:)`).
  private func reachesAnyone(
    _ ability: Int
  ) -> Bool {
    let feet = actor.map {
      Action(
        ability, on: $0.id, at: $0.place
      )
    }
    let spots = blast(ability) == nil
      ? [] : [feet].compactMap(\.self)
    let all = spots + battle.units.map {
      action(ability, on: $0.id)
    }
    return battle.canUse(ability)
      && all.contains {
        let turn = Turn(action: $0)
        return (try? battle.forecast(turn))
          != nil
      }
  }

  /// The foes' turn, if one is up, begins:
  /// a step at a time, or played through,
  /// as the settings say. Watching (auto
  /// battle), it plays by itself
  /// (`playOn`) instead.
  func foesGo() {
    guard isPlayed, !settings.autoParty
    else { return }
    if settings.stepsFoes {
      advance()
    } else {
      skip()
    }
  }
}

/// A seat in the turn order: a unit (its
/// place among the units), or the
/// commander.
enum Seat {
  case unit(BattleUnit, place: Int)
  case commander
}
