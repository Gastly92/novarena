import Foundation

/// The one-shot clock starts before the
/// untouched score. The first downbeat
/// is 2.3 seconds later.
enum TitleIntro {
  static let rate = 32_000
  static let rollStart = 41_600
  static let hit = 73_600
  static let end = 83_200
  static let accentLength = 48_000

  /// A warm, pitched swell instead of
  /// filtered noise. The root and fifth
  /// resolve into the original opening.
  static func samples() -> [SIMD2<Float>] {
    let roll = timpaniRoll()
    return (0..<hit).map { index in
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
      let swell = SIMD2(
        (center + left) * gain,
        (center + right) * gain
      )
      guard index >= rollStart else {
        return swell
      }
      let age = Float(index - rollStart)
      let foreground = smooth(
        min(1, age / 1_600)
      )
      let bed = swell
        * (1 - 0.34 * foreground)
      let drum = roll[index - rollStart]
      return mixAccent(
        bed, SIMD2(repeating: drum)
      )
    }
  }

  /// Preserve the original soft entrance.
  /// Stretch its final rise to one second.
  static func progress(
    _ index: Int
  ) -> Float {
    let lead = min(index, rollStart)
    let rise = max(0, index - rollStart)
    let shape = rollStart
      + (hit - rollStart) / 2
    return (Float(lead) + Float(rise) * 0.5)
      / Float(shape)
  }

  /// Exponential amplitude from 0.75
  /// to 4.7, accelerating near the hit.
  static func level(_ unit: Float) -> Float {
    0.75 * powf(4.7 / 0.75, unit * unit)
  }

  /// Timpani rolls build from spaced
  /// mallet strokes into a dense rumble.
  static func timpaniRoll() -> [Float] {
    let count = hit - rollStart
    let offsets = [
      0, 3_360, 6_550, 9_550, 12_380,
      15_020, 17_520, 19_850, 22_050,
      24_110, 26_050, 27_880, 29_620, 31_230
    ]
    var roll = [Float](
      repeating: 0, count: count
    )
    let strokes = offsets.enumerated()
    for (stroke, offset) in strokes {
      let unit = Float(offset) / Float(count)
      let strength = 0.50 + 1.3 * unit * unit
      let detune: Float = stroke.isMultiple(
        of: 2
      ) ? 0.997 : 1.003
      for index in offset..<count {
        let age = Float(index - offset)
        let time = age / Float(rate) * detune
        let attack = smooth(min(1, age / 48))
        roll[index] += strength
          * rollHit(time) * attack
      }
    }
    return roll.enumerated().map { pair in
      let (index, value) = pair
      let tail = Float(count - 1 - index)
      return 0.75 * tanhf(1.6 * value)
        * smooth(min(1, tail / 320))
    }
  }

  /// One-shot splash and tuned drum,
  /// rendered in advance of playback.
  static func accentSamples()
    -> [SIMD2<Float>] {
    var seed: UInt32 = 137
    var slow: Float = 0
    var fast: Float = 0
    return (0..<accentLength).map { index in
      let time = Float(index) / Float(rate)
      seed = seed &* 1_664_525
        &+ 1_013_904_223
      let noise = Float(seed >> 8)
        / 8_388_608 - 1
      slow += (noise - slow) * 0.25
      fast += (noise - fast) * 0.77
      let phase = 2 * Float.pi * time
      let splash = cymbal(
        phase, air: fast - slow, time: time
      )
      let drum = timpani(time)
      let attack = min(1, Float(index) / 80)
      let tail = Float(
        accentLength - 1 - index
      )
      let gain = smooth(attack)
        * smooth(min(1, tail / 1_920))
      let left = (drum + 0.84 * splash)
        / 0.85
      let right = (drum + 1.10 * splash)
        / 0.85
      return SIMD2(
        0.85 * tanhf(left) * gain,
        0.85 * tanhf(right) * gain
      )
    }
  }

  private static func cymbal(
    _ phase: Float, air: Float, time: Float
  ) -> Float {
    let edge = 0.065
      * sinf(5_437 * phase + 1.2)
      + 0.045 * sinf(7_103 * phase)
      + 0.035 * sinf(8_291 * phase + 0.7)
    let wobble = 0.4 * sinf(7 * phase)
    let ring = 0.08
      * sinf(2_729 * phase + wobble)
      + 0.058 * sinf(3_947 * phase + 0.3)
      + 0.032 * sinf(4_649 * phase + 0.9)
    let strike = (0.58 * air + edge)
      * expf(-time / 0.11)
    let shimmer = (0.26 * air + ring
      + 0.75 * edge)
      * expf(-time / 0.58)
    return strike + shimmer
  }

  /// Additional short-lived mallet modes
  /// distinguish the roll above the pad,
  /// even on small phone speakers.
  private static func rollHit(
    _ time: Float
  ) -> Float {
    let bend = 0.002
      * (1 - expf(-time / 0.025))
    let phase = 2 * Float.pi * 87.307
      * (time + bend)
    let body = 0.26 * sinf(phase)
      * expf(-time / 0.19)
    let ring = 0.20 * sinf(1.5 * phase + 0.2)
      * expf(-time / 0.105)
    let mid = 0.24 * sinf(2 * phase + 0.4)
      * expf(-time / 0.105)
    let skin = 0.14 * sinf(2.44 * phase)
      * expf(-time / 0.065)
    let mallet = 0.13
      * sinf(3.32 * phase + 0.5)
      * expf(-time / 0.042)
    let knock = 0.09 * sinf(5.2 * phase)
      * expf(-time / 0.018)
      + 0.045 * sinf(8.1 * phase + 0.8)
      * expf(-time / 0.010)
    return body + ring + mid + skin
      + mallet + knock
  }

  private static func timpani(
    _ time: Float
  ) -> Float {
    let bend = 0.002
      * (1 - expf(-time / 0.025))
    let phase = 2 * Float.pi * 87.307
      * (time + bend)
    let body = 0.26 * sinf(phase)
      * expf(-time / 0.19)
    let ring = 0.105 * sinf(1.5 * phase)
      * expf(-time / 0.11)
    let mallet = 0.065 * sinf(2 * phase)
      * expf(-time / 0.065)
    return body + ring + mallet
      + 0.03 * sinf(2.44 * phase)
      * expf(-time / 0.039)
  }

  /// Use the score's remaining headroom
  /// so the new impact does not clip.
  static func mixAccent(
    _ score: SIMD2<Float>,
    _ accent: SIMD2<Float>
  ) -> SIMD2<Float> {
    let room = SIMD2(
      max(0, 1 - abs(score.x)),
      max(0, 1 - abs(score.y))
    )
    return score + accent * room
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
