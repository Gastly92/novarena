import CoreGraphics
import Foundation
import QuartzCore
import RuleSteward

/// A finger on the arena, from when it
/// went down. A drag from the unit on
/// turn (its circle or where it stands)
/// or its ghost moves the planned spot
/// (`Fight.grabs`), keeping the finger
/// as far from it as it started; any
/// other drag pans. Once it's moved 10
/// points, it stays a drag, wherever it
/// ends. A tap
/// picks what's there; held half a
/// second or more, it opens the card of
/// the unit there.
@MainActor
struct ArenaTouch {
  /// How long a tap is held to open a
  /// card, in seconds.
  static let long = 0.5

  /// Freeze the camera and feet together
  /// so a walk during a press cannot
  /// change which unit was touched.
  private let feet: [Int: Point]
  private let tokens: [ArenaDrawing.Token]
  let camera: ArenaCamera
  /// The spot the arena showed in its
  /// middle as the finger went down.
  let centre: Point
  /// Whether it moves the planned spot.
  let grabs: Bool
  /// How far the finger is from where
  /// what it grabbed is drawn, in points.
  let hold: CGVector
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
    fight: Fight,
    visible: Point? = nil,
    now: Double = CACurrentMediaTime()
  ) {
    self.camera = camera
    let spots = fight.motion.feet(at: now)
    feet = spots
    tokens = fight.drawing.tokens.map {
      var token = $0
      token.place = spots[token.id]
        ?? token.place
      return token
    }
    let middle = visible
      ?? camera.clamp(fight.centre)
    let hit = camera.hit(
      at: location,
      centre: middle,
      among: tokens
    )
    let drawn = camera.location(
      of: hit.spot, centre: middle
    )
    centre = middle
    grabs = fight.grabs(on: hit, feet: feet)
    hold = CGVector(
      dx: location.x - drawn.x,
      dy: location.y - drawn.y
    )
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
        camera.floor(
          at: CGPoint(
            x: location.x - hold.dx,
            y: location.y - hold.dy
          ),
          centre: centre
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
  /// enough, opens a card: on a unit
  /// standing there, that unit's. While
  /// Wait chooses which way to face, a
  /// tap is the floor under the finger,
  /// even over a unit's figure (0.0.55's
  /// notes: one over the unit's own,
  /// which stands up the screen from its
  /// circle, faced its own spot, so taps
  /// just in front did nothing).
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
    let hit = fight.facing
      ? ArenaCamera.Hit.floor(camera.floor(
        at: location, centre: centre
      ))
      : camera.hit(
        at: location,
        centre: centre,
        among: tokens
      )
    let held = time.timeIntervalSince(
      began
    ) >= Self.long
    switch hit {
    case let .unit(id, _) where held:
      fight.inspect(id)
    case let .floor(spot) where held:
      fight.inspect(at: spot, feet: feet)
    case let .unit(id, place):
      fight.tap(
        unit: id, at: place, feet: feet
      )
    case let .floor(spot):
      fight.touch(
        spot,
        moved: false,
        lifted: true,
        feet: feet
      )
    }
  }
}
