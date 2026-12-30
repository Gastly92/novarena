import Foundation

struct UnitPack: Sendable {
  struct Weapon: Decodable {
    let tip: SIMD3<Float>
    let grip: SIMD3<Float>
    let pommel: SIMD3<Float>
  }

  enum Move: String, Decodable {
    case swing, thrust, hilt, token

    var clip: Rig.Clip? {
      switch self {
      case .swing:
        .swing
      case .thrust:
        .thrust
      case .hilt:
        .hilt
      case .token:
        nil
      }
    }
  }

  struct Manifest: Decodable {
    let unit: String
    let rig: Int
    let vertices: Int
    let triangles: Int
    let skills: [String: Move]
    let paladin: Weapon?
    let spirit: Bool?
  }

  let folder: URL
  let info: Manifest
  let model: Rig
  let mesh: Data
  let atlas: Data

  var offset: Int {
    4 + info.vertices * 18
  }

  init(_ folder: URL) throws {
    self.folder = folder
    let file = folder.appending(
      path: "manifest.json"
    )
    let spec = try JSONDecoder().decode(
      Manifest.self,
      from: Data(contentsOf: file)
    )
    let prefix = spec.unit + "."
    guard spec.rig == 1,
      spec.unit == folder.lastPathComponent,
      spec.skills.keys.allSatisfy({
        $0.hasPrefix(prefix)
      })
    else { throw Rig.Problem.invalid }
    info = spec
    mesh = try Self.checkedMesh(folder, spec)
    let paint = try Data(
      contentsOf: folder.appending(
        path: "paint.rgba"
      ),
      options: .mappedIfSafe
    )
    guard paint.count == 768 * 384 * 4
    else { throw Rig.Problem.invalid }
    atlas = paint
    model = try Rig(folder, spec.paladin)
  }

  private static func checkedMesh(
    _ folder: URL, _ spec: Manifest
  ) throws -> Data {
    let data = try Data(
      contentsOf: folder.appending(
        path: "oak.bin"
      ),
      options: .mappedIfSafe
    )
    let count = spec.vertices
    guard (1...65_536).contains(count),
      spec.triangles > 0,
      spec.triangles <= data.count / 6
    else { throw Rig.Problem.invalid }
    let end = 4 + count * 18
    guard data.count ==
      end + spec.triangles * 6
    else { throw Rig.Problem.invalid }
    try data.withUnsafeBytes { raw in
      let total = raw.loadUnaligned(
        as: UInt32.self
      )
      guard Int(total) == count
      else { throw Rig.Problem.invalid }
      for index in 0..<count
      where raw[4 + index * 18 + 13] >= 8 {
        throw Rig.Problem.invalid
      }
      for index in 0..<(spec.triangles * 3) {
        let vertex = raw.loadUnaligned(
          fromByteOffset: end + index * 2,
          as: UInt16.self
        )
        guard Int(vertex) < count
        else { throw Rig.Problem.invalid }
      }
    }
    return data
  }
}
