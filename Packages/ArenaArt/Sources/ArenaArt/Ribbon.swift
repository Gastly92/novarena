import simd

extension Rig {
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
    guard let weapon, frame >= 24,
      time > 0.398,
      time < 0.78
    else { return [] }
    let fade = min(1, (0.78 - time) / 0.17)
    var strip = [SIMD4<Float>]()
    let first = max(24, frame - 62)
    for index in first...frame {
      let tip = point(
        index,
        frame,
        weapon.tip
      )
      let grip = point(
        index,
        frame,
        weapon.grip
      )
      let amount = Float(index - 23)
        / Float(frame - 23)
      let alpha = fade * amount.squareRoot()
      let width = amount * 0.86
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

extension Rig {
  /// Follow the striking end of the weapon
  /// through windup, contact and release.
  func flash(
    _ frame: Int, _ clip: Clip
  ) -> [SIMD4<Float>] {
    let jab = clip == .hilt
    let start = jab ? 28 : 14
    guard let weapon, frame > start,
      frame < 49 else {
      return []
    }
    let point = contact(frame, clip, weapon)
    let fade = min(1, Float(49 - frame) / 13)
    let rise = min(1, Float(frame - start)
      / Float(31 - start))
    let size = rise * fade
    let gold = SIMD4<Float>(
      1, 0.68, 0.16, 0.85 * size
    )
    let white = SIMD4<Float>(
      1, 1, 0.85, size
    )
    let grip = joint(
      frame, clip, weapon.grip
    )
    let along = jab
      ? SIMD4<Float>(0, 1, 0, 0)
      : simd_normalize(point - grip)
    let reach: Float = jab ? 0.42 : 1.25
    let ray = along * (reach * size)
    var result = [SIMD4<Float>]()
    for axis in [
      SIMD4<Float>(1, 0, 0, 0),
      SIMD4<Float>(0, 0, 1, 0),
    ] {
      let width = axis * size
        * (jab ? 0.38 : 0.12)
      // Degenerate joins between planes.
      result += [
        point + ray, gold, point + ray, gold,
        point - width, white,
        point + width, white,
        point - ray, gold, point - ray, gold,
      ]
    }
    return result
  }

  static let impact = 31
  /// Give every burst half a second,
  /// including the quick pommel strike.
  static func phase(
    _ frame: Int, _ clip: Clip
  ) -> Float {
    let age = frame - impact
    return age < 0 ? Float(age)
      : Float(age) / Float(clip.speed)
  }

  /// Follow the weapon as it charges,
  /// then leave the seal at impact while
  /// the weapon follows through.
  func sigil(
    _ frame: Int, _ clip: Clip
  ) -> [SIMD4<Float>] {
    let time = Self.phase(frame, clip)
    guard let weapon, clip.strikes,
      time >= -23, time < 30
    else { return [] }
    let hit = min(frame, Self.impact)
    let mark = contact(hit, clip, weapon)
    let phase = SIMD4<Float>(
      time,
      clip == .swing ? 1 : 0,
      clip == .thrust ? 1 : 0,
      0
    )
    let grip = joint(hit, clip, weapon.grip)
    return [mark, phase, mark - grip]
  }

  private func contact(
    _ frame: Int,
    _ clip: Clip,
    _ weapon: UnitPack.Weapon
  ) -> SIMD4<Float> {
    let tip = clip == .hilt
      ? weapon.pommel
      : weapon.tip
    return joint(frame, clip, tip)
  }

  private func joint(
    _ frame: Int,
    _ clip: Clip,
    _ tip: SIMD3<Float>
  ) -> SIMD4<Float> {
    let pose = sample(frame, clip)
    let hand = pose.startIndex + 96
    func column(_ offset: Int)
      -> SIMD4<Float> {
      let index = hand + offset
      return SIMD4(
        pose[index],
        pose[index + 1],
        pose[index + 2],
        pose[index + 3]
      )
    }
    let base = column(12) + column(0) * tip.x
    return base + column(4) * tip.y
      + column(8) * tip.z
  }
}
