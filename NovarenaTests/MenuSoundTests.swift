import AVFAudio
@testable import Novarena
import XCTest

final class MenuSoundTests: XCTestCase {
  @MainActor
  func testRouteChange() async throws {
    var starts = 0
    let music = MenuSound(
      running: { _ in false },
      start: { _ in
        starts += 1
      }
    )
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

  @MainActor
  func testInterruptedOpening() throws {
    var active = false
    var attempts = 0
    let music = MenuSound(
      running: { _ in active },
      start: { _ in
        attempts += 1
        active = attempts == 1
      }
    )
    music.play(true)
    let feed = try XCTUnwrap(music.feed)
    feed.reveal.withLock { $0 = 16_000 }
    XCTAssertEqual(music.introFrame, 16_000)
    music.play(false)
    XCTAssertNil(music.introFrame)
    active = false
    music.play(true)
    XCTAssertEqual(attempts, 2)
    XCTAssertNil(music.introFrame)

    // A stale feed survives a failed
    // resume, but the title must appear.
    XCTAssertEqual(
      feed.reveal.withLock { $0 },
      16_000
    )
    let cue = TitleCue.resolve(
      audio: music.introFrame,
      seconds: 2.3,
      motion: true,
      previous: 16_000
    )
    XCTAssertEqual(cue.frame, TitleIntro.hit)
    XCTAssertEqual(cue.titleOpacity, 1)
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
