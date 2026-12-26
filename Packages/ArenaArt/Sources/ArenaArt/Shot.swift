import Foundation
import RuleSteward

/// One camera cue on the pose clock.
struct Shot: Equatable {
  let beat: Beat?
  let target: Point
  let follows: Bool
  let began: Double
  let end: Double
  /// A pick's pan: only as far as keeps
  /// the target in view, none if it is.
  let glides: Bool
  /// A pick's pan all the way to the
  /// target, which ends centred.
  let centres: Bool
  /// How fast it plays (`Beat.pace`).
  let pace: Double
  /// The other end of a pair framed
  /// before a played action (0.0.80):
  /// the view eases to hold both, wider
  /// if it must.
  let pair: Point?

  init(beat: Beat, follows: Bool) {
    self.beat = beat
    self.follows = follows
    target = beat.goal
    began = beat.began
    end = beat.end
    glides = false
    centres = false
    pace = beat.pace
    pair = nil
  }

  /// Frame `spot` and `other` together,
  /// from `began`.
  init(
    framing spot: Point,
    with other: Point,
    began: Double,
    pace: Double = 1
  ) {
    beat = nil
    follows = true
    target = spot
    pair = other
    self.began = began
    end = began + 0.45 / pace
    glides = false
    centres = false
    self.pace = pace
  }

  init(
    spot: Point,
    began: Double,
    glides: Bool = false,
    centres: Bool = false,
    pace: Double = 1
  ) {
    beat = nil
    follows = true
    target = spot
    self.began = began
    end = began + 0.4 / pace
    self.glides = glides
    self.centres = centres
    self.pace = pace
    pair = nil
  }

  /// Project into SpriteKit's y-up plane.
  static func project(
    _ x: Double, _ y: Double
  ) -> CGPoint {
    let step = 0.5.squareRoot()
    return CGPoint(
      x: (x + y) * step,
      y: (x - y) * step / 2
    )
  }

  /// Avoid a sudden start or stop.
  func ease(
    _ now: Double,
    over seconds: Double
  ) -> Double {
    let part = min(1, max(
      0, (now - began) / seconds
    ))
    return part * part * (3 - 2 * part)
  }

  /// How wide the view is by `now`, from
  /// `start`: 1 is the player's zoom. A
  /// pair's framing widens to fit both;
  /// a swing and what answers it hold;
  /// anything else eases back.
  func wide(
    from start: Double,
    in window: BattleWindow,
    at now: Double
  ) -> Double {
    if let beat, beat.clip != .trot {
      return start
    }
    let goal = pair.map {
      window.frame(
        Self.project(target),
        Self.project($0)
      ).wide
    } ?? 1
    let part = ease(now, over: max(
      0.001,
      min(0.45 / pace, end - began)
    ))
    return start + (goal - start) * part
  }

  static func project(
    _ spot: Point
  ) -> CGPoint {
    project(Double(spot.x), Double(spot.y))
  }

  /// Where the view's middle is by `now`,
  /// from `start`, through `window` (the
  /// clear area at the player's zoom),
  /// the view `wide` times as wide.
  func aim(
    from start: CGPoint,
    in base: BattleWindow,
    at now: Double,
    wide: Double = 1
  ) -> CGPoint {
    if let pair {
      return start.toward(
        base.frame(
          Self.project(target),
          Self.project(pair)
        ).centre,
        by: ease(now, over: end - began)
      )
    }
    return track(
      from: start,
      in: base.scaled(by: wide),
      at: now
    )
  }

  /// The same for a shot of one spot or
  /// one beat, through `window`.
  private func track(
    from start: CGPoint,
    in window: BattleWindow,
    at now: Double
  ) -> CGPoint {
    let goal = Self.project(target)
    guard let beat else {
      let rest = glides && !centres
        ? window.room(for: goal, from: start)
        : goal
      return start.toward(
        rest,
        by: ease(now, over: end - began)
      )
    }
    let step = beat.position(now)
    let foot = Self.project(step.x, step.y)
    if beat.clip.strikes {
      let both = window.room(
        for: goal, from: start
      )
      let fit = window.room(
        for: foot, from: both
      )
      return start.toward(
        fit, by: ease(now, over: 0.25 / pace)
      )
    }
    if follows {
      let origin = Self.project(
        Double(beat.from.x),
        Double(beat.from.y)
      )
      let duration = min(
        0.25 / pace, end - began
      )
      let rest = 1 - ease(
        now, over: duration
      )
      return CGPoint(
        x: foot.x + (start.x - origin.x)
          * rest,
        y: foot.y + (start.y - origin.y)
          * rest
      )
    }
    return window.room(
      for: foot, from: start
    )
  }
}

extension CGPoint {
  func toward(
    _ goal: Self, by amount: Double
  ) -> Self {
    Self(
      x: x + (goal.x - x) * amount,
      y: y + (goal.y - y) * amount
    )
  }
}

/// Clear space measured in scene points.
public struct BattleWindow: Equatable {
  let width: Double
  let above: Double
  let below: Double

  public init(
    width: Double,
    above: Double,
    below: Double
  ) {
    self.width = width
    self.above = above
    self.below = below
  }

  /// This window seen `wide` times as
  /// wide.
  func scaled(by wide: Double) -> Self {
    Self(
      width: width * wide,
      above: above * wide,
      below: below * wide
    )
  }

  /// The middle, and how wide a view
  /// (1, or up to 3 times as wide), that
  /// hold two feet clear with the room a
  /// figure needs (`room`). Too far
  /// apart even so, it splits the miss.
  func frame(
    _ one: CGPoint,
    _ two: CGPoint
  ) -> (centre: CGPoint, wide: Double) {
    let across = abs(one.x - two.x)
    let tall = abs(one.y - two.y)
    let wide = min(3, max(
      1,
      across / max(1, width * 0.7),
      (tall + 132) / max(1, above + below)
    ))
    let top = max(0, above * wide - 96)
    let bottom = max(0, below * wide - 36)
    return (
      CGPoint(
        x: (one.x + two.x) / 2,
        y: (one.y + two.y) / 2
          + (bottom - top) / 2
      ),
      wide
    )
  }

  func room(
    for foot: CGPoint,
    from start: CGPoint
  ) -> CGPoint {
    let side = width * 0.35
    let top = max(0, above - 96)
    let bottom = max(0, below - 36)
    return CGPoint(
      x: min(
        max(start.x, foot.x - side),
        foot.x + side
      ),
      y: min(
        max(start.y, foot.y - top),
        foot.y + bottom
      )
    )
  }
}
