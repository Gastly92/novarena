import QuartzCore
import RuleSteward
import SpriteKit

/// Keep the origin of an in-flight pan
/// across repaints. Apply finished shots
/// once, even if a display frame drops.
/// A pan dropped partway (a newer pick)
/// leaves the view where it got to.
struct BattleLens {
  var origin: CGPoint?
  var finished = 0.0
  var shots: [Shot] = []
  /// The spot last shown.
  var last: CGPoint?
  /// How wide the view is, of the
  /// player's zoom: 1, or more while a
  /// pair is framed (`Shot.wide`).
  var wide = 1.0
  /// How wide it was as the shot playing
  /// began.
  var widened = 1.0

  mutating func prepare(
    _ motion: BattleMotion,
    centre: CGPoint,
    manual: Bool
  ) {
    if motion.shots.isEmpty {
      origin = centre
      shots = []
      finished = 0
      widened = 1
    } else if manual {
      origin = centre
      shots = []
      finished = motion.shots.last?.end ?? 0
      widened = 1
    } else {
      let kept = motion.shots.filter {
        $0.end > finished
      }
      if let first = shots.first,
        !kept.contains(first) {
        origin = last ?? origin
        widened = wide
      }
      origin = origin ?? centre
      shots = kept
    }
  }

  mutating func sample(
    _ window: BattleWindow,
    at now: Double
  ) -> CGPoint {
    var spot = origin ?? .zero
    var width = widened
    while let shot = shots.first,
      shot.began <= now {
      spot = shot.aim(
        from: spot,
        in: window,
        at: now,
        wide: widened
      )
      width = shot.wide(
        from: widened, in: window, at: now
      )
      if now < shot.end {
        break
      }
      origin = spot
      widened = width
      finished = shot.end
      shots.removeFirst()
    }
    last = spot
    wide = width
    return spot
  }
}

@MainActor
public extension BattlePlayer {
  /// Read the actual centre for a gesture
  /// that starts partway through a pan.
  var visible: Point? {
    guard let middle else {
      return nil
    }
    let step = 0.5.squareRoot()
    let x = (middle.x / 2 + middle.y) / step
    let y = (middle.x / 2 - middle.y) / step
    return Point(
      x: Int(x.rounded()),
      y: Int(y.rounded())
    )
  }

  /// How wide the view is drawn, of the
  /// player's zoom: more than 1 while a
  /// pair is framed. A touch reads it,
  /// to land where things are drawn.
  var wide: Double {
    lens.wide
  }

  /// Bind camera and feet to the same
  /// monotonic clock without rebuilding
  /// the scene every frame.
  func direct(
    _ camera: SKCameraNode?,
    motion: BattleMotion,
    view: Viewport
  ) {
    guard let camera else {
      return
    }
    camera.removeAllActions()
    let now = CACurrentMediaTime()
    if view.shift != viewport?.shift {
      lift = PanelShift(
        from: lift.value(now),
        goal: view.shift,
        began: now
      )
    }
    if motion.shots.isEmpty || view.manual {
      lift = PanelShift(
        from: view.shift,
        goal: view.shift,
        began: now
      )
    }
    viewport = view
    lens.prepare(
      motion,
      centre: view.centre,
      manual: view.manual
    )
    show(camera)
    guard !lens.shots.isEmpty
      || lift.moves(now) else {
      return
    }
    let tick = SKAction.customAction(
      withDuration: 60
    ) { [weak self, weak camera] _, _ in
      Task { @MainActor in
        if let self, let camera {
          self.show(camera)
        }
      }
    }
    camera.run(.repeatForever(tick))
  }

  private func show(
    _ camera: SKCameraNode
  ) {
    guard let view = viewport else {
      return
    }
    let now = CACurrentMediaTime()
    let spot = lens.sample(
      view.window, at: now
    )
    let height = spot.y
      - lift.value(now) * wide
    middle = CGPoint(
      x: spot.x,
      y: height + view.shift * wide
    )
    camera.position = CGPoint(
      x: spot.x, y: height
    )
    camera.setScale(view.scale * wide)
    if lens.shots.isEmpty, !lift.moves(now) {
      camera.removeAllActions()
    }
  }

  /// Scene coordinates, after zoom.
  struct Viewport {
    let centre: CGPoint
    let shift: Double
    let window: BattleWindow
    let manual: Bool
    /// The camera's scale at the
    /// player's zoom.
    let scale: Double

    /// Frame the unobscured area.
    public init(
      centre: CGPoint,
      shift: Double,
      window: BattleWindow,
      manual: Bool,
      scale: Double = 1
    ) {
      self.centre = centre
      self.shift = shift
      self.window = window
      self.manual = manual
      self.scale = scale
    }
  }
}

/// The clear area can change as the
/// next turn's panels take their places.
struct PanelShift {
  var from = 0.0
  var goal = 0.0
  var began = 0.0

  func moves(_ now: Double) -> Bool {
    from != goal && now < began + 0.25
  }

  func value(_ now: Double) -> Double {
    let part = min(1, max(
      0, (now - began) / 0.25
    ))
    let eased = part * part * (3 - 2 * part)
    return from + (goal - from) * eased
  }
}
