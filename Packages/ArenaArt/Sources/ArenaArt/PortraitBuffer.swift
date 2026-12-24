import MetalKit
import SpriteKit

/// One reusable pair of render targets
/// per figure. Poll the last submission
/// without blocking SpriteKit on the GPU.
@MainActor
final class PortraitBuffer {
  private static let pixels = 400
  private let color: any MTLTexture
  private let pass =
    MTLRenderPassDescriptor()
  private var pending:
    (any MTLCommandBuffer)?
  private var previous: Actor?
  private var foot = CGPoint.zero
  let sprite = SKSpriteNode()
  /// The sprite's frame, square, in
  /// points.
  nonisolated static let side = 160.0
  /// Where the foot is up the frame, 0
  /// to 1.
  nonisolated static let rise = 0.375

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
    sprite.size = CGSize(
      width: Self.side, height: Self.side
    )
    sprite.anchorPoint = CGPoint(
      x: 0.5, y: Self.rise
    )
  }

  func draw(
    _ pose: Pose, using painter: Painter
  ) {
    if let pending {
      if pending.status == .completed {
        sprite.texture = texture()
        sprite.position = foot
      } else if pending.status != .error {
        return
      }
      self.pending = nil
    }
    let actor = Actor(pose, painter.model)
    if let previous,
      previous.clip == actor.clip,
      previous.frame == actor.frame,
      previous.base == actor.base,
      previous.camera == actor.camera,
      previous.seal == actor.seal,
      sprite.texture != nil {
      return
    }
    guard let batch = painter.queue
      .makeCommandBuffer(),
      let encoder = batch
        .makeRenderCommandEncoder(
          descriptor: pass
        )
    else { return }
    painter.paint(actor, encoder)
    if pose.clip.strikes {
      painter.trail(actor, encoder)
    }
    encoder.endEncoding()
    foot = actor.base
    previous = actor
    pending = batch
    batch.commit()
  }

  private func texture() -> SKTexture? {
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
    return CGPoint(
      x: sin(heading) * step,
      y: cos(heading) * step / 2
    )
  }
}
