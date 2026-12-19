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
  }
}
