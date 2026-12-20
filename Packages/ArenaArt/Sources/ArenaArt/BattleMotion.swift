import QuartzCore
import RuleSteward

/// Committed motion in world coordinates.
/// Camera changes keep the same clock.
public struct BattleMotion: Equatable {
  var tracks: [Int: [Beat]]

  var shots: [Shot] = []
  /// How fast what's queued from now on
  /// plays: 2 is twice as fast (auto
  /// battle's very fast).
  public var pace = 1.0

  public init() {
    tracks = [:]
  }

  /// Sample moving feet for picking. A
  /// queued walk waits at its first spot.
  /// Finished tracks use the rules again.
  public func feet(
    at now: Double
  ) -> [Int: Point] {
    tracks.compactMapValues { beats in
      guard let beat = beats.first(where: {
        $0.end > now
      }) else { return nil }
      let spot = beat.position(now)
      return Point(
        x: Int(spot.x.rounded()),
        y: Int(spot.y.rounded())
      )
    }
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

  /// When everything queued has played:
  /// the last walk, swing or camera move.
  public var settles: Double {
    let beats = tracks.values
      .compactMap { $0.last?.end }
    return (beats + [shots.last?.end ?? 0])
      .max() ?? 0
  }

  /// Walk the unit on turn from where it
  /// stood in `old` to where it stands in
  /// `new`, the camera following it if
  /// `follows` (a foe's walk, or a party
  /// unit's playing itself).
  public mutating func walk(
    from old: Battle,
    to new: Battle,
    follows: Bool = false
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
    var time = ready
    let start = time
    for spot in route where spot != point {
      var step = Beat(
        from: point,
        goal: spot,
        began: time
      )
      step.departure = start
      step.pace = pace
      append(step, for: id)
      frame(Shot(
        beat: step,
        follows: follows
          || old.units[id].side == .foes
      ))
      time = step.end
      point = spot
    }
  }

  /// Slide each unit an action knocked
  /// back (0.0.68) from where it stood
  /// in `old` to where it stands in
  /// `new`, twice as fast as a walk,
  /// once what's queued for it has
  /// played. Each action ends with it
  /// (`perform`).
  mutating func shove(
    from old: Battle,
    to new: Battle
  ) {
    let time = ready
    for unit in new.units {
      let start = old.units[unit.id].place
      guard unit.id != old.next,
        unit.place != start
      else { continue }
      let last = tracks[unit.id]?.last?.end
      var slide = Beat(
        from: start,
        goal: unit.place,
        began: max(time, last ?? 0)
      )
      slide.pace = pace * 2
      append(slide, for: unit.id)
    }
  }

  public mutating func perform(
    _ action: Action,
    from old: Battle,
    to new: Battle
  ) {
    defer { shove(from: old, to: new) }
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
    let time = ready
    var swing = Beat(
      from: actor.place,
      goal: other.place,
      began: time
    )
    swing.clip = .holyBlade
    swing.radius = other.unit.size.radius
    swing.pace = pace
    append(swing, for: id)
    frame(Shot(beat: swing, follows: false))
    if let hit {
      var response = Beat(
        from: other.place,
        goal: actor.place,
        began: time
      )
      response.clip = .recoil
      response.pace = pace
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

  /// The camera arrives before another
  /// unit starts moving, even if the
  /// player steps through turns quickly.
  private var ready: Double {
    max(
      CACurrentMediaTime(),
      shots.last?.end ?? 0
    )
  }

  private mutating func frame(
    _ shot: Shot
  ) {
    let now = CACurrentMediaTime()
    shots.removeAll { $0.end <= now }
    shots.append(shot)
  }

  /// Leave time to see the last result.
  public mutating func focus(
    _ spot: Point
  ) {
    let pause = (shots.last?.end ?? 0)
      + 0.2 / pace
    frame(Shot(
      spot: spot,
      began: max(
        CACurrentMediaTime(), pause
      ),
      pace: pace
    ))
  }

  /// Ease to a target picked, with the
  /// turn start's easing, from wherever
  /// the view is: a pick still easing
  /// gives way to the latest. Only as far
  /// as keeps it in view, or, `centring`,
  /// all the way to it (0.0.54's notes:
  /// the commander's ally).
  public mutating func glide(
    to spot: Point,
    centring: Bool = false
  ) {
    let now = CACurrentMediaTime()
    shots.removeAll {
      $0.glides && $0.end > now
    }
    frame(Shot(
      spot: spot,
      began: max(now, shots.last?.end ?? 0),
      glides: true,
      centres: centring
    ))
  }

  /// Drop the pending pan into a turn
  /// the player just skipped.
  public mutating func skipFocus() {
    if shots.last?.beat == nil,
      !shots.isEmpty {
      shots.removeLast()
    }
  }

  private mutating func append(
    _ beat: Beat, for id: Int
  ) {
    let now = CACurrentMediaTime()
    tracks[id]?.removeAll { $0.end <= now }
    tracks[id, default: []].append(beat)
  }
}
