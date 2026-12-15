import QuartzCore
import RuleSteward

/// Committed motion in world coordinates.
/// Camera changes keep the same clock.
public struct BattleMotion: Equatable {
  var tracks: [Int: [Beat]]

  public init() {
    tracks = [:]
  }

  public static func knights(
    _ battle: Battle
  ) -> Set<Int> {
    let knights = battle.units.filter {
      $0.unit.name == RuleSteward.Unit
        .gerald.name
    }
    return Set(knights.map(\.id))
  }

  public mutating func walk(
    from old: Battle, to new: Battle
  ) {
    guard let id = old.next else {
      return
    }
    var point = old.units[id].place
    let end = new.units[id].place
    guard point != end else {
      return
    }
    var route = old.path(to: end) ?? [end]
    if route.last != end {
      route.append(end)
    }
    var time = ready(id)
    let start = time
    for spot in route where spot != point {
      var step = Beat(
        from: point,
        goal: spot,
        began: time
      )
      step.departure = start
      append(step, for: id)
      time = step.end
      point = spot
    }
  }

  public mutating func perform(
    _ action: Action,
    from old: Battle,
    to new: Battle
  ) {
    let events = new.log.dropFirst(
      old.log.count
    )
    guard let id = old.next,
      Self.knights(old).contains(id),
      events.contains(where: Self.blade)
    else { return }
    let hit = events.compactMap(Self.victim)
      .first
    // Interception precedes ward and dodge.
    // Only the guard spends this reaction.
    let guardID = new.units.first {
      $0.guarded != old.units[$0.id].guarded
    }?.id
    let target = guardID ?? hit
      ?? action.target
    guard old.units.indices.contains(target)
    else { return }
    let actor = old.units[id]
    let other = old.units[target]
    let time = max(ready(id), ready(target))
    var swing = Beat(
      from: actor.place,
      goal: other.place,
      began: time
    )
    swing.clip = .holyBlade
    swing.radius = other.unit.size.radius
    append(swing, for: id)
    if let hit {
      var response = Beat(
        from: other.place,
        goal: actor.place,
        began: time
      )
      response.clip = .recoil
      append(response, for: hit)
    }
  }

  private static func blade(
    _ event: Event
  ) -> Bool {
    if case let .uses(_, skill, _) = event {
      return skill == "Holy Blade"
    }
    return false
  }

  private static func victim(
    _ event: Event
  ) -> Int? {
    if case let .layer(unit, _, _, _) =
      event {
      return unit.id
    }
    return nil
  }

  private func ready(_ id: Int) -> Double {
    max(
      CACurrentMediaTime(),
      tracks[id]?.last?.end ?? 0
    )
  }

  private mutating func append(
    _ beat: Beat, for id: Int
  ) {
    let now = CACurrentMediaTime()
    tracks[id]?.removeAll { $0.end <= now }
    tracks[id, default: []].append(beat)
  }
}
