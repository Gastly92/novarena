import Foundation
import RuleSteward

/// What the picked skill would do, and on
/// whom it can be used.
extension Fight {
  /// What the picked skill would do to
  /// unit `id`, from the planned spot, a
  /// line each; none until one is picked,
  /// or if it can't be used on `id` (an
  /// ally for an attack, a foe for a heal,
  /// anyone down), except "Nothing to
  /// mend" on an ally a heal can't help;
  /// why if it can't reach, or falls on
  /// its way (`Fight.falls`).
  func preview(of id: Int) -> [String] {
    preview(of: id, with: chosen)
  }

  /// The same for `skill` (or none), picked
  /// or not, so the skill list can say
  /// what each would do.
  func preview(
    of id: Int,
    with skill: Int?
  ) -> [String] {
    guard let turn = plan(
      on: id, with: skill
    ) else { return [] }
    // One aimed at a spot is on the unit
    // using it: its row, not `id`'s, or
    // it'd say that unit takes it
    // instead (Dot's review of 0.0.95).
    let row = turn.action?.target ?? id
    do {
      let lines = try battle.forecast(turn)
        .lines(for: row, in: battle)
      guard lines.isEmpty,
        blast(skill) != nil
      else { return lines }
      return [
        String(localized: "Catches no one"),
      ]
    } catch .outOfReach {
      return [
        String(localized: "Out of reach"),
      ]
    } catch .unseen {
      return [
        String(localized: "Out of sight"),
      ]
    } catch .falls {
      return [Self.falls]
    } catch .badTarget
      where unhurt(id, by: skill) {
      return [whyNot(id, by: skill)]
    } catch {
      return []
    }
  }

  /// Whether unit `id` is an ally up that
  /// heal `index` has nothing to mend on
  /// (it can't be aimed at, but should say
  /// why); never a wall.
  private func unhurt(
    _ id: Int,
    by index: Int?
  ) -> Bool {
    guard battle.units.indices.contains(id)
    else { return false }
    let skill = index.flatMap {
      actor?.unit.abilities[$0]
    }
    let unit = battle.units[id]
    return skill?.kind.heals == true
      && unit.isUp
      && unit.side == actor?.side
  }

  /// Whether the picked skill, from the
  /// planned spot, reaches unit `id` and
  /// can be used on it.
  func inReach(_ id: Int) -> Bool {
    inReach(id, with: chosen)
  }

  /// The same for `skill`; with no
  /// target (`sweeps`) or aimed at a
  /// spot, whether it catches `id`, or
  /// it's the unit on turn and it can
  /// be used.
  private func inReach(
    _ id: Int,
    with skill: Int?
  ) -> Bool {
    guard let forecast = outlook(
      on: id, with: skill
    ) else { return false }
    let aims = !sweeps(skill)
      && blast(skill) == nil
    return aims || forecast.hits.contains {
      $0.hit == id
    }
  }

  /// Whether `skill` can reach unit `id`
  /// this turn: from the planned spot, or
  /// after a walk.
  private func reaches(
    _ id: Int,
    with skill: Int
  ) -> Bool {
    inReach(id, with: skill)
      || battle.approach(skill, on: id)?
      .action != nil
  }

  /// Whether the picked skill can be used
  /// on unit `id` at all, in reach or not:
  /// an attack on a foe up, a heal on an
  /// ally it can mend.
  func canAim(at id: Int) -> Bool {
    canAim(at: id, with: chosen)
  }

  /// Whether `skill` can be used on unit
  /// `id` at all, in reach or not.
  func canAim(
    at id: Int,
    with skill: Int?
  ) -> Bool {
    guard let turn = plan(
      on: id, with: skill
    ) else {
      return false
    }
    do {
      _ = try battle.forecast(turn)
      return true
    } catch .badTarget {
      return false
    } catch {
      return true
    }
  }

  /// The turn order once this turn ends
  /// (with the planned move, and the
  /// picked skill on the first unit it
  /// reaches, if any), showing where the
  /// unit on turn lands, whatever the
  /// turn: acting, only moving or
  /// waiting; none on a foe's turn, once
  /// it's over, or if it would end the
  /// battle.
  var queueAfter: [BattleUnit] {
    (afterTurn?.queue ?? []).map {
      battle.units[$0]
    }
  }

  /// The turn order shown, a seat each:
  /// the order after this turn (or, with
  /// none to plan, as it stands), with the
  /// commander's seat where its turn falls;
  /// none once it's over.
  var seats: [Seat] {
    let after = afterTurn
    let ids = after?.queue ?? battle.queue
    guard !ids.isEmpty else {
      return []
    }
    let slot = after.map(\.commanderSlot)
      ?? battle.commanderSlot(in: ids)
    var all = ids.enumerated().map {
      Seat.unit(
        battle.units[$0.element],
        place: $0.offset
      )
    }
    if let slot {
      all.insert(.commander, at: slot)
    }
    return all
  }

