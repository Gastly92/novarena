import MetalKit
import RuleSteward
import SpriteKit

/// One cache per arena, retained through
/// camera repaints.
public final class BattlePlayer {
  var lift = PanelShift()
  var viewport: Viewport?
  var lens = BattleLens()
  var middle: CGPoint?

  private struct Target {
    let key: String
    let buffer: PortraitBuffer
  }

  private var buffers: [Int: Target]

  /// Allocate render targets on demand.
  public init() {
    buffers = [:]
  }
}

@MainActor
extension BattlePlayer {
  private static var painters =
    [String: Painter]()

  private static func painter(
    _ key: String
  ) -> Painter? {
    if let cached = painters[key] {
      return cached
    }
    guard let pack =
      ArtCatalog.shared.pack(key),
      let device =
        MTLCreateSystemDefaultDevice()
    else { return nil }
    let result = try? Painter(device, pack)
    painters[key] = result
    return result
  }

  /// Attach the model to the existing
  /// SpriteKit ordering and camera.
  public func attach(
    _ piece: Piece,
    body: SKNode,
    base: SKNode,
    motion: BattleMotion
  ) -> SKNode {
    let node = SKNode()
    node.addChild(body)
    let renderer = piece.model.flatMap {
      Self.painter($0)
    }
    let buffer = renderer.flatMap {
      self.buffer(for: piece, using: $0)
    }
    if let sprite = buffer?.sprite {
      sprite.removeFromParent()
      let anchor = SKNode()
      anchor.position = piece.foot
      node.addChild(anchor)
      anchor.addChild(sprite)
      sprite.alpha = body.alpha
    }
    let beats = motion.tracks[piece.id] ?? []
    let update = Tick(
      piece: piece,
      beats: beats,
      buffer: buffer,
      body: body,
      base: base
    )
    update.draw(renderer)
    if buffer != nil || !beats.isEmpty {
      let draw = SKAction.customAction(
        withDuration: 60
      ) { _, _ in
        Task { @MainActor in
          update.draw(renderer)
        }
      }
      node.run(.repeatForever(draw))
    }
    return node
  }

  private func buffer(
    for piece: Piece, using painter: Painter
  ) -> PortraitBuffer? {
    guard let key = piece.model else {
      return nil
    }
    if let cached = buffers[piece.id],
      cached.key == key {
      return cached.buffer
    }
    let result = PortraitBuffer(
      painter.queue.device
    )
    if let result {
      buffers[piece.id] = Target(
        key: key, buffer: result
      )
    }
    return result
  }
}

public extension BattlePlayer {
  /// How far a sprite's frame reaches
  /// above its foot, in points: where a
  /// marker over it can go.
  static var headroom: CGFloat {
    PortraitBuffer.side
      * (1 - PortraitBuffer.rise)
  }

  /// World-space binding for one figure.
  struct Piece {
    let id: Int
    let place: Point
    let enemy: Bool
    let model: String?
    let foot: CGPoint
    let facing: Point?
    let down: Bool

    /// Pair an instance with its foot in
    /// both rule and scene coordinates,
    /// and the way the rules say it
    /// faces.
    public init(
      id: Int,
      place: Point,
      enemy: Bool,
      model: String?,
      foot: CGPoint,
      facing: Point? = nil,
      down: Bool = false
    ) {
      self.id = id
      self.place = place
      self.enemy = enemy
      self.model = model
      self.foot = foot
      self.facing = facing
      self.down = down
    }
  }
}

@MainActor
private struct Tick {
  let piece: BattlePlayer.Piece
  let beats: [Beat]
  let buffer: PortraitBuffer?
  weak var body: SKNode?
  weak var base: SKNode?

  func draw(_ painter: Painter?) {
    guard let body, let root = body.parent,
      let base else { return }
    let now = CACurrentMediaTime()
    let pose = Pose(
      beats,
      unit: piece.id,
      foot: piece.place,
      enemy: piece.enemy,
      now: now,
      facing: piece.facing,
      down: piece.down
    )
    base.position = CGPoint(
      x: pose.offset.x, y: -pose.offset.y
    )
    let slant = CGFloat(0.5).squareRoot()
    let x = pose.offset.x
    let y = pose.offset.y
    root.position = CGPoint(
      x: (x + y) * slant,
      y: (x - y) * slant / 2
    )
    let level = piece.foot.y
      + root.position.y
    root.zPosition = 10_000 - level
    body.position = pose.bounce
    if let buffer, let painter {
      buffer.draw(pose, using: painter)
      let sprite = buffer.sprite
      body.isHidden = sprite.texture != nil
    } else if (beats.last?.end ?? 0) <= now {
      root.removeAllActions()
    }
  }
}
