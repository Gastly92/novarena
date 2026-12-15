import QuartzCore
import RuleSteward
import SpriteKit

/// Keep the origin of an in-flight pan
/// across repaints. Apply finished shots
/// once, even if a display frame drops.
struct BattleLens {
  var origin: CGPoint?
  var finished = 0.0
  var shots: [Shot] = []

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
      origin = origin ?? centre
      shots = motion.shots.filter {
        $0.end > finished
      }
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
    return spot
  }
}

@MainActor
public extension BattlePlayer {
  /// Read the actual centre for a gesture
  /// that starts partway through a pan.
  var visible: Point? {
    guard let middle else { return nil }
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
    guard let camera else { return }
    camera.removeAllActions()
    viewport = view
    lens.prepare(
      motion,
      centre: view.centre,
      manual: view.manual
    )
    show(camera)
    guard !lens.shots.isEmpty else { return }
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
    let spot = lens.sample(
      view.window, at: CACurrentMediaTime()
    )
    middle = spot
    camera.position = CGPoint(
      x: spot.x, y: spot.y - view.shift
    )
    if lens.shots.isEmpty {
      camera.removeAllActions()
    }
  }

  /// Scene coordinates, after zoom.
  struct Viewport {
    let centre: CGPoint
    let shift: Double
    let window: BattleWindow
    let manual: Bool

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
