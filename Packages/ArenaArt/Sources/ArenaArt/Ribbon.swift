import simd

extension Gerald {
  /// Joint six drives both blade and
  /// ribbon. The extra translation keeps
  /// past samples in world space.
  private func point(
    _ frame: Int,
    _ now: Int,
    _ local: SIMD3<Float>
  ) -> SIMD4<Float> {
    let base = frame * Self.stride
      + 2 * Self.joints + 6 * 16
    func part(_ index: Int) -> Float {
      let start = base + index
      let first = local.x * poses[start]
        + local.y * poses[start + 4]
      return first + poses[start + 12]
        + local.z * poses[start + 8]
    }
    let shift = value(now, 0)
      - value(frame, 0)
    return SIMD4(
      part(0), part(1) + shift, part(2), 1
    )
  }

  func ribbon(
    _ frame: Int
  ) -> [SIMD4<Float>] {
    let time = value(frame, 2)
    guard frame >= 24, time > 0.398,
      time < 0.78
    else { return [] }
    let fade = min(1, (0.78 - time) / 0.17)
    var strip = [SIMD4<Float>]()
    for index in 24...frame {
      let tip = point(
        index,
        frame,
        SIMD3(-1.976, -0.822, 3.096)
      )
      let grip = point(
        index,
        frame,
        SIMD3(-1.33, -0.646, 1.61)
      )
      let amount = Float(index - 23)
        / Float(frame - 23)
      let alpha = fade * amount
      let width = amount * 0.58
      strip.append(tip)
      strip.append(
        SIMD4(1, 0.95, 0.62, alpha)
      )
      strip.append(
        tip + (grip - tip) * width
      )
      strip.append(
        SIMD4(1, 0.55, 0.1, 0.12 * alpha)
      )
    }
    return strip
  }
}
