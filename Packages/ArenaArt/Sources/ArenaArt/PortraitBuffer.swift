import MetalKit
import SpriteKit

/// Reuse the body and light targets.
/// Poll the last submission
/// without blocking SpriteKit on the GPU.
@MainActor
final class PortraitBuffer {
  private let body: RenderTarget
  private var light: RenderTarget?
  private let device: any MTLDevice
  private var pending:
    (any MTLCommandBuffer)?
  private var previous: Actor?
  private var lit = false
  let sprite = SKSpriteNode()
  private let burst = SKSpriteNode()
  nonisolated static let side = 160.0
  nonisolated static let lightSide = 320.0
  nonisolated static let rise = 0.375

  init?(_ device: any MTLDevice) {
    guard let target = RenderTarget(device)
    else { return nil }
    self.device = device
    body = target
    sprite.size = CGSize(
      width: Self.side, height: Self.side
    )
    sprite.anchorPoint = CGPoint(
      x: 0.5, y: Self.rise
    )
    burst.size = CGSize(
      width: Self.lightSide,
      height: Self.lightSide
    )
    burst.anchorPoint = sprite.anchorPoint
    // Above all units, below damage.
    burst.isHidden = true
    burst.zPosition = 10_000
    sprite.addChild(burst)
  }

  /// Both passes use one command buffer.
  /// Swap them together on completion.
  private func present() -> Bool {
    guard let pending else {
      return true
    }
    if pending.status == .completed,
      let previous {
      sprite.texture = body.texture()
      sprite.position = previous.base
      burst.texture = lit
        ? light?.texture() : nil
      burst.isHidden = burst.texture == nil
      burst.position = CGPoint(
        x: previous.lightBase.x
          - previous.base.x,
        y: previous.lightBase.y
          - previous.base.y
      )
    } else if pending.status != .error {
      return false
    }
    self.pending = nil
    return true
  }

  func draw(
    _ pose: Pose, using painter: Painter
  ) {
    guard present() else {
      return
    }
    let actor = Actor(pose, painter.model)
    if let previous,
      previous.clip == actor.clip,
      previous.frame == actor.frame,
      previous.base == actor.base,
      previous.camera == actor.camera,
      previous.lightBase == actor.lightBase,
      sprite.texture != nil {
      return
    }
    guard let batch = painter.queue
      .makeCommandBuffer(),
      let encoder = batch
        .makeRenderCommandEncoder(
          descriptor: body.pass
        )
    else { return }
    painter.paint(actor, encoder)
    if pose.clip.strikes {
      painter.trail(actor, encoder)
    }
    encoder.endEncoding()
    lit = illuminate(actor, painter, batch)
    previous = actor
    pending = batch
    batch.commit()
  }

  private func illuminate(
    _ actor: Actor,
    _ painter: Painter,
    _ batch: any MTLCommandBuffer
  ) -> Bool {
    let rays = painter.model.sigil(
      actor.frame, actor.clip
    )
    guard !rays.isEmpty else {
      return false
    }
    if light == nil {
      light = RenderTarget(device)
    }
    guard let light, let encoder =
      batch.makeRenderCommandEncoder(
        descriptor: light.pass
      )
    else { return false }
    painter.illuminate(actor, rays, encoder)
    encoder.endEncoding()
    return true
  }
}

@MainActor
private final class RenderTarget {
  private static let pixels = 400
  private let color: any MTLTexture
  let pass =
    MTLRenderPassDescriptor()

  init?(_ device: any MTLDevice) {
    let spec = MTLTextureDescriptor
      .texture2DDescriptor(
        pixelFormat: .bgra8Unorm,
        width: Self.pixels,
        height: Self.pixels,
        mipmapped: false
      )
    spec.usage = .renderTarget
    spec.storageMode = .shared
    guard let rgba = device.makeTexture(
      descriptor: spec
    ) else { return nil }
    color = rgba
    guard let target =
      pass.colorAttachments[0]
    else { return nil }
    target.texture = rgba
    target.loadAction = .clear
    target.storeAction = .store
    target.clearColor = MTLClearColorMake(
      0, 0, 0, 0
    )
    spec.pixelFormat = .depth32Float
    spec.storageMode = .private
    guard let depth = device.makeTexture(
      descriptor: spec
    ) else { return nil }
    pass.depthAttachment.texture = depth
    pass.depthAttachment.loadAction = .clear
    pass.depthAttachment.storeAction =
      .dontCare
    pass.depthAttachment.clearDepth = 1
  }

  func texture() -> SKTexture? {
    let edge = Self.pixels
    let row = edge * 4
    var bytes = Data(count: row * edge)
    bytes.withUnsafeMutableBytes { raw in
      if let start = raw.baseAddress {
        color.getBytes(
          start,
          bytesPerRow: row,
          from: MTLRegionMake2D(
            0, 0, edge, edge
          ),
          mipmapLevel: 0
        )
      }
    }
    let alpha = CGImageAlphaInfo
      .premultipliedFirst
    let flags = CGBitmapInfo
      .byteOrder32Little
      .union(CGBitmapInfo(
        rawValue: alpha.rawValue
      ))
    guard let source = CGDataProvider(
      data: bytes as CFData
    ), let image = CGImage(
      width: edge,
      height: edge,
      bitsPerComponent: 8,
      bitsPerPixel: 32,
      bytesPerRow: row,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: flags,
      provider: source,
      decode: nil,
      shouldInterpolate: true,
      intent: .defaultIntent
    ) else { return nil }
    return SKTexture(cgImage: image)
  }
}

extension Pose {
  func drive(_ model: Rig) -> CGPoint {
    let step: Double
    switch clip {
    case .swing, .thrust, .hilt:
      // The authored step stays intact.
      // Scale only the extra gap by this
      // clip's progress toward contact.
      let drive = model.drive(frame, clip)
      let impact = model.drive(
        Rig.impact, clip
      )
      let progress = impact > 0
        ? min(1, max(0, drive / impact)) : 0
      step = Double(drive) * 50 / 3.3
        + Double(progress) * extensionLength
    case .recoil:
      step = -Double(model.value(frame, 1))
        * 50 / 3.3
    case .idle, .trot, .down:
      return .zero
    }
    let angle = clip == .recoil
      ? source ?? heading : heading
    return CGPoint(
      x: sin(angle) * step,
      y: cos(angle) * step / 2
    )
  }
}
