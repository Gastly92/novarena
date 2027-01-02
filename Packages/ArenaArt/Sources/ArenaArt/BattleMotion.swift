import QuartzCore
import RuleSteward

// swiftlint:disable type_body_length
/// Committed motion in world coordinates.
/// Camera changes keep the same clock.
public struct BattleMotion: Equatable {
  /// Only affects newly queued motion.
  public var fast = false

  private var travel: Double {
    fast ? 2 : 1
  }

  var tracks: [Int: [Beat]]

  static let heartDuration = 1.0
  var hearts = [Int: Double]()

  var shots: [Shot] = []
  /// Numbers over units (`Pop`).
  var pops: [Pop] = []
  /// When what was last queued takes
  /// effect: a walk's end, an action's
  /// start, the camera's arrival. A
  /// number with no hit of its own
  /// waits for it.
  var cue = 0.0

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

  public static func models(
    _ battle: Battle,
    catalog: ArtCatalog = .shared
  ) -> [Int: String] {
    var result = [Int: String]()
    for unit in battle.units {
      let key = unit.unit.contentID
      let pack = catalog.pack(key)
      result[unit.id] = pack?.info.unit
    }
    return result
  }

  /// When everything queued has played:
  /// the last walk, swing, pan or pulse.
  public var settles: Double {
    let beats = tracks.values
      .compactMap { $0.last?.end }
    let pulse = hearts.values.max().map {
      $0 + Self.heartDuration
    }
    return max(
      beats.max() ?? 0,
      shots.last?.end ?? 0,
      pulse ?? 0
    )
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
      step.pace = travel
      append(step, for: id)
      frame(Shot(
        beat: step,
        follows: follows
          || old.units[id].side == .foes
      ))
      time = step.end
      point = spot
    }
    cue = time
  }

  /// Play `action`, used from `old` to
  /// `new`. `framed` (a played turn's,
  /// 0.0.80), the view first eases to
  /// hold the unit and its target (or
  /// the spot it's aimed at, 0.0.95),
  /// and the swing waits for it.
  public mutating func perform(
    _ action: Action,
    from old: Battle,
    to new: Battle,
    framed: Bool = false,
    catalog: ArtCatalog = .shared
  ) {
    defer { shove(from: old, to: new) }
    let events = new.log.dropFirst(
      old.log.count
    )
    guard let id = old.next,
      events.contains(where: Self.used),
      old.units.indices.contains(
        action.target
      )
    else { return }
    let actor = old.units[id]
    let skills = actor.unit.abilities
    guard skills.indices.contains(
      action.ability
    ) else { return }
    let key = skills[action.ability]
      .contentID
    let clip = catalog.clip(
      actor.unit.contentID, skill: key
    )
    let aim = action.spot
      ?? old.units[action.target].place
    if framed, aim != actor.place {
      frame(Shot(
        framing: actor.place,
        with: aim,
        began: ready,
        pace: travel
      ))
    }
    let time = ready
    cue = time
    let swing = strike(
      clip,
      action,
      from: old,
      to: new,
      at: time
    )
    respond(
      to: events,
      before: old,
      after: new,
      at: time,
      swing: swing
    )
  }

  private mutating func strike(
    _ clip: Rig.Clip?,
    _ action: Action,
    from old: Battle,
    to new: Battle,
    at time: Double
  ) -> Beat? {
    guard let clip, let id = old.next
    else { return nil }
    let guardID = new.units.first {
      $0.guarded != old.units[$0.id].guarded
    }?.id
    let other = old.units[
      guardID ?? action.target
    ]
    var swing = Beat(
      from: old.units[id].place,
      goal: action.spot ?? other.place,
      began: time
    )
    swing.clip = clip
    swing.radius = action.spot == nil
      ? other.unit.size.radius : 0
    swing.spirit = old.units[id].unit
      .contentID == "ashka"
    swing.pace = swing.spirit
      ? 1 : clip.speed
    append(swing, for: id)
    frame(Shot(beat: swing, follows: false))
    return swing
  }

  private mutating func respond(
    to events: ArraySlice<Event>,
    before old: Battle,
    after battle: Battle,
    at time: Double,
    swing: Beat?
  ) {
    guard let id = old.next else {
      return
    }
    // One response even if the hit
    // carried through several layers.
    var seen = Set<Int>()
    for event in events {
      guard case let .layer(
        unit, _, took, _
      ) = event, took > 0,
        seen.insert(unit.id).inserted
      else { continue }
      let hit = unit.id
      // Her attacks land at frame 61.
      // Start the 31-frame flinch later.
      let delay = swing?.spirit == true
        ? 0.5 / (swing?.pace ?? 1) : 0
      var response = Beat(
        from: old.units[hit].place,
        goal: old.units[id].place,
        began: time + delay
      )
      response.facing = old.units[hit].facing
      response.clip = battle.units[hit].isUp
        ? .recoil : .down
      response.pace = swing?.pace ?? 2
      if swing == nil {
        response.firstFrame = 31
        if seen.count == 1 {
          frame(Shot(
            beat: response, follows: false
          ))
        }
      }
      append(response, for: hit)
    }
  }

  private static func used(
    _ event: Event
  ) -> Bool {
    if case .uses = event {
      return true
    }
    return false
  }

  /// The camera arrives before another
  /// unit starts moving, even if the
  /// player steps through turns quickly.
  private var ready: Double {
    max(CACurrentMediaTime(), settles)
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
    let pause = settles + 0.2 / travel
    let shot = Shot(
      spot: spot,
      began: max(
        CACurrentMediaTime(), pause
      ),
      pace: travel
    )
    frame(shot)
    cue = shot.end
  }

  private mutating func append(
    _ beat: Beat, for id: Int
  ) {
    let now = CACurrentMediaTime()
    tracks[id]?.removeAll { $0.end <= now }
    tracks[id, default: []].append(beat)
  }
}
// swiftlint:enable type_body_length

extension BattleMotion {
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
      began: max(now, settles),
      glides: true,
      centres: centring,
      pace: travel
    ))
  }

  /// Drop the pulse and pan into a turn
  /// the player just skipped.
  public mutating func skipFocus() {
    hearts.removeAll()
    if shots.last?.beat == nil,
      !shots.isEmpty {
      shots.removeLast()
    }
  }

  /// Slide each unit an action knocked
  /// back (0.0.68) from where it stood
  /// in `old` to where it stands in
  /// `new`, at its own pace,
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
      if let hit = tracks[unit.id]?.last,
        hit.clip == .recoil {
        slide.facing = hit.facing
      }
      slide.pace = 2
      append(slide, for: unit.id)
    }
  }
}

public extension BattleMotion {
  /// Anchor regeneration to the turn,
  /// including any queued camera move.
  mutating func regrow(
    _ events: ArraySlice<Event>,
    in battle: Battle
  ) {
    let rosie = RuleSteward.Unit.rosie
    let units = battle.units
    for event in events {
      guard case let .regrows(
        unit, _, gain, _
      ) = event, gain > 0,
        units.indices.contains(unit.id),
        units[unit.id].unit.contentID
          == rosie.contentID
      else { continue }
      hearts[unit.id] = ready
    }
  }
}
