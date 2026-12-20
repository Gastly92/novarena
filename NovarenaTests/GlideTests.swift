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
