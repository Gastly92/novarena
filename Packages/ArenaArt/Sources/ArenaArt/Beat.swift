import Foundation
import RuleSteward

/// A resolved leg of a path, a swing or a
/// reaction. Angles run clockwise from up
/// before the half-height projection.
struct Beat: Equatable {
  let from: Point
  let goal: Point
  let began: Double
  var clip = Gerald.Clip.trot
  var radius = 0
  var departure = 0.0

  var distance: Double {
    hypot(
      Double(goal.x - from.x),
      Double(goal.y - from.y)
    )
  }

  var heading: Double {
    atan2(
      Double(goal.y - from.y),
      Double(goal.x - from.x)
    ) + .pi / 4
  }

  var end: Double {
    let duration = Double(Gerald.frames)
      / Double(Gerald.rate)
    return began + (clip == .trot
      ? distance / 320 : duration)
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
  var clip = Gerald.Clip.idle
  var extensionLength = 0.0

  init(
    _ beats: [Beat],
    unit: Int,
    foot: Point,
    enemy: Bool,
    now: Double
  ) {
    heading = enemy ? 5 * .pi / 4 : .pi / 4
    frame = (Int(now * 60) + unit * 23)
      % Gerald.frames
    guard let next = beats.first(where: {
      $0.end > now
    }) else {
      heading = beats.last?.heading
        ?? heading
      return
    }
    let point = next.position(now)
    offset = CGPoint(
      x: point.x - Double(foot.x),
      y: point.y - Double(foot.y)
    )
    if now < next.began {
      heading = beats.last {
        $0.end <= now
      }?.heading ?? heading
      return
    }
    clip = next.clip
    heading = next.heading
    if clip == .trot {
      frame = Int((now - next.departure)
        * 60) % 120
    } else {
      frame = min(
        Gerald.frames - 1,
        Int((now - next.began)
          * Double(Gerald.rate))
      )
      if clip == .holyBlade {
        extensionLength = min(40, max(
          0, next.distance
            - Double(next.radius) - 34
        ))
      }
    }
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
    case .recoil:
      let time = Double(frame - 31) / 30
      let kick = 9 * sin(.pi * min(
        1, max(0, time)
      ))
      return CGPoint(
        x: -kick * sin(heading),
        y: kick * (1 - cos(heading) / 2)
      )
    case .idle, .holyBlade:
      return .zero
    }
  }
}
