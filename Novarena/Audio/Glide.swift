import Foundation

/// A stereo frame on the shared clock.
/// The first 8 seconds play once. The
/// join is half a second past the beat
/// to keep the drum transient intact.
struct Glide: Sendable {
  typealias Pair = SIMD2<Float>
  typealias Sample = SIMD2<Int16>

  static let end = 736_000
  // 1.5 seconds at 32 kHz.
  static let blendFrames = 48_000
  private let layers: [[Sample]]
  private let riser: [Pair]
  private var tailFrame: Int?
  private(set) var introFrame: Int
  private var residue = Pair.zero
  private var fade = 0
  private(set) var frame: Int
  private(set) var elapsed: Int?
  private var alternate = false
  private(set) var striking = false
  private var onTitle: Bool
  private var first = Pair.zero
  private var second = Pair.zero

  init(
    bundle: Bundle = .main,
    frame: Int = 0,
    menu: Bool = false,
    buildup: Bool = false
  ) throws {
    self.frame = menu ? 256_000 : frame
    let opens = buildup && !menu
      && frame == 0
    riser = opens
      ? (try? TitleIntro.samples(
        bundle: bundle
      )) ?? [] : []
    introFrame = riser.isEmpty
      ? TitleIntro.end : 0
    onTitle = !menu
    elapsed = menu ? Self.blendFrames : nil
    layers = try (0...8).map { index in
      guard let url = bundle.url(
        forResource: String(index),
        withExtension: "pcm",
        subdirectory: "Layers"
      ) else {
        throw CocoaError(.fileNoSuchFile)
      }
      let data = try Data(contentsOf: url)
      let count = index == 8
        ? 118_400 : Self.end
      return try Self.decode(
        data, frames: count
      )
    }
  }

  static func decode(
    _ data: Data,
    frames: Int = end
  ) throws -> [Sample] {
    guard data.count == frames * 4 else {
      throw CocoaError(.fileReadCorruptFile)
    }
    return data.withUnsafeBytes {
      Array($0.bindMemory(to: Sample.self))
    }
  }

  /// Repeated taps keep the current mix.
  mutating func enter() {
    onTitle = false
    // Keep a short tail when a tap cuts
    // the riser before its own fade.
    if introFrame > 0,
      introFrame <= TitleIntro.hit,
      !riser.isEmpty {
      residue = riser[introFrame - 1]
      fade = 320
    }
    introFrame = TitleIntro.end
    elapsed = elapsed ?? 0
  }

  /// Reverse only the blend. The clock
  /// and filter keep moving forward.
  mutating func leave() {
    onTitle = true
  }

  mutating func next() -> Pair {
    if introFrame < TitleIntro.end {
      if introFrame == TitleIntro.hit {
        tailFrame = introFrame
      }
      introFrame += 1
      if introFrame <= TitleIntro.hit {
        return riser[introFrame - 1]
      }
    }
    var sound = mix()
    // The 15 s downbeat on every other
    // pass lands at 30, 60, ... seconds.
    let offset = frame - 480_000
    if offset == 0 {
      striking = alternate && onTitle
    }
    if striking {
      sound += impact(offset)
      striking = offset + 1 < layers[8].count
    }
    frame += 1
    if frame == Self.end {
      frame -= 480_000
      alternate.toggle()
    }
    if onTitle, let elapsed {
      self.elapsed = elapsed > 1
        ? elapsed - 1 : nil
    } else if let elapsed,
      elapsed < Self.blendFrames {
      self.elapsed = elapsed + 1
    }
    let input = sound * (1.58 / 16_384)
    let wave = Pair(
      tanhf(input.x), tanhf(input.y)
    )
    var output = filter(wave) * 0.566
    if let index = tailFrame {
      output = TitleIntro.mixTail(
        output, riser[index]
      )
      tailFrame = index + 1 < riser.count
        ? index + 1 : nil
    }
    guard fade > 0 else {
      return output
    }
    let blend = Float(fade) / 320
    let tail = residue * blend
    fade -= 1
    return output * (1 - blend) + tail
  }

  /// 26 Hz high pass at 32 kHz.
  private mutating func filter(
    _ wave: Pair
  ) -> Pair {
    let dry = wave * 0.99639667
    let wet = dry + first
    first = second - dry * 2
    first += wet * 1.99278035
    second = dry - wet * 0.99280631
    return wet
  }

  private func layer(_ index: Int) -> Pair {
    Pair(layers[index][frame])
  }

  private func impact(
    _ offset: Int
  ) -> Pair {
    let progress = Float(elapsed ?? 0)
      / Float(Self.blendFrames)
    let hit = Pair(layers[8][offset])
    return hit * (1 - Self.ramp(progress))
  }

  private func mix() -> Pair {
    var sum = layer(0)
    guard let elapsed, elapsed > 0 else {
      return sum + layer(1)
    }
    if elapsed >= Self.blendFrames {
      for index in 3...7 {
        sum += layer(index)
      }
      return sum
    }
    // Fit all 12 ramp units into the fade.
    let time = Float(elapsed) * 12
      / Float(Self.blendFrames)
    let bass = Self.ramp(time / 4)
    let bed = Self.ramp((time - 0.65) / 7.05)
    let keys = Self.ramp((time - 1.7) / 7.6)
    let air = Self.ramp((time - 2) / 10)
    var horn = 1 - 0.18 * bass
    horn -= 0.65 * keys + 0.17 * air
    sum += layer(1) * horn
    let cut = 0.44 * bass * (1 - keys)
    sum -= layer(2) * cut
    sum += layer(3) * bass
    sum += layer(4) * bed
    sum += layer(5) * (bed * keys)
    sum += layer(6) * keys
    sum += layer(7) * (keys * air)
    return sum * Self.accent(elapsed)
  }

  // A gentle lift at the zoom landing.
  static func accent(_ frame: Int) -> Float {
    let distance = abs(frame - 12_800)
    let rise = 1 - Float(distance) / 3200
    return 1 + 0.08 * ramp(rise)
  }

  private static func ramp(
    _ phase: Float
  ) -> Float {
    let unit = min(1, max(0, phase))
    return unit * unit * (3 - 2 * unit)
  }
}
