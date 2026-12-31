import SpriteKit

/// Project long shots in arena points.
/// They can travel beyond the texture
/// of the casting unit, even on return.
@MainActor
final class SpiritFX {
  let root = SKNode()
  private var dots = [SKShapeNode]()
  private var used = 0

  init() {
    root.zPosition = 10_000
  }

  func draw(
    _ pose: inout Pose,
    beats: [Beat],
    heart: Double?,
    now: Double
  ) {
    for dot in dots.prefix(used) {
      dot.isHidden = true
    }
    used = 0
    if let heart, !pose.clip.strikes,
      pose.clip != .down {
      regrow(now - heart)
    }
    guard let step = beats.first(where: {
      $0.began <= now && now < $0.end
    }) else {
      return
    }
    if pose.clip == .trot {
      glide(&pose, step, beats, now)
    } else if step.spirit {
      cast(step, Double(pose.frame))
    } else if pose.clip == .down {
      puff(Double(pose.frame) - 48)
    }
  }

  private func glide(
    _ pose: inout Pose,
    _ leg: Beat,
    _ beats: [Beat],
    _ now: Double
  ) {
    let end = beats.last {
      $0.departure == leg.departure
        && $0.clip == .trot
    }?.end ?? leg.end
    let span = end - leg.departure
    guard span > 0 else {
      return
    }
    let part = (now - leg.departure) / span
    pose.frame = min(119, Int(part * 120))
  }

  private func dot(
    _ x: Double,
    _ y: Double,
    _ size: Double,
    _ alpha: Double,
    star: Bool = false
  ) {
    guard size > 0, alpha > 0 else {
      return
    }
    if used == dots.count {
      let node = SKShapeNode()
      node.strokeColor = .orange
      node.fillColor = .yellow
      node.glowWidth = 2
      root.addChild(node)
      dots.append(node)
    }
    let node = dots[used]
    used += 1
    node.isHidden = false
    node.path = star ? Self.star : Self.orb
    node.position = CGPoint(x: x, y: y)
    node.setScale(size / 5)
    node.alpha = min(1, alpha)
  }

  private static let orb = CGPath(
    ellipseIn: CGRect(
      x: -5, y: -5, width: 10, height: 10
    ),
    transform: nil
  )

  private static let star: CGPath = {
    let path = CGMutablePath()
    path.move(to: CGPoint(x: 0, y: 5))
    for index in 1..<10 {
      let angle = Double(index) * .pi / 5
      let size = index.isMultiple(of: 2)
        ? 5.0 : 2.4
      path.addLine(to: CGPoint(
        x: size * sin(angle),
        y: size * cos(angle)
      ))
    }
    path.closeSubpath()
    return path
  }()
}

private extension SpiritFX {
  func cast(_ beat: Beat, _ time: Double) {
    let angle = beat.direction
    let x = beat.distance * sin(angle)
    let y = beat.distance * cos(angle) / 2
    let age = time - 61
    switch beat.clip {
    case .thrust:
      launch(x, y, age, beat.distance)
    case .hilt:
      puff(time - 4)
      puff(time - 90)
      falling(x, y, age)
    case .swing:
      puff(time - 6)
      puff(time - 112)
      let charge = min(1, time / 40)
      if age < 0 {
        dot(
          sin(angle) * 14,
          22,
          8 * charge,
          charge * 0.6
        )
      }
    default:
      return
    }
    let size = beat.clip == .hilt ? 40 : 17
    burst(x, y + 20, age, Double(size))
  }

  func launch(
    _ x: Double,
    _ y: Double,
    _ age: Double,
    _ range: Double
  ) {
    guard age >= -11, age <= 27 else {
      return
    }
    let start = min(1, 32 / max(1, range))
    for index in 0..<7 {
      let lag = Double(index)
      let time = age - lag
      let part = time < 0
        ? max(0, time / 11 + 1)
        : max(0, 1 - time / 27)
      let step = start + (1 - start) * part
      let arc = time > 0
        ? 24 * sin(part * .pi) : 0
      dot(
        x * step,
        y * step + 37 - part * 17 + arc,
        5 - lag * 0.65,
        1 - lag / 7
      )
    }
  }

  func falling(
    _ x: Double, _ y: Double, _ age: Double
  ) {
    if age < -14 {
      let power = min(1, (61 + age) / 34)
      dot(
        0, 65, power * 7, power, star: true
      )
    } else if age <= 0 {
      for index in 0..<6 {
        let lag = Double(index)
        let part = (lag - age) / 14
        dot(
          x * (1 - part * 0.45),
          y * (1 - part * 0.45)
            + 20 + 140 * part,
          14 - lag * 2,
          1 - lag / 6,
          star: index == 0
        )
      }
    }
  }

  func puff(_ age: Double) {
    burst(14, 38, age * 1.6, 10)
  }

  func burst(
    _ x: Double,
    _ y: Double,
    _ age: Double,
    _ radius: Double
  ) {
    guard age >= 0, age < 24 else {
      return
    }
    let part = age / 24
    let reach = radius * sqrt(part)
    for index in 0..<9 {
      let angle = Double(index) * .pi * 2 / 9
      dot(
        x + reach * sin(angle),
        y + reach * cos(angle) + 9 * part,
        radius * (1 - part) * 0.46,
        1 - part
      )
    }
    dot(
      x,
      y,
      radius * (1 - part),
      0.7,
      star: true
    )
  }

  func regrow(_ age: Double) {
    guard age >= 0,
      age < BattleMotion.heartDuration
    else {
      return
    }
    let pulse = abs(sin(age * 2 * .pi))
    dot(0, 26, 12 * pulse, 0.4)
    for side in [-1.0, 0, 1] {
      let x = side * 20 * age
      let y = 24 + 18 * age
      for index in 0..<24 {
        let angle = Double(index) * .pi / 12
        let size = 7 * pulse
        let wave = sin(angle)
        let lobe = wave * wave * wave
        let arc = cos(angle)
          - cos(2 * angle) * 0.4
        dot(
          x + size * lobe,
          y + size * arc,
          1.6 * pulse,
          1 - age
        )
      }
    }
  }
}
