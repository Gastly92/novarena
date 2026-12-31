import MetalKit

typealias Encoder =
  any MTLRenderCommandEncoder

@MainActor
struct Painter {
  let queue: any MTLCommandQueue
  let mesh: any MTLBuffer
  let atlas: any MTLTexture
  let solid: Pipeline
  let glow: Pipeline
  let light: Pipeline
  let model: Rig
  let offset: Int
  let spirit: SpiritSkin?

  init(
    _ device: any MTLDevice, _ pack: UnitPack
  ) throws {
    model = pack.model
    spirit = try SpiritSkin.load(
      pack, on: device
    )
    offset = pack.offset
    guard let result =
      device.makeCommandQueue()
    else { throw Rig.Problem.graphics }
    queue = result
    let library = try device
      .makeDefaultLibrary(bundle: .module)
    solid = try Pipeline(
      device,
      library,
      vertex: spirit == nil
        ? "knight" : "spirit",
      fragment: "ink",
      glow: false
    )
    glow = try Pipeline(
      device,
      library,
      vertex: "trail",
      fragment: "shine",
      glow: true
    )
    light = try Pipeline(
      device,
      library,
      vertex: "sigil",
      fragment: "radiance",
      glow: true
    )
    mesh = try Self.buffer(device, pack.mesh)
    atlas = try Self.texture(
      device, pack.atlas
    )
  }

  static func buffer(
    _ device: any MTLDevice, _ data: Data
  ) throws -> any MTLBuffer {
    try data.withUnsafeBytes { raw in
      guard let start = raw.baseAddress,
        let result = device.makeBuffer(
          bytes: start,
          length: raw.count,
          options: .storageModeShared
        )
      else { throw Rig.Problem.invalid }
      return result
    }
  }

  private static func texture(
    _ device: any MTLDevice, _ data: Data
  ) throws -> any MTLTexture {
    let spec = MTLTextureDescriptor
      .texture2DDescriptor(
        pixelFormat: .rgba8Unorm,
        width: 768,
        height: 384,
        mipmapped: false
      )
    spec.storageMode = .shared
    guard let result = device.makeTexture(
      descriptor: spec
    )
    else { throw Rig.Problem.invalid }
    try data.withUnsafeBytes { raw in
      guard let start = raw.baseAddress
      else { throw Rig.Problem.invalid }
      result.replace(
        region: MTLRegionMake2D(
          0, 0, 768, 384
        ),
        mipmapLevel: 0,
        withBytes: start,
        bytesPerRow: 768 * 4
      )
    }
    return result
  }

  func draw(
    _ view: MTKView,
    actors: [Actor]
  ) {
    guard let pass =
      view.currentRenderPassDescriptor,
      let image = view.currentDrawable,
      let batch = queue.makeCommandBuffer(),
      let encoder = batch
        .makeRenderCommandEncoder(
          descriptor: pass
        )
    else { return }
    for actor in actors {
      paint(actor, encoder)
    }
    for actor in actors
    where actor.clip.strikes {
      trail(actor, encoder)
      let rays = model.sigil(
        actor.frame, actor.clip
      )
      illuminate(actor, rays, encoder)
    }
    encoder.endEncoding()
    batch.present(image)
    batch.commit()
  }

  func paint(
    _ actor: Actor, _ encoder: Encoder
  ) {
    encoder.setRenderPipelineState(
      solid.state
    )
    encoder.setDepthStencilState(solid.depth)
    encoder.setVertexBuffer(
      mesh, offset: 4, index: 0
    )
    if let spirit {
      spirit.bind(actor, encoder)
    } else {
      let pose = model.sample(
        actor.frame, actor.clip
      )
      pose.withUnsafeBufferPointer {
        if let start = $0.baseAddress {
          encoder.setVertexBytes(
            start, length: 512, index: 1
          )
        }
      }
    }
    send(actor.camera, encoder, index: 2)
    encoder.setFragmentTexture(
      atlas, index: 0
    )
    encoder.drawIndexedPrimitives(
      type: .triangle,
      indexCount: (mesh.length - offset) / 2,
      indexType: .uint16,
      indexBuffer: mesh,
      indexBufferOffset: offset
    )
  }

  func illuminate(
    _ actor: Actor,
    _ rays: [SIMD4<Float>],
    _ encoder: Encoder
  ) {
    if !rays.isEmpty {
      encoder.setRenderPipelineState(
        light.state
      )
      encoder.setDepthStencilState(
        light.depth
      )
      send(actor.seal, encoder, index: 2)
      send(rays, encoder, index: 0)
      encoder.drawPrimitives(
        type: .triangleStrip,
        vertexStart: 0,
        vertexCount: 4
      )
    }
  }

  func trail(
    _ actor: Actor, _ encoder: Encoder
  ) {
    let strip = actor.clip == .swing
      ? model.ribbon(actor.frame)
      : model.flash(actor.frame, actor.clip)
    guard strip.count >= 6 else {
      return
    }
    encoder.setRenderPipelineState(
      glow.state
    )
    encoder.setDepthStencilState(glow.depth)
    send(actor.camera, encoder, index: 2)
    send(strip, encoder, index: 0)
    encoder.drawPrimitives(
      type: .triangleStrip,
      vertexStart: 0,
      vertexCount: strip.count / 2
    )
  }

  private func send(
    _ data: [SIMD4<Float>],
    _ encoder: Encoder,
    index: Int
  ) {
    data.withUnsafeBytes {
      if let start = $0.baseAddress {
        encoder.setVertexBytes(
          start,
          length: $0.count,
          index: index
        )
      }
    }
  }
}

/// Share GPU resources across arenas only
/// when they use the same asset catalog.
@MainActor
final class Painters {
  private var cache = [String: Painter]()

  nonisolated init() {
    // A catalog can load off the main
    // actor. Only drawing needs Metal.
  }

  func painter(
    for pack: UnitPack
  ) -> Painter? {
    let key = pack.info.unit
    if let cached = cache[key] {
      return cached
    }
    guard let device =
      MTLCreateSystemDefaultDevice()
    else { return nil }
    let result = try? Painter(device, pack)
    cache[key] = result
    return result
  }
}
