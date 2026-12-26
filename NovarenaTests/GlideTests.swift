import AVFAudio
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
    for _ in 0..<(TitleIntro.hit - 1_000) {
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
    XCTAssertEqual(song.elapsed, -14_001)
    _ = song.next()
    XCTAssertEqual(song.frame, 256_000)
    song.enter()
    XCTAssertEqual(song.elapsed, -14_000)
    for _ in 0..<14_000 {
      _ = song.next()
    }
    XCTAssertEqual(song.elapsed, 0)
    for _ in 0..<180_001 {
      _ = song.next()
    }
    XCTAssertEqual(song.elapsed, 180_000)
    XCTAssertEqual(song.frame, 450_001)
    XCTAssertTrue(song.next().x.isFinite)
  }

  func testUnmuteInMenu() throws {
    let song = try Glide(menu: true)
    XCTAssertEqual(song.frame, 256_000)
    XCTAssertEqual(song.elapsed, 180_000)
  }

  @MainActor
  func testRouteChange() async throws {
    var starts = 0
    let music = MenuSound { _ in
      starts += 1
    }
    music.play(true)
    music.setMenu(true)
    let feed = try XCTUnwrap(music.feed)
    feed.cursor.withLock { song in
      song.enter()
      _ = song.next()
    }
    XCTAssertEqual(starts, 1)
    await changeRoute(music)
    XCTAssertEqual(starts, 2)
    let score = music.feed?.cursor.withLock {
      $0
    }
    XCTAssertEqual(score?.frame, 1)
    XCTAssertEqual(score?.elapsed, 1)

    music.battle = true
    await changeRoute(music)
    XCTAssertEqual(starts, 2)
    music.battle = false
    music.play(false)
    await changeRoute(music)
    XCTAssertEqual(starts, 2)
  }

  @MainActor
  private func changeRoute(
    _ music: MenuSound
  ) async {
    NotificationCenter.default.post(
      name: Notification.Name
        .AVAudioEngineConfigurationChange,
      object: music.engine
    )
    // Drain the queued recovery first.
    await withCheckedContinuation { done in
      DispatchQueue.main.async {
        done.resume()
      }
    }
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
    XCTAssertEqual(title.elapsed, 179_998)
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
    XCTAssertEqual(song.elapsed, 179_999)
    song.enter()
    _ = song.next()
    XCTAssertEqual(song.elapsed, 180_000)
    song.leave()
    for _ in 0..<180_000 {
      _ = song.next()
    }
    XCTAssertNil(song.elapsed)
    XCTAssertEqual(song.frame, 436_002)
    song.enter()
    song.leave()
    _ = song.next()
    XCTAssertNil(song.elapsed)
  }

  func testOpeningFeed() throws {
    let song = try Glide(buildup: true)
    let feed = MusicFeed(song)
    let format = try XCTUnwrap(
      AVAudioFormat(
        standardFormatWithSampleRate: 32_000,
        channels: 2
      )
    )
    let audio = try XCTUnwrap(
      AVAudioPCMBuffer(
        pcmFormat: format,
        frameCapacity: 1024
      )
    )
    audio.frameLength = 1024
    feed.render(
      1024,
      into: audio.mutableAudioBufferList
    )
    XCTAssertEqual(
      feed.reveal.withLock { $0 }, 1024
    )
    XCTAssertEqual(
      feed.cursor.withLock { $0.frame }, 0
    )
    feed.requested.withLock { $0 = true }
    feed.render(
      1024,
      into: audio.mutableAudioBufferList
    )
    XCTAssertEqual(
      feed.reveal.withLock { $0 },
      TitleIntro.end
    )
    XCTAssertEqual(
      feed.cursor.withLock { $0.frame }, 1024
    )
  }

  func testStereo() throws {
    let feed = try MusicFeed(Glide())
    let format = try XCTUnwrap(
      AVAudioFormat(
        standardFormatWithSampleRate: 32_000,
        channels: 2
      )
    )
    let audio = try XCTUnwrap(
      AVAudioPCMBuffer(
        pcmFormat: format,
        frameCapacity: 1024
      )
    )
    audio.frameLength = 1024
    var silent = ObjCBool(false)
    var stamp = AudioTimeStamp()
    feed.requested.withLock { $0 = true }
    let result = feed.block(
      &silent,
      &stamp,
      1024,
      audio.mutableAudioBufferList
    )
    XCTAssertEqual(result, noErr)
    XCTAssertEqual(
      feed.reveal.withLock { $0 },
      TitleIntro.end
    )
    let frames = try XCTUnwrap(
      audio.floatChannelData
    )
    XCTAssertNotEqual(frames[0][990], 0)
    XCTAssertNotEqual(frames[1][990], 0)
    XCTAssertEqual(
      feed.cursor.withLock { $0.elapsed },
      1024
    )
    feed.requested.withLock { $0 = false }
    feed.render(
      1024,
      into: audio.mutableAudioBufferList
    )
    XCTAssertNil(
      feed.cursor.withLock { $0.elapsed }
    )
  }
}
