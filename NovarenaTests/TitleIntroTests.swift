@testable import Novarena
import XCTest

final class TitleIntroTests: XCTestCase {
  func testLookoutSweep() {
    let hit = TitleIntro.hit
    let start = TitleCue(frame: hit - 16_000)
    let midway = TitleCue(frame: hit - 8000)
    XCTAssertGreaterThan(
      start.slide, 405 * start.zoom
    )
    XCTAssertEqual(
      TitleCue(frame: 0).slide, start.slide
    )
    XCTAssertEqual(start.zoom, 0.7)
    XCTAssertEqual(midway.slide, 75)
    XCTAssertEqual(
      midway.zoom, 0.925, accuracy: 0.0001
    )
    for frame in [hit, TitleIntro.end] {
      let landed = TitleCue(frame: frame)
      XCTAssertEqual(landed.slide, 0)
      XCTAssertEqual(landed.zoom, 1)
    }
  }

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
    let early = energy(3200)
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

  func testArtBuildup() {
    let start = TitleCue(frame: 0)
    XCTAssertEqual(start.shade, 1)
    XCTAssertEqual(start.particleOpacity, 0)
    let middle = TitleCue(frame: 36_800)
    XCTAssertEqual(middle.shade, 0.5)
    XCTAssertEqual(middle.titleOpacity, 0)
    XCTAssertGreaterThan(
      middle.particleOpacity, 0
    )
    let hit = TitleCue(frame: TitleIntro.hit)
    XCTAssertEqual(hit.shade, 0)
    XCTAssertEqual(hit.titleOpacity, 1)
  }

  func testStalledClock() {
    // A healthy cursor leads the reveal.
    let live = cue(16_000, 0.6)
    XCTAssertEqual(live.frame, 16_000)
    // Even if the engine reports running,
    // stale frames yield to the deadline.
    let stalled = cue(
      16_000,
      1,
      after: live.frame
    )
    XCTAssertEqual(stalled.frame, 24_000)
    let silent = cue(
      nil,
      1.5,
      after: stalled.frame
    )
    XCTAssertEqual(silent.frame, 48_000)
    // A late return to the audio cursor
    // cannot rewind the animation.
    let late = cue(
      17_000,
      1.625,
      after: silent.frame
    )
    XCTAssertEqual(late.frame, silent.frame)
    let done = cue(
      17_000,
      3,
      after: late.frame
    )
    XCTAssertEqual(
      done.frame, TitleIntro.end
    )
    let reset = cue(0, 0, after: done.frame)
    XCTAssertEqual(reset.frame, done.frame)
  }

  private func cue(
    _ audio: Int?,
    _ seconds: TimeInterval,
    after previous: Int = 0
  ) -> TitleCue {
    TitleCue.resolve(
      audio: audio,
      seconds: seconds,
      motion: true,
      previous: previous
    )
  }

  func testImpactClock() {
    let before = cue(TitleIntro.hit - 1, 0)
    XCTAssertEqual(before.titleOpacity, 0)
    XCTAssertEqual(before.ringOpacity, 0)
    XCTAssertGreaterThan(
      before.particleOpacity, 0
    )
    XCTAssertGreaterThan(
      before.particleDistance, 32
    )
    XCTAssertGreaterThan(before.shade, 0)
    let hit = cue(TitleIntro.hit, 0)
    XCTAssertEqual(hit.titleOpacity, 1)
    XCTAssertEqual(hit.shade, 0)
    XCTAssertEqual(hit.scale, 1.18)
    XCTAssertEqual(hit.ringOpacity, 0.65)
    XCTAssertEqual(hit.ringScale, 0.14)
    XCTAssertEqual(hit.settle, 0)
    XCTAssertEqual(hit.rise, 1)
    let after = cue(TitleIntro.end, 0)
    XCTAssertEqual(after.scale, 1)
    XCTAssertEqual(after.ringOpacity, 0)
    XCTAssertEqual(after.particleOpacity, 0)
  }

  func testSilentAndStillTitle() {
    let start = cue(nil, -1)
    XCTAssertEqual(start.frame, 0)
    XCTAssertEqual(start.shade, 1)
    XCTAssertEqual(start.particleOpacity, 0)
    let muted = cue(nil, 2.3)
    XCTAssertEqual(
      muted.frame, TitleIntro.hit
    )
    let settling = cue(nil, 2.5)
    XCTAssertLessThan(
      settling.frame, TitleIntro.end
    )
    XCTAssertGreaterThan(
      settling.frame, TitleIntro.hit
    )
    let end = cue(nil, 2.6)
    XCTAssertEqual(end.frame, TitleIntro.end)
    let long = cue(nil, 10)
    XCTAssertEqual(
      long.frame, TitleIntro.end
    )
    let still = TitleCue.resolve(
      audio: 0,
      seconds: 0,
      motion: false
    )
    XCTAssertEqual(
      still.frame, TitleIntro.end
    )
    XCTAssertEqual(still.titleOpacity, 1)
  }
}
