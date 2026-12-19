import AVFAudio
import os
import SwiftUI

/// The render thread alone owns the
/// cursor. Read the tap without waiting
/// on the UI, once per buffer.
struct MusicFeed: Sendable {
  let requested = OSAllocatedUnfairLock(
    initialState: false
  )
  let cursor: OSAllocatedUnfairLock<Glide>

  init(_ score: Glide) {
    cursor = OSAllocatedUnfairLock(
      initialState: score
    )
  }

  func render(
    _ count: AVAudioFrameCount,
    into list: UnsafeMutablePointer<
      AudioBufferList
    >
  ) {
    let buffers =
      UnsafeMutableAudioBufferListPointer(
        list
      )
    let left = buffers[0].mData?
      .assumingMemoryBound(to: Float.self)
    let right = buffers[1].mData?
      .assumingMemoryBound(to: Float.self)
    let tap = requested.withLockIfAvailable {
      $0
    }
    cursor.withLockUnchecked { score in
      if tap == true { score.enter() }
      for index in 0..<Int(count) {
        let pair = score.next()
        left?[index] = pair.x
        right?[index] = pair.y
      }
    }
  }

  var block: AVAudioSourceNodeRenderBlock {
    { _, _, count, list in
      render(count, into: list)
      return noErr
    }
  }
}

extension EnvironmentValues {
  @Entry var soundtrack: MenuSound?
}

/// One engine per app. Pause keeps both
/// the cursor and the filter history.
@Observable
@MainActor
final class MenuSound {
  var battle = false
  private var entered = false
  private var feed: MusicFeed?
  private let engine = AVAudioEngine()

  func enter() {
    entered = true
    feed?.requested.withLock { $0 = true }
  }

  func play(_ active: Bool) {
    if active {
      prepare()
      guard feed != nil else { return }
      let session =
        AVAudioSession.sharedInstance()
      try? session.setCategory(.ambient)
      try? engine.start()
    } else {
      engine.pause()
    }
  }

  private func prepare() {
    guard feed == nil,
      let glide = try? Glide(menu: entered),
      let format = AVAudioFormat(
        standardFormatWithSampleRate: 32_000,
        channels: 2
      ) else { return }
    let stream = MusicFeed(glide)
    stream.requested.withLock {
      $0 = entered
    }
    let node = AVAudioSourceNode(
      format: format,
      renderBlock: stream.block
    )
    engine.attach(node)
    engine.connect(
      node, to: engine.mainMixerNode,
      format: format
    )
    feed = stream
  }
}
