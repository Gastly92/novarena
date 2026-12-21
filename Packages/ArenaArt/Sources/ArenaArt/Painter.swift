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
  let gerald: Gerald

  init(_ device: any MTLDevice) throws {
    gerald = try Gerald()
    guard let result =
      device.makeCommandQueue()
    else { throw Gerald.Problem.graphics }
    queue = result
    let library = try device
      .makeDefaultLibrary(bundle: .module)
    solid = try Pipeline(
      device,
      library,
      vertex: "knight",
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
    mesh = try Self.buffer(device)
    atlas = try Self.texture(device)
  }

  private static func buffer(
    _ device: any MTLDevice
  ) throws -> any MTLBuffer {
    let data = try Gerald.read("oak.bin")
    guard data.count == Gerald.meshSize
    else { throw Gerald.Problem.invalid }
    return try data.withUnsafeBytes { raw in
      let count = raw.loadUnaligned(
        as: UInt32.self
      )
      guard Int(count) == Gerald.vertices,
        let start = raw.baseAddress,
        let result = device.makeBuffer(
          bytes: start,
          length: raw.count,
          options: .storageModeShared
        )
      else { throw Gerald.Problem.invalid }
      return result
    }
  }

  private static func texture(
    _ device: any MTLDevice
  ) throws -> any MTLTexture {
    let data = try Gerald.read("paint.rgba")
    let spec = MTLTextureDescriptor
      .texture2DDescriptor(
        pixelFormat: .rgba8Unorm,
        width: 768,
        height: 384,
        mipmapped: false
      )
    spec.storageMode = .shared
    guard data.count == 768 * 384 * 4,
      let result = device.makeTexture(
        descriptor: spec
      )
    else { throw Gerald.Problem.invalid }
    try data.withUnsafeBytes { raw in
      guard let start = raw.baseAddress
      else { throw Gerald.Problem.invalid }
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
    let pose = gerald.sample(
      actor.frame, actor.clip
    )
    pose.withUnsafeBufferPointer {
      if let start = $0.baseAddress {
        encoder.setVertexBytes(
          start, length: 512, index: 1
        )
      }
    }
    send(actor.camera, encoder, index: 2)
    encoder.setFragmentTexture(
      atlas, index: 0
    )
    let offset = 4 + Gerald.vertices * 18
    encoder.drawIndexedPrimitives(
      type: .triangle,
      indexCount: (mesh.length - offset) / 2,
      indexType: .uint16,
      indexBuffer: mesh,
      indexBufferOffset: offset
    )
  }

  func trail(
    _ actor: Actor, _ encoder: Encoder
  ) {
    let rays = gerald.sigil(
      actor.frame, actor.clip
    )
    if !rays.isEmpty {
      encoder.setRenderPipelineState(
        light.state
      )
      encoder.setDepthStencilState(
        light.depth
      )
      send(actor.camera, encoder, index: 2)
      send(rays, encoder, index: 0)
      encoder.drawPrimitives(
        type: .triangleStrip,
        vertexStart: 0,
        vertexCount: 4
      )
    }
    let strip = actor.clip == .holyBlade
      ? gerald.ribbon(actor.frame)
      : gerald.flash(actor.frame, actor.clip)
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
