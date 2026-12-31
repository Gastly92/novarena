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

  struct Resources {
    let key: String
    let painter: Painter
    let buffer: PortraitBuffer
  }

  private let catalog: ArtCatalog
  private var buffers: [Int: Resources]

  /// Allocate render targets on demand.
  public init(
    catalog: ArtCatalog = .shared
  ) {
    self.catalog = catalog
    buffers = [:]
  }
}

@MainActor
extension BattlePlayer {
  func resources(
    for piece: Piece
  ) -> Resources? {
    guard let key = piece.model else {
      buffers[piece.id] = nil
      return nil
    }
    if let cached = buffers[piece.id],
      cached.key == key {
      return cached
    }
    guard let pack = catalog.pack(key),
      let painter = catalog.painters
        .painter(for: pack),
      let buffer = PortraitBuffer(
        painter.queue.device
      )
    else { return nil }
    let pair = Resources(
      key: key,
      painter: painter,
      buffer: buffer
    )
    buffers[piece.id] = pair
    return pair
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
    let pair = resources(for: piece)
    let renderer = pair?.painter
    let buffer = pair?.buffer
    if let sprite = buffer?.sprite {
      sprite.removeFromParent()
      let anchor = SKNode()
      anchor.position = piece.foot
      node.addChild(anchor)
      anchor.addChild(sprite)
      sprite.alpha = body.alpha
    }
    for pop in motion.pops
    where pop.unit == piece.id {
      node.addChild(pop.node(at: CGPoint(
        x: piece.foot.x,
        y: piece.foot.y + piece.head
      )))
    }
    let beats = motion.tracks[piece.id] ?? []
    let flame = renderer?.spirit == nil
      ? nil : SpiritFX()
    if let flame {
      flame.root.position = piece.foot
      node.addChild(flame.root)
    }
    let update = Tick(
      piece: piece,
      beats: beats,
      flame: flame,
      pulse: motion.hearts[piece.id],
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
    /// How far above its foot a number
    /// over it starts (`Pop`).
    let head: CGFloat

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
      down: Bool = false,
      head: CGFloat = 0
    ) {
      self.id = id
      self.place = place
      self.enemy = enemy
      self.model = model
      self.foot = foot
      self.facing = facing
      self.down = down
      self.head = head
    }
  }
}

@MainActor
private struct Tick {
  let piece: BattlePlayer.Piece
  let beats: [Beat]
  let flame: SpiritFX?
  let pulse: Double?
  let buffer: PortraitBuffer?
  weak var body: SKNode?
  weak var base: SKNode?

  func draw(_ painter: Painter?) {
    guard let body, let root = body.parent,
      let base else {
      return
    }
    let now = CACurrentMediaTime()
    var pose = Pose(
      beats,
      unit: piece.id,
      foot: piece.place,
      enemy: piece.enemy,
      now: now,
      facing: piece.facing,
      down: piece.down
    )
    flame?.draw(
      &pose,
      beats: beats,
      heart: pulse,
      now: now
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
