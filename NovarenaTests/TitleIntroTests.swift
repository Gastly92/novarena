@testable import Novarena
import XCTest

final class TitleIntroTests: XCTestCase {
  func testRiser() throws {
    let samples = try TitleIntro.samples()
    XCTAssertEqual(samples.count, 84_480)
    XCTAssertEqual(
      try XCTUnwrap(samples.first), .zero
    )
    XCTAssertEqual(
      try XCTUnwrap(samples.last), .zero
    )
    let peak = samples.reduce(Float.zero) {
      max($0, abs($1.x), abs($1.y))
    }
    XCTAssertGreaterThan(peak, 0.30)
    XCTAssertLessThan(peak, 0.9)
    XCTAssertTrue(samples.allSatisfy {
      $0.x.isFinite && $0.y.isFinite
    })
  }

  func testMissingCue() {
    XCTAssertThrowsError(
      try TitleIntro.samples(
        bundle: Bundle(for: Self.self)
      )
    )
  }

  func testSwellGrowsWithoutStatic() throws {
    let samples = try TitleIntro.samples()
    let span = TitleIntro.rate / 4
    func energy(_ start: Int) -> Float {
      samples[start..<(start + span)]
        .reduce(Float.zero) {
          $0 + $1.x * $1.x + $1.y * $1.y
        } / Float(span)
    }
    let early = energy(3_200)
    let late = energy(
      TitleIntro.hit - 11_200
    )
    let middle = energy(24_000)
    XCTAssertGreaterThan(early, 0.001)
    XCTAssertGreaterThan(middle, early * 3)
    XCTAssertGreaterThan(late, middle * 8)
    XCTAssertLessThan(late, early * 65)
    let step = zip(
      samples, samples.dropFirst()
    ).reduce(Float.zero) { peak, pair in
      let change = pair.1 - pair.0
      return max(
        peak, abs(change.x), abs(change.y)
      )
    }
    XCTAssertLessThan(step, 0.10)
  }

  func testTailHeadroom() {
    let score = SIMD2<Float>(0.99, -0.99)
    let tail = SIMD2<Float>(0.5, -0.5)
    let mix = TitleIntro.mixTail(score, tail)
    XCTAssertEqual(
      mix.x, 0.995, accuracy: 0.0001
    )
    XCTAssertEqual(
      mix.y, -0.995, accuracy: 0.0001
    )
    XCTAssertEqual(
      TitleIntro.mixTail(score, .zero),
      score
    )
  }

  func testStudioCredit() {
    func cue(_ frame: Int) -> TitleCue {
      TitleCue.resolve(
        audio: frame, seconds: 0,
        motion: true
      )
    }
    XCTAssertEqual(cue(0).studioOpacity, 0)
    XCTAssertEqual(
      cue(6_400).studioOpacity, 1
    )
    let holding = cue(32_000)
    XCTAssertEqual(holding.shade, 1)
    XCTAssertEqual(holding.titleOpacity, 0)
    XCTAssertEqual(
      holding.particleOpacity, 0
    )
    let fading = cue(44_000)
    XCTAssertEqual(fading.studioOpacity, 0.5)
    XCTAssertEqual(fading.shade, 1)
    let gone = cue(51_200)
    XCTAssertEqual(gone.studioOpacity, 0)
    XCTAssertEqual(gone.shade, 1)
    let emerging = cue(62_400)
    XCTAssertEqual(emerging.studioOpacity, 0)
    XCTAssertEqual(emerging.shade, 0.5)
    XCTAssertEqual(emerging.titleOpacity, 0)
    XCTAssertEqual(
      cue(73_600).titleOpacity, 1
    )
    XCTAssertEqual(
      cue(83_200).studioOpacity, 0
    )
  }

  func testImpactClock() {
    let before = TitleCue.resolve(
      audio: TitleIntro.hit - 1, seconds: 0,
      motion: true
    )
    XCTAssertEqual(before.titleOpacity, 0)
    XCTAssertEqual(before.ringOpacity, 0)
    XCTAssertGreaterThan(
      before.particleOpacity, 0
    )
    XCTAssertGreaterThan(
      before.particleDistance, 32
    )
    XCTAssertGreaterThan(before.shade, 0)
    let hit = TitleCue.resolve(
      audio: TitleIntro.hit, seconds: 0,
      motion: true
    )
    XCTAssertEqual(hit.titleOpacity, 1)
    XCTAssertEqual(hit.shade, 0)
    XCTAssertEqual(hit.scale, 1.18)
    XCTAssertEqual(hit.ringOpacity, 0.65)
    XCTAssertEqual(hit.ringScale, 0.14)
    XCTAssertEqual(hit.settle, 0)
    XCTAssertEqual(hit.rise, 1)
    let after = TitleCue.resolve(
      audio: TitleIntro.end, seconds: 0,
      motion: true
    )
    XCTAssertEqual(after.scale, 1)
    XCTAssertEqual(after.ringOpacity, 0)
    XCTAssertEqual(after.particleOpacity, 0)
  }

  func testSilentAndStillTitle() {
    let start = TitleCue.resolve(
      audio: nil, seconds: -1,
      motion: true
    )
    XCTAssertEqual(start.frame, 0)
    XCTAssertEqual(start.shade, 1)
    XCTAssertEqual(start.particleOpacity, 0)
    let muted = TitleCue.resolve(
      audio: nil, seconds: 2.3,
      motion: true
    )
    XCTAssertEqual(
      muted.frame, TitleIntro.hit
    )
    let settling = TitleCue.resolve(
      audio: nil, seconds: 2.5,
      motion: true
    )
    XCTAssertLessThan(
      settling.frame, TitleIntro.end
    )
    XCTAssertGreaterThan(
      settling.frame, TitleIntro.hit
    )
    let end = TitleCue.resolve(
      audio: nil, seconds: 2.6,
      motion: true
    )
    XCTAssertEqual(end.frame, TitleIntro.end)
    let long = TitleCue.resolve(
      audio: nil, seconds: 10,
      motion: true
    )
    XCTAssertEqual(
      long.frame, TitleIntro.end
    )
    let still = TitleCue.resolve(
      audio: 0, seconds: 0, motion: false
    )
    XCTAssertEqual(
      still.frame, TitleIntro.end
    )
    XCTAssertEqual(still.titleOpacity, 1)
    XCTAssertEqual(still.studioOpacity, 0)
  }
}
