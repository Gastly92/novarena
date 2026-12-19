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

  init(beat: Beat, follows: Bool) {
    self.beat = beat
    self.follows = follows
    target = beat.goal
    began = beat.began
    end = beat.end
    glides = false
    centres = false
    pace = beat.pace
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

  func aim(
    from start: CGPoint,
    in window: BattleWindow,
    at now: Double
  ) -> CGPoint {
    let goal = Self.project(
      Double(target.x), Double(target.y)
    )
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
    if beat.clip == .holyBlade {
      let pair = window.room(
        for: goal, from: start
      )
      let fit = window.room(
        for: foot, from: pair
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
