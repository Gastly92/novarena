import Foundation

/// The one-shot clock starts before the
/// untouched score. The first downbeat
/// is 2.3 seconds later.
enum TitleIntro {
  static let rate = 32_000
  static let riseStart = 41_600
  static let hit = 73_600
  static let end = 83_200

  /// A warm, pitched swell instead of
  /// filtered noise. The root and fifth
  /// resolve into the original opening.
  static func samples() -> [SIMD2<Float>] {
    (0..<hit).map { index in
      let time = Float(index) / Float(rate)
      let unit = progress(index)
      let phase = 2 * Float.pi * time
        * (0.985 + 0.0075 * unit)
      let color = 0.25 + 0.75 * unit
      let low = 0.044 * sinf(87.307 * phase)
      let center = low
        + 0.45 * voice(phase, color: color)
      let left = voice(
        phase * 0.9994, color: color
      ) * 0.75
      let right = voice(
        phase * 1.0006, color: color
      ) * 0.75
      let tail = Float(hit - 1 - index)
      // A gentle attack gives way to a
      // steeper crescendo into fortissimo.
      let attack = min(
        1, Float(index) / 1_600
      )
      let release = min(1, tail / 320)
      let gain = level(unit)
        * smooth(attack) * smooth(release)
      return SIMD2(
        (center + left) * gain,
        (center + right) * gain
      )
    }
  }

  /// Preserve the original soft entrance.
  /// Stretch its final rise to one second.
  static func progress(
    _ index: Int
  ) -> Float {
    let lead = min(index, riseStart)
    let rise = max(0, index - riseStart)
    let shape = riseStart
      + (hit - riseStart) / 2
    return (Float(lead) + Float(rise) * 0.5)
      / Float(shape)
  }

  /// Exponential amplitude from 0.75
  /// to 4.7, accelerating near the hit.
  static func level(_ unit: Float) -> Float {
    0.75 * powf(4.7 / 0.75, unit * unit)
  }

  private static func smooth(
    _ unit: Float
  ) -> Float {
    unit * unit * (3 - 2 * unit)
  }

  /// Slightly detuned, rounded partials
  /// give the swell a soft string-like
  /// body without a hiss or drum attack.
  private static func voice(
    _ phase: Float, color: Float
  ) -> Float {
    let root = 174.614 * phase
    let fifth = 261.626 * phase
    let body = 0.075 * sinf(root)
      + 0.045 * sinf(fifth + 0.8)
    let upper = 0.032 * sinf(2 * root + 0.5)
      + 0.018 * sinf(3 * root + 1.1)
      + 0.016 * sinf(2 * fifth + 0.4)
    return body + color * upper
  }
}

/// The visual reads the audio's cursor
/// rather than starting a second timer.
/// A muted title uses elapsed wall time.
struct TitleCue {
  let frame: Int

  static func resolve(
    audio: Int?,
    seconds: TimeInterval,
    motion: Bool
  ) -> Self {
    let elapsed = max(0, seconds)
      * Double(TitleIntro.rate)
    let clock = audio ?? Int(
      min(elapsed, Double(TitleIntro.end))
    )
    let bounded = min(
      TitleIntro.end, max(0, clock)
    )
    return Self(
      frame: motion
        ? bounded : TitleIntro.end
    )
  }

  var rise: Double {
    let unit = Double(frame)
      / Double(TitleIntro.hit)
    return min(1, unit)
  }

  var settle: Double {
    let tail = max(0, frame - TitleIntro.hit)
    let span = TitleIntro.end
      - TitleIntro.hit
    return Double(tail) / Double(span)
  }

  var shade: Double {
    1 - rise * rise * (3 - 2 * rise)
  }

  var titleOpacity: Double {
    frame < TitleIntro.hit ? 0 : 1
  }

  var scale: Double {
    1 + 0.18 * (1 - settle) * (1 - settle)
  }

  var ringScale: Double {
    0.14 + 2.4 * settle
  }

  var ringOpacity: Double {
    titleOpacity * 0.65
      * (1 - settle) * (1 - settle)
  }

  var particleOpacity: Double {
    0.65 * rise * (1 - settle)
  }

  var particleDistance: CGFloat {
    CGFloat(
      32 + 140 * (1 - rise) + 150 * settle
    )
  }
}
