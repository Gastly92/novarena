@testable import Novarena
import XCTest

final class GlideTests: XCTestCase {
  func testNoMusic() {
    let bundle = Bundle(for: Self.self)
    XCTAssertThrowsError(
      try Glide(bundle: bundle)
    )
    XCTAssertThrowsError(
      try Glide.decode(Data())
    )
    XCTAssertThrowsError(
      try Glide(
        bundle: bundle, buildup: true
      )
    )
  }

  func testOpeningOnce() throws {
    var song = try Glide(buildup: true)
    var original = try Glide()
    let cue = try TitleIntro.samples()
    let opening = cue.prefix(TitleIntro.hit)
    for sample in opening {
      XCTAssertEqual(song.next(), sample)
    }
    XCTAssertEqual(song.frame, 0)
    XCTAssertEqual(
      song.introFrame, TitleIntro.hit
    )
    for sample in cue.dropFirst(
      TitleIntro.hit
    ) {
      let dry = original.next()
      XCTAssertEqual(
        song.next(),
        TitleIntro.mixTail(dry, sample)
      )
    }
    XCTAssertEqual(
      song.next(), original.next()
    )
    song.leave()
    XCTAssertEqual(
      song.next(), original.next()
    )
    XCTAssertEqual(
      song.introFrame, TitleIntro.end
    )
    XCTAssertEqual(
      song.frame,
      TitleIntro.count - TitleIntro.hit + 2
    )
  }

  func testSkipOpening() throws {
    var song = try Glide(buildup: true)
    var previous = Glide.Pair.zero
    for _ in 0..<(TitleIntro.hit - 1000) {
      previous = song.next()
    }
    song.enter()
    XCTAssertEqual(
      song.introFrame, TitleIntro.end
    )
    XCTAssertEqual(song.next(), previous)
    song.leave()
    _ = song.next()
    XCTAssertEqual(song.frame, 2)
    XCTAssertNil(song.elapsed)
    var original = try Glide()
    original.enter()
    _ = original.next()
    original.leave()
    _ = original.next()
    for _ in 0..<320 {
      XCTAssertTrue(song.next().x.isFinite)
      _ = original.next()
    }
    XCTAssertEqual(
      song.next(), original.next()
    )
    let menu = try Glide(
      menu: true, buildup: true
    )
    XCTAssertEqual(
      menu.introFrame, TitleIntro.end
    )
  }

  func testAcrossJoin() throws {
    var song = try Glide(frame: 735_999)
    song.enter()
    XCTAssertEqual(song.elapsed, 0)
    _ = song.next()
    XCTAssertEqual(song.frame, 256_000)
    song.enter()
    XCTAssertEqual(song.elapsed, 1)
    for _ in 1..<47_999 {
      _ = song.next()
    }
    XCTAssertEqual(song.elapsed, 47_999)
    _ = song.next()
    XCTAssertEqual(song.elapsed, 48_000)
    XCTAssertEqual(song.frame, 303_999)
    XCTAssertTrue(song.next().x.isFinite)
  }

  func testZoomAccent() {
    XCTAssertEqual(Glide.accent(9600), 1)
    XCTAssertEqual(
      Glide.accent(12_800),
      1.08,
      accuracy: 0.0001
    )
    XCTAssertEqual(Glide.accent(16_000), 1)
  }

  func testUnmuteInMenu() throws {
    let song = try Glide(menu: true)
    XCTAssertEqual(song.frame, 256_000)
    XCTAssertEqual(song.elapsed, 48_000)
  }

  func testTitleImpact() throws {
    var song = try Glide(frame: 480_000)
    _ = song.next()
    XCTAssertFalse(song.striking)
    for _ in 0..<480_000 {
      _ = song.next()
    }
    XCTAssertTrue(song.striking)
    song.enter()
    _ = song.next()
    XCTAssertTrue(song.striking)
    for _ in 0..<118_398 {
      _ = song.next()
    }
    XCTAssertFalse(song.striking)
  }

  func testReturnBeforeImpact() throws {
    var menu = try Glide(menu: true)
    for _ in 0..<703_999 {
      _ = menu.next()
    }
    var title = menu
    title.leave()
    _ = title.next()
    _ = title.next()
    XCTAssertEqual(title.elapsed, 47_998)
    XCTAssertTrue(title.striking)
    title.enter()
    _ = title.next()
    XCTAssertTrue(title.striking)

    _ = menu.next()
    _ = menu.next()
    XCTAssertFalse(menu.striking)
  }

  func testReturnToTitle() throws {
    var song = try Glide(menu: true)
    song.leave()
    _ = song.next()
    XCTAssertEqual(song.elapsed, 47_999)
    song.enter()
    _ = song.next()
    XCTAssertEqual(song.elapsed, 48_000)
    song.leave()
    for _ in 0..<48_000 {
      _ = song.next()
    }
    XCTAssertNil(song.elapsed)
    XCTAssertEqual(song.frame, 304_002)
    song.enter()
    song.leave()
    _ = song.next()
    XCTAssertNil(song.elapsed)
  }
}
