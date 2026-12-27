import Foundation

/// The one-shot clock starts before the
/// untouched score. The first downbeat
/// is 2.3 seconds later.
enum TitleIntro {
  static let rate = 32_000
  static let hit = 73_600
  static let end = 83_200
  static let count = 84_480

  /// Approved orchestral cue, with a
  /// short tail over the first beat.
  static func samples(
    bundle: Bundle = .main
  ) throws -> [SIMD2<Float>] {
    guard let url = bundle.url(
      forResource: "TitleIntro",
      withExtension: "pcm",
      subdirectory: "Layers"
    ) else {
      throw CocoaError(.fileNoSuchFile)
    }
    let data = try Data(contentsOf: url)
    let frames = try Glide.decode(
      data, frames: count
    )
    return frames.map {
      SIMD2<Float>($0) / 32_767
    }
  }

  /// Keep the original score at unity
  /// and use only its remaining headroom.
  static func mixTail(
    _ score: SIMD2<Float>,
    _ tail: SIMD2<Float>
  ) -> SIMD2<Float> {
    let room = SIMD2(
      max(0, 1 - abs(score.x)),
      max(0, 1 - abs(score.y))
    )
    return score + tail * room
  }
}

/// Follow the playing audio cursor.
/// A monotonic deadline lets a muted,
/// stalled or late engine reveal safely.
struct TitleCue {
  let frame: Int

  static func resolve(
    audio: Int?,
    seconds: TimeInterval,
    motion: Bool,
    previous: Int = 0
  ) -> Self {
    let elapsed = max(0, seconds)
      * Double(TitleIntro.rate)
    let end = Double(TitleIntro.end)
    let wall = Int(min(elapsed, end))
    // Give healthy audio a quarter second
    // of slack. A silent or frozen cursor
    // must not hide the title indefinitely.
    let floor = Int(
      min(end, max(0, elapsed - 8000))
    )
    let clock = max(
      audio ?? wall, floor, previous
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

  /// Reveal the art and gathering gold
  /// particles throughout the swell.
  private var artRise: Double {
    smooth(rise)
  }

  var shade: Double {
    1 - artRise
  }

  private func smooth(_ value: Double)
    -> Double {
    let unit = max(0, min(1, value))
    return unit * unit * (3 - 2 * unit)
  }

  var titleOpacity: Double {
    frame < TitleIntro.hit ? 0 : 1
  }

  var scale: Double {
    1 + 0.18 * (1 - settle) * (1 - settle)
  }

  // Ease out over the last half second
  // of the swell. Land on the first beat.
  private var remaining: Double {
    let span = Double(TitleIntro.rate) / 2
    let left = Double(TitleIntro.hit - frame)
    let unit = min(1, max(0, left / span))
    return unit * unit
  }

  // In Spire pixels, the ledge extends
  // to x = 405 before scaling.
  var slide: Double {
    300 * remaining
  }

  var zoom: Double {
    1 - 0.3 * remaining
  }

  var ringScale: Double {
    0.14 + 2.4 * settle
  }

  var ringOpacity: Double {
    titleOpacity * 0.65
      * (1 - settle) * (1 - settle)
  }

  var particleOpacity: Double {
    0.65 * artRise * (1 - settle)
  }

  var particleDistance: CGFloat {
    CGFloat(
      32 + 140 * (1 - rise) + 150 * settle
    )
  }
}
