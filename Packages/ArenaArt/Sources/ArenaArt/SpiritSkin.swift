import MetalKit

/// Extra sleeve, knee and hand groups.
/// bake.py packs half matrices in Metal
/// column order, with controls at 102.
struct SpiritSkin {
  static let stride = 104 * 32
  let groups: any MTLBuffer
  let poses: [any MTLBuffer]

  @MainActor
  static func load(
    _ pack: UnitPack,
    on device: any MTLDevice
  ) throws -> Self? {
    guard pack.info.spirit == 1 else {
      return nil
    }
    let folder = pack.folder
    let ids = try Data(
      contentsOf: folder.appending(
        path: "groups.bin"
      )
    )
    guard ids.count == pack.info.vertices,
      ids.allSatisfy({ $0 < 102 })
    else { throw Rig.Problem.invalid }
    let buffers = try (0...6).map { index in
      let data = try Data(
        contentsOf: folder.appending(
          path: "pose\(index).bin"
        )
      )
      guard data.count ==
        stride * Rig.frames
      else { throw Rig.Problem.invalid }
      return try Painter.buffer(device, data)
    }
    return Self(
      groups: try Painter.buffer(
        device, ids
      ),
      poses: buffers
    )
  }

  func bind(
    _ actor: Actor, _ encoder: Encoder
  ) {
    encoder.setVertexBuffer(
      groups, offset: 0, index: 3
    )
    encoder.setVertexBuffer(
      poses[actor.clip.rawValue],
      offset: actor.frame * Self.stride,
      index: 1
    )
    var time = Float(actor.frame)
    encoder.setVertexBytes(
      &time, length: 4, index: 4
    )
  }
}
