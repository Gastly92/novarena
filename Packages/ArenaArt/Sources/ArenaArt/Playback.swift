import Foundation

public struct Playback: Equatable {
  public var mode: Int
  public var paused = false
  public var reversed = false
  public var frame = 0.0
  public var angle = 45.0
  public var zoom = 1.0

  public init() {
    mode = 0
  }

  /// Restart even if all controls are
  /// already at their default values.
  public mutating func reset(
    _ cursor: FrameCursor
  ) {
    cursor.seek(0)
    self = Self()
  }

  public var last: Double {
    mode == 2 ? 119 : 131
  }

  var count: Int { mode == 3 ? 12 : 2 }

  func clip(_ index: Int) -> Gerald.Clip {
    switch mode {
    case 1:
      return .idle
    case 2:
      return .trot
    default:
      let blue = index.isMultiple(of: 2)
      if blue == reversed {
        return mode == 6 ? .down : .recoil
      }
      if mode == 4 {
        return .thrust
      }
      if mode == 5 {
        return .hilt
      }
      return .holyBlade
    }
  }
}

struct Actor {
  let frame: Int
  let clip: Gerald.Clip
  let base: CGPoint
  let camera: [SIMD4<Float>]

  let seal: [SIMD4<Float>]

  /// Keep the burst at impact while the
  /// body retreats. Shift the texture
  /// toward the burst so both fit even
  /// at maximum reach.
  init(_ pose: Pose, _ gerald: Gerald) {
    frame = pose.frame
    clip = pose.clip
    let foot = pose.drive(gerald)
    var held = pose
    if clip.strikes,
      Gerald.sealFrames.contains(frame) {
      held.frame = min(frame, Gerald.impact)
    }
    let hit = held.drive(gerald)
    let origin = foot.toward(hit, by: 0.8)
    base = origin
    let yaw = Float.pi - Float(pose.heading)
    let half = PortraitBuffer.side / 2
    let scale = Float(50 / 3.3 / half)
    func view(_ point: CGPoint)
      -> [SIMD4<Float>] {
      let x = (point.x - origin.x) / half
      let y = (point.y - origin.y) / half
      return [
        SIMD4(
          Float(x),
          Float(y) - 0.25,
          scale,
          scale
        ),
        SIMD4(cos(yaw), sin(yaw), 0, 0),
      ]
    }
    camera = view(foot)
    seal = view(hit)
  }

  init(
    _ index: Int,
    _ settings: Playback,
    _ gerald: Gerald,
    tick: Int,
    size: CGSize
  ) {
    let width = Float(size.width)
    let height = Float(size.height)
    let pair = index / 2
    let crowd = settings.count > 2
    let step = (tick + pair * 17)
      % Gerald.frames
    frame = step
    let action = settings.clip(index)
    clip = action
    let side: Float =
      index.isMultiple(of: 2) ? -1 : 1
    let zoom = Float(settings.zoom)
    let scale = zoom * 50 / 3.3
    let angle = Float(settings.angle)
      * .pi / 180
    let horizontal = scale * sin(angle)
    let vertical = scale * cos(angle) * 0.5
    let column = Float(pair % 2 * 2 - 1)
    let row = Float(index / 4 - 1)
    let gridX = crowd ? column * 0.24 : 0
    let gridY = crowd ? row * 0.29 : 0
    let x = width * (0.5 + gridX)
      + side * 2.04 * horizontal
    let y = height * (0.5 + gridY)
      + scale * 1.8 - side * 2.04 * vertical
    base = CGPoint(
      x: CGFloat(x), y: CGFloat(height - y)
    )
    func view(_ time: Int)
      -> [SIMD4<Float>] {
      let move = gerald.shift(action, time)
      let delta = side * move
      let yaw = (side > 0 ? Float.zero : .pi)
        - angle
      let depth = (side * 2.04 + delta)
        * cos(angle) * 0.8660254
      return [
        SIMD4(
          2 * (x + delta * horizontal)
            / width - 1,
          1 - 2 * (y - delta * vertical)
            / height,
          2 * scale / width,
          2 * scale / height
        ),
        SIMD4(cos(yaw), sin(yaw), depth, 0),
      ]
    }
    camera = view(step)
    seal = view(min(step, Gerald.impact))
  }
}

/// Read once on pause. Avoid per-frame
/// SwiftUI updates during playback.
public final class FrameCursor {
  /// Latest presented frame index.
  public private(set) var frame: Double
  private var clock = 0.0
  private var last: Double?

  /// Start at the first frame.
  public init() {
    frame = 0
  }

  func seek(_ position: Double) {
    clock = position
    frame = position
    last = nil
  }

  func resize() {
    last = nil
  }

  func tick(
    at now: Double, play: Playback
  ) -> Int {
    if !play.paused {
      if let last {
        let elapsed = min(0.1, now - last)
        clock += elapsed
          * Double(Gerald.rate)
          * max(
            play.clip(0).speed,
            play.clip(1).speed
          )
      }
      last = now
    }
    let index = Int(clock)
      % (Int(play.last) + 1)
    frame = Double(index)
    return index
  }
}

private extension Gerald {
  func shift(
    _ action: Clip, _ step: Int
  ) -> Float {
    switch action {
    case .holyBlade, .thrust, .hilt:
      -drive(step, action)
    case .recoil:
      value(step, 1)
    case .idle, .trot, .down:
      0
    }
  }
}
