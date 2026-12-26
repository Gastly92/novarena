import Foundation

/// A stereo frame on the shared clock.
/// The first 8 seconds play once. The
/// join is half a second past the beat
/// to keep the drum transient intact.
struct Glide: Sendable {
  typealias Pair = SIMD2<Float>
  typealias Sample = SIMD2<Int16>

  static let end = 736_000
  static let beat = 15_000
  private let layers: [[Sample]]
  private let riser: [Pair]
  private let accent: [Pair]
  private var accentFrame: Int?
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
    introFrame = opens ? 0 : TitleIntro.end
    riser = opens ? TitleIntro.samples() : []
    accent = opens
      ? TitleIntro.accentSamples() : []
    onTitle = !menu
    elapsed = menu ? 180_000 : nil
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

  /// A second tap cannot move the beat.
  mutating func enter() {
    onTitle = false
    // Keep a short tail when a tap cuts
    // the riser before its own fade.
    if introFrame > 0,
      introFrame < riser.count {
      residue = riser[introFrame - 1]
      fade = 320
    }
    introFrame = TitleIntro.end
    let step = Self.beat
    elapsed = elapsed
      ?? -((step - frame % step) % step)
  }

  /// Reverse only the blend. The clock
  /// and filter keep moving forward.
  mutating func leave() {
    onTitle = true
  }

  mutating func next() -> Pair {
    if introFrame < TitleIntro.end {
      if introFrame == TitleIntro.hit {
        accentFrame = accent.isEmpty
          ? nil : 0
      }
      introFrame += 1
      if introFrame <= riser.count {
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
      sound += Pair(layers[8][offset])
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
      elapsed < 180_000 {
      self.elapsed = elapsed + 1
    }
    let input = sound * (1.58 / 16_384)
    let wave = Pair(
      tanhf(input.x), tanhf(input.y)
    )
    var output = filter(wave) * 0.566
    if let index = accentFrame {
      output = TitleIntro.mixAccent(
        output, accent[index]
      )
      accentFrame = index + 1 < accent.count
        ? index + 1 : nil
    }
    guard fade > 0 else { return output }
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

  private func mix() -> Pair {
    var sum = layer(0)
    guard let elapsed, elapsed > 0 else {
      return sum + layer(1)
    }
    if elapsed >= 180_000 {
      for index in 3...7 {
        sum += layer(index)
      }
      return sum
    }
    let time = Float(elapsed) / 15_000
    let bass = ramp(time / 4)
    let bed = ramp((time - 0.65) / 7.05)
    let keys = ramp((time - 1.7) / 7.6)
    let air = ramp((time - 2) / 10)
    var horn = 1 - 0.18 * bass
    horn -= 0.65 * keys + 0.17 * air
    sum += layer(1) * horn
    let cut = 0.44 * bass * (1 - keys)
    sum -= layer(2) * cut
    sum += layer(3) * bass
    sum += layer(4) * bed
    sum += layer(5) * (bed * keys)
    sum += layer(6) * keys
    return sum + layer(7) * (keys * air)
  }

  private func ramp(
    _ phase: Float
  ) -> Float {
    let unit = min(1, max(0, phase))
    return unit * unit * (3 - 2 * unit)
  }
}
