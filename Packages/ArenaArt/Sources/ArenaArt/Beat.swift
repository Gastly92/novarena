import Foundation
import RuleSteward

/// A resolved leg of a path, a swing or a
/// reaction. Angles run clockwise from up
/// before the half-height projection.
struct Beat: Equatable {
  let from: Point
  let goal: Point
  let began: Double
  var clip = Rig.Clip.trot
  /// Direction at contact, held through
  /// recoil, knockback and defeat.
  var facing: Point?
  var firstFrame = 0
  var radius = 0
  var spirit = false
  var departure = 0.0
  /// How fast it plays: 2 is twice as
  /// fast (a shove, for example).
  var pace = 1.0

  var distance: Double {
    hypot(
      Double(goal.x - from.x),
      Double(goal.y - from.y)
    )
  }

  var heading: Double {
    facing.map(Pose.way) ?? direction
  }

  var direction: Double {
    atan2(
      Double(goal.y - from.y),
      Double(goal.x - from.x)
    ) + .pi / 4
  }

  var end: Double {
    let count = Rig.frames - firstFrame
    let duration = Double(count)
      / Double(Rig.rate)
    return began + (clip == .trot
      ? distance / 320 : duration) / pace
  }

  func position(_ now: Double) -> CGPoint {
    let mix = clip == .trot
      ? min(1, max(0, (now - began)
        / max(0.001, end - began))) : 0
    return CGPoint(
      x: Double(from.x)
        + mix * Double(goal.x - from.x),
      y: Double(from.y)
        + mix * Double(goal.y - from.y)
    )
  }
}

/// The position is an offset from the
/// final rules position, in centimetres.
struct Pose {
  var offset = CGPoint.zero
  var heading: Double
  var frame: Int
  var clip = Rig.Clip.idle
  var extensionLength = 0.0
  // The force comes from the attacker,
  // even when the target looks away.
  var source: Double?

  /// The pose at `now`, along `beats`;
  /// at rest, turned the way the rules
  /// say it faces (`facing`, from 0.0.56:
  /// the figure kept the way it last
  /// walked or swung), else the way it
  /// last moved, else its side's way.
  init(
    _ beats: [Beat],
    unit: Int,
    foot: Point,
    enemy: Bool,
    now: Double,
    facing: Point? = nil,
    down: Bool = false
  ) {
    heading = enemy ? 5 * .pi / 4 : .pi / 4
    frame = (Int(now * 60) + unit * 23)
      % Rig.frames
    guard let next = beats.first(where: {
      $0.end > now
    }) else {
      if down {
        clip = .down
        frame = Rig.frames - 1
        if let hit = beats.last,
          hit.clip == .down {
          heading = hit.heading
          return
        }
      }
      heading = facing.map(Self.way)
        ?? beats.last?.heading ?? heading
      return
    }
    let point = next.position(now)
    offset = CGPoint(
      x: point.x - Double(foot.x),
      y: point.y - Double(foot.y)
    )
    if now < next.began {
      let last = beats.last { $0.end <= now }
      heading = next.facing.map(Self.way)
        ?? last?.heading
        ?? facing.map(Self.way) ?? heading
      return
    }
    play(next, at: now)
  }

  private mutating func play(
    _ next: Beat, at now: Double
  ) {
    // Slide without turning to run away.
    heading = next.heading
    if next.clip == .trot,
      next.facing != nil {
      clip = .recoil
      frame = Rig.frames - 1
      return
    }
    clip = next.clip
    source = next.direction
    if clip == .trot {
      frame = Int((now - next.departure)
        * 60 * next.pace) % 120
    } else {
      frame = min(
        Rig.frames - 1,
        next.firstFrame + Int(
          (now - next.began)
            * Double(Rig.rate)
            * next.pace
        )
      )
      if clip.strikes {
        // Preview feet are 62 cm apart.
        // A small target fills the last
        // 25 cm of that distance.
        extensionLength = min(40, max(
          0, next.distance
            - Double(next.radius) - 37
        ))
      }
    }
  }

  /// The heading of a way to face on
  /// the ground, as a beat's is.
  static func way(
    _ facing: Point
  ) -> Double {
    atan2(
      Double(facing.y), Double(facing.x)
    ) + .pi / 4
  }

  /// Shift a placeholder sideways and
  /// up, keeping its letter upright.
  var bounce: CGPoint {
    let phase = Double(frame) * .pi / 15
    switch clip {
    case .trot:
      let step = sin(phase)
      return CGPoint(
        x: 2 * step, y: 4 * abs(step)
      )
    case .recoil, .down:
      let angle = source ?? heading
      let time = Double(frame - 31) / 30
      let kick = 9 * sin(.pi * min(
        1, max(0, time)
      ))
      return CGPoint(
        x: -kick * sin(angle),
        y: kick * (1 - cos(angle) / 2)
      )
    case .idle, .swing, .thrust, .hilt:
      return .zero
    }
  }
}
