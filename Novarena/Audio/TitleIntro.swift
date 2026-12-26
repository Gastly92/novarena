import Foundation

/// The one-shot clock starts before the
/// untouched score. The first downbeat
/// is 1.5 seconds later.
enum TitleIntro {
  static let rate = 32_000
  static let hit = 48_000
  static let end = 57_600

  /// Make the riser before rendering:
  /// a low rumble and rising filtered
  /// air, without a separate beat.
  static func samples() -> [SIMD2<Float>] {
    var seed: UInt32 = 71
    var soft: Float = 0
    var bright: Float = 0
    return (0..<hit).map { index in
      let time = Float(index) / Float(rate)
      let unit = Float(index) / Float(hit)
      seed = seed &* 1_664_525
        &+ 1_013_904_223
      let noise = Float(seed >> 8)
        / 8_388_608 - 1
      soft += (noise - soft) * 0.025
      bright += (noise - bright)
        * (0.08 + 0.30 * unit)
      let air = (bright - soft) * 0.18
      let width = (noise - bright) * 0.035
      let phase = 2 * Float.pi
        * (38 * time + 3 * time * time)
      let low = 0.045 * sinf(phase)
        + 0.012 * sinf(2 * phase + 0.5)
      let tail = Float(hit - 1 - index)
      let gain = unit * unit
        * (3 - 2 * unit) * min(1, tail / 640)
      return SIMD2(
        (low + air + width) * gain,
        (low + air - width) * gain
      )
    }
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
    let time = max(0, min(2, seconds))
    let clock = audio
      ?? Int(time * Double(TitleIntro.rate))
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
