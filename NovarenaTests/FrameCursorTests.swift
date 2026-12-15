@testable import ArenaArt
import XCTest

final class FrameCursorTests: XCTestCase {
  func testResetAtDefaultMotionAndSide() {
    var play = Playback()
    let cursor = FrameCursor()
    play.paused = true
    play.frame = 32
    cursor.seek(play.frame)
    XCTAssertEqual(
      cursor.tick(at: 1, play: play), 32
    )

    play.reset(cursor)
    XCTAssertEqual(play, Playback())
    XCTAssertEqual(cursor.frame, 0)
    XCTAssertEqual(
      cursor.tick(at: 2, play: play), 0
    )
    XCTAssertEqual(
      cursor.tick(at: 2.0625, play: play), 3
    )
  }

  func testResetWhileAlreadyPlaying() {
    var play = Playback()
    let cursor = FrameCursor()
    XCTAssertEqual(
      cursor.tick(at: 1, play: play), 0
    )
    XCTAssertEqual(
      cursor.tick(at: 2, play: play), 6
    )
    play.reset(cursor)
    XCTAssertEqual(
      cursor.tick(at: 3, play: play), 0
    )
  }
}
