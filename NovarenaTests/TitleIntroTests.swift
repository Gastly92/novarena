@testable import Novarena
import XCTest

final class TitleIntroTests: XCTestCase {
  func testRiser() throws {
    let samples = TitleIntro.samples()
    XCTAssertEqual(samples.count, 73_600)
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

  func testAcceleratingLevel() {
    let start = TitleIntro.level(0)
    let mid = TitleIntro.level(0.5)
    let end = TitleIntro.level(1)
    XCTAssertEqual(start, 0.75)
    XCTAssertEqual(end, 4.7, accuracy: 0.001)
    XCTAssertLessThan(
      mid / start, end / mid
    )
    let late = TitleIntro.level(0.75)
    let early = TitleIntro.level(0.25)
    XCTAssertGreaterThan(
      end / late, early / start
    )
  }

  func testSwellGrowsWithoutStatic() {
    let samples = TitleIntro.samples()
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
    XCTAssertGreaterThan(early, 0.006)
    XCTAssertGreaterThan(late, early * 12)
    XCTAssertLessThan(late, early * 55)
    let step = zip(
      samples, samples.dropFirst()
    ).reduce(Float.zero) { peak, pair in
      let change = pair.1 - pair.0
      return max(
        peak, abs(change.x), abs(change.y)
      )
    }
    XCTAssertLessThan(step, 0.09)
  }

  func testExtendedRiseAndRoll() throws {
    let start = TitleIntro.rollStart
    let count = TitleIntro.hit - start
    XCTAssertEqual(count, 32_000)
    XCTAssertEqual(
      TitleIntro.progress(start),
      Float(41_600) / 57_600,
      accuracy: 0.0001
    )
    XCTAssertEqual(
      TitleIntro.progress(TitleIntro.hit), 1
    )
    let roll = TitleIntro.timpaniRoll()
    XCTAssertEqual(roll.count, count)
    XCTAssertEqual(
      try XCTUnwrap(roll.first), 0
    )
    XCTAssertEqual(
      try XCTUnwrap(roll.last), 0
    )
    let early = roll.prefix(8_000).reduce(
      Float.zero
    ) { $0 + $1 * $1 }
    let late = roll.suffix(8_000).reduce(
      Float.zero
    ) { $0 + $1 * $1 }
    XCTAssertGreaterThan(late, early * 4)
    XCTAssertTrue(roll.allSatisfy {
      $0.isFinite && abs($0) < 0.75
    })
  }

  func testAccent() throws {
    let accent = TitleIntro.accentSamples()
    XCTAssertEqual(accent.count, 48_000)
    XCTAssertEqual(
      try XCTUnwrap(accent.first), .zero
    )
    XCTAssertEqual(
      try XCTUnwrap(accent.last), .zero
    )
    let peak = accent.reduce(Float.zero) {
      max($0, abs($1.x), abs($1.y))
    }
    XCTAssertGreaterThan(peak, 0.15)
    XCTAssertLessThan(peak, 0.85)
    XCTAssertTrue(accent.allSatisfy {
      $0.x.isFinite && $0.y.isFinite
    })
    let ring = accent[32_000..<38_400]
      .reduce(Float.zero) {
        $0 + $1.x * $1.x + $1.y * $1.y
      } / 6_400
    XCTAssertGreaterThan(ring, 0.0001)
    let full = SIMD2<Float>(0.99, -0.99)
    for sample in accent {
      let mixed = TitleIntro.mixAccent(
        full, sample
      )
      XCTAssertLessThanOrEqual(
        abs(mixed.x), 1
      )
      XCTAssertLessThanOrEqual(
        abs(mixed.y), 1
      )
    }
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
  }
}
