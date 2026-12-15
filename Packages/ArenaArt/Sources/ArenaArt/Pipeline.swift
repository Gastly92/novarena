import MetalKit

struct Pipeline {
  let state: any MTLRenderPipelineState
  let depth: any MTLDepthStencilState

  init(
    _ device: any MTLDevice,
    _ library: any MTLLibrary,
    glow: Bool
  ) throws {
    let pipeline =
      MTLRenderPipelineDescriptor()
    pipeline.vertexFunction =
      library.makeFunction(
        name: glow ? "trail" : "knight"
      )
    pipeline.fragmentFunction =
      library.makeFunction(
        name: glow ? "shine" : "ink"
      )
    pipeline.depthAttachmentPixelFormat =
      .depth32Float
    guard let color =
      pipeline.colorAttachments[0]
    else { throw Gerald.Problem.graphics }
    color.pixelFormat = .bgra8Unorm
    color.isBlendingEnabled = glow
    color.sourceRGBBlendFactor = .sourceAlpha
    color.destinationRGBBlendFactor =
      .oneMinusSourceAlpha
    color.sourceAlphaBlendFactor = .one
    color.destinationAlphaBlendFactor =
      .oneMinusSourceAlpha
    state = try device
      .makeRenderPipelineState(
        descriptor: pipeline
      )
    let test = MTLDepthStencilDescriptor()
    test.depthCompareFunction = .less
    test.isDepthWriteEnabled = !glow
    guard let result = device
      .makeDepthStencilState(
        descriptor: test
      )
    else { throw Gerald.Problem.graphics }
    depth = result
  }
}
