import CoreGraphics
import Foundation
import RuleSteward

/// A finger on the arena, from when it
/// went down. A drag from the unit on
/// turn or its ghost moves the planned
/// spot (`Fight.grabs`); any other drag
/// pans. Once it's moved 10 points, it
/// stays a drag, wherever it ends. A tap
/// picks what's there; held half a
/// second or more, it opens the card of
/// the unit there.
@MainActor
struct ArenaTouch {
  /// How long a tap is held to open a
  /// card, in seconds.
  static let long = 0.5

  let camera: ArenaCamera
  /// The spot the arena showed in its
  /// middle as the finger went down.
  let centre: Point
  /// Whether it moves the planned spot.
  let grabs: Bool
  /// When it went down.
  let began: Date
  /// Whether it's moved 10 points or
  /// more since: a drag, not a tap.
  private(set) var drags = false

  /// A finger down at `location` (points)
  /// at `time`, on `fight`'s arena seen
  /// through `camera`.
  init(
    at location: CGPoint,
    time: Date,
    camera: ArenaCamera,
    fight: Fight
  ) {
    self.camera = camera
    centre = camera.clamp(fight.centre)
    grabs = fight.grabs(camera.spot(
      at: location, centre: centre
    ))
    began = time
  }

  /// The finger at `location`, moved by
  /// `translation` since it went down: a
  /// drag (once it's gone 10 points or
  /// more) moves the planned spot there,
  /// or pans.
  mutating func moved(
    to location: CGPoint,
    by translation: CGSize,
    on fight: Fight
  ) {
    if !ArenaCamera.isTap(translation) {
      drags = true
    }
    guard drags else {
      return
    }
    drag(
      to: location,
      by: translation,
      on: fight
    )
  }

  /// Moves the planned spot to `location`,
  /// or pans by `translation`.
  private func drag(
    to location: CGPoint,
    by translation: CGSize,
    on fight: Fight
  ) {
    if grabs {
      fight.touch(
        camera.spot(
          at: location, centre: centre
        ),
        moved: true,
        lifted: false
      )
    } else {
      fight.pan(to: camera.panned(
        centre, by: translation
      ))
    }
  }

  /// The finger lifted at `location` at
  /// `time`: a drag ends there; a tap
  /// picks what's there, or held long
  /// enough, opens a card.
  func lifted(
    at location: CGPoint,
    by translation: CGSize,
    time: Date,
    on fight: Fight
  ) {
    var touch = self
    touch.moved(
      to: location,
      by: translation,
      on: fight
    )
    guard !touch.drags else {
      return
    }
    let spot = camera.spot(
      at: location, centre: centre
    )
    if time.timeIntervalSince(began)
      >= Self.long {
      fight.inspect(at: spot)
    } else {
      fight.touch(
        spot, moved: false, lifted: true
      )
    }
  }
}
