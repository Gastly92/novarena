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

  mutating func prepare(
    _ motion: BattleMotion,
    centre: CGPoint,
    manual: Bool
  ) {
    if motion.shots.isEmpty {
      origin = centre
      shots = []
      finished = 0
    } else if manual {
      origin = centre
      shots = []
      finished = motion.shots.last?.end ?? 0
    } else {
      let kept = motion.shots.filter {
        $0.end > finished
      }
      if let first = shots.first,
        !kept.contains(first) {
        origin = last ?? origin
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
    while let shot = shots.first,
      shot.began <= now {
      spot = shot.aim(
        from: spot, in: window, at: now
      )
      if now < shot.end {
        break
      }
      origin = spot
      finished = shot.end
      shots.removeFirst()
    }
    last = spot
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
    let height = spot.y - lift.value(now)
    middle = CGPoint(
      x: spot.x, y: height + view.shift
    )
    camera.position = CGPoint(
      x: spot.x, y: height
    )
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

    /// Frame the unobscured area.
    public init(
      centre: CGPoint,
      shift: Double,
      window: BattleWindow,
      manual: Bool
    ) {
      self.centre = centre
      self.shift = shift
      self.window = window
      self.manual = manual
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
