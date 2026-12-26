import AVFAudio
import Combine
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
  let reveal: OSAllocatedUnfairLock<Int>

  init(_ score: Glide) {
    cursor = OSAllocatedUnfairLock(
      initialState: score
    )
    reveal = OSAllocatedUnfairLock(
      initialState: score.introFrame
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
    let frame = cursor.withLockUnchecked {
      if tap == true { $0.enter() }
      if tap == false { $0.leave() }
      for index in 0..<Int(count) {
        let pair = $0.next()
        left?[index] = pair.x
        right?[index] = pair.y
      }
      return $0.introFrame
    }
    // The UI must never make audio wait.
    _ = reveal.withLockIfAvailable {
      $0 = frame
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
  typealias Start = (AVAudioEngine) -> Void
  typealias Running = (AVAudioEngine) -> Bool

  var battle = false
  private var entered = false
  private(set) var feed: MusicFeed?
  let engine = AVAudioEngine()
  private var wanted = false
  private var tokens = Set<AnyCancellable>()
  private let start: Start
  private let running: Running

  init(
    running: @escaping Running = {
      $0.isRunning
    },
    start: @escaping Start = { engine in
      try? engine.start()
    }
  ) {
    self.start = start
    self.running = running
    NotificationCenter.default.publisher(
      for: .AVAudioEngineConfigurationChange,
      object: engine
    )
    .sink { @Sendable [weak self] _ in
      DispatchQueue.main.async { [self] in
        self?.resume()
      }
    }
    .store(in: &tokens)
  }

  var introFrame: Int? {
    wanted && !battle && running(engine)
      ? feed?.reveal.withLock { $0 } : nil
  }

  func setMenu(_ menu: Bool) {
    entered = menu
    feed?.requested.withLock { $0 = menu }
  }

  func play(_ active: Bool) {
    wanted = active
    if active {
      prepare()
      resume()
    } else {
      engine.pause()
    }
  }

  private func resume() {
    guard wanted, !battle, feed != nil,
      !running(engine) else { return }
    let session =
      AVAudioSession.sharedInstance()
    try? session.setCategory(.ambient)
    start(engine)
  }

  private func prepare() {
    guard feed == nil,
      let glide = try? Glide(
        menu: entered, buildup: true
      ),
      let format = AVAudioFormat(
        standardFormatWithSampleRate: 32_000,
        channels: 2
      ) else { return }
    let stream = MusicFeed(glide)
    let node = AVAudioSourceNode(
      format: format,
      renderBlock: stream.block
    )
    engine.attach(node)
    engine.connect(
      node,
      to: engine.mainMixerNode,
      format: format
    )
    feed = stream
    setMenu(entered)
  }
}