  /// What this turn would do (with the
  /// picked skill on the first unit it
  /// reaches, if any); none on a foe's or
  /// the commander's turn, once it's over,
  /// or if it would end the battle.
  private var afterTurn: Forecast? {
    guard !isPlayed, !isCommanding else {
      return nil
    }
    let mine = aimed.map {
      Turn(before: ghost, action: $0)
    }
    let turns = [mine].compactMap(\.self)
      + battle.units
      .compactMap { plan(on: $0.id) }
      + [Turn(before: ghost)]
    let forecasts = turns.compactMap {
      try? battle.forecast($0)
    }
    let after = forecasts.first {
      $0.strike != nil
    } ?? forecasts.last
    return after?.queue.isEmpty == false
      ? after : nil
  }

  /// What the picked skill would do to
  /// unit `id` from the planned spot, for
  /// its bars (D3): none until one is
  /// picked, if it can't be used, or if
  /// it would land on someone else (a
  /// bodyguard stepping in); what its
  /// area does, for a unit it catches
  /// (0.0.72). On the commander's turn,
  /// what the order aimed at it would
  /// mend (0.0.79).
  func projection(on id: Int) -> Strike? {
    if let plannedOrder, orderTarget == id {
      return battle.forecast(plannedOrder)
    }
    return outlook(on: id, with: chosen)?
      .hits.first { $0.hit == id }
  }

  /// The rest of the turn using the picked
  /// skill on unit `id` from the planned
  /// spot; none until a skill is picked.
  private func plan(on id: Int) -> Turn? {
    plan(on: id, with: chosen)
  }

  /// The rest of the turn using `skill`
  /// on `id` from the planned spot (one
  /// aimed at a spot, on its spot:
  /// `action(_:on:)`).
  func plan(
    on id: Int,
    with skill: Int?
  ) -> Turn? {
    skill.map {
      Turn(
        before: ghost,
        action: action($0, on: id)
      )
    }
  }

  /// The units a skill looks to, best
  /// first: the unit picked, then the
  /// last one a skill hit this turn.
  private var looks: [Int] {
    [picked?.id, lastTarget]
      .compactMap(\.self)
  }

  /// The unit `skill` previews against
  /// and, once picked, aims at if it can
  /// (`choose`): the unit picked, if up
  /// and on the side the skill is for,
  /// even one it can't be used on, so it
  /// says why ("Nothing to mend"); else
  /// the last one hit this turn, if it
  /// can be used on it; else, for a heal,
  /// the most worn ally it can mend (from
  /// 0.0.44: a heal looked past the ally
  /// picked to the foe last hit, and
  /// found no one). A skill with no
  /// target is planned on the unit on
  /// turn.
  func target(for skill: Int) -> Int? {
    if sweeps(skill) {
      return actor?.id
    }
    if let picked, picked.isUp,
      isFor(skill, picked) {
      return picked.id
    }
    if let lastTarget,
      canAim(at: lastTarget, with: skill) {
      return lastTarget
    }
    return mostWorn(for: skill)
  }

  /// Whether `skill` is for `unit`'s
  /// side: a heal for the actor's, an
  /// attack for the other.
  private func isFor(
    _ skill: Int,
    _ unit: BattleUnit
  ) -> Bool {
    let heals = actor?.unit
      .abilities[skill].kind.heals
    let ally = unit.side == actor?.side
    return heals == ally
  }

  /// The ally heal `skill` can be used on
  /// with the most of its layers worn
  /// away, the unit on turn too, one it
  /// can reach this turn first (Dot's
  /// review: a worse-hurt ally out of
  /// reach won over one beside it); none
  /// for an attack.
  private func mostWorn(
    for skill: Int
  ) -> Int? {
    guard let actor,
      actor.unit.abilities[skill].kind.heals
    else { return nil }
    return battle.units
      .filter {
        canAim(at: $0.id, with: skill)
      }
      .map {
        (
          reaches($0.id, with: skill)
            ? 1 : 0,
          $0.worn,
          $0.id
        )
      }
      .max(by: <)?
      .2
  }

  /// The target the skill list names,
  /// before a skill is planned (then the
  /// target's own row says it): the first
  /// of `looks` some skill can be used
  /// on; none if none. A skill that can't
  /// be used on it previews against its
  /// own target (`skillPreview`).
  var focus: Int? {
    guard aimed == nil else {
      return nil
    }
    let skills = actor?.unit.abilities
      .indices ?? 0..<0
    return looks.first { id in
      skills.contains {
        canAim(at: id, with: $0)
      }
    }
  }

  /// What skill `index` would do to its
  /// target (`target(for:)`), before a
  /// skill is planned: the same target
  /// `choose` aims it at (Dot's review),
  /// named first when it isn't the
  /// focus; nothing without one, or for
  /// a skill the unit on turn hasn't
  /// (from 0.0.46: SwiftUI drew a row of
  /// the last unit's skill list once more
  /// as the turn passed, and the next
  /// unit, with fewer skills, crashed the
  /// app).
  func skillPreview(
    _ index: Int
  ) -> [String] {
    guard aimed == nil,
      actor?.unit.abilities.indices
        .contains(index) == true,
      let unit = target(for: index)
    else {
      return []
    }
    let lines = preview(
      of: unit, with: index
    )
    guard unit != focus, !sweeps(index)
    else { return lines }
    let name = battle.name(of: unit)
    return [
      String(localized: "Against \(name)"),
    ] + lines
  }
}

private extension BattleUnit {
  /// The points its layers have lost.
  var worn: Int {
    unit.layers.map(\.points).reduce(0, +)
      - layers.reduce(0, +)
  }
}
