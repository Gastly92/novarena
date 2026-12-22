import Foundation
import simd

struct Rig {
  enum Clip: Int {
    case idle, trot, swing, recoil
    case thrust, hilt, down
  }

  enum Problem: Error {
    case invalid, graphics
  }

  static let frames = 132
  static let rate = 60
  static let stride = 516
  static let joints = 128
  let weapon: UnitPack.Weapon?
  let extras: [Clip: ExtraMotion]
  let poses: [Float]

  init(
    _ folder: URL, _ blade: UnitPack.Weapon?
  ) throws {
    weapon = blade
    func read(
      _ name: String
    ) throws -> Data {
      try Data(
        contentsOf: folder.appending(
          path: name + ".bin"
        )
      )
    }
    extras = try [
      .thrust: ExtraMotion(read("thrust")),
      .hilt: ExtraMotion(read("hilt")),
      .down: ExtraMotion(read("down")),
    ]
    let data = try read("motion")
    let size = Self.frames * Self.stride
    guard data.count == 16 + 4 * size else {
      throw Problem.invalid
    }
    let header =
      data.withUnsafeBytes { raw in
        (0..<4).map {
          Int(raw.loadUnaligned(
            fromByteOffset: $0 * 4,
            as: UInt32.self
          ))
        }
      }
    guard header == [
      1, Self.rate, Self.frames, Self.stride,
    ] else { throw Problem.invalid }
    poses = data.withUnsafeBytes { raw in
      (0..<size).map {
        raw.loadUnaligned(
          fromByteOffset: 16 + $0 * 4,
          as: Float.self
        )
      }
    }
    try Self.validate(
      poses, width: Self.stride
    )
  }

  func sample(
    _ frame: Int,
    _ clip: Clip
  ) -> ArraySlice<Float> {
    if let extra = extras[clip] {
      let offset = frame * ExtraMotion.width
      let end = offset + Self.joints
      return extra.values[offset..<end]
    }
    let base = frame * Self.stride
      + clip.rawValue * Self.joints
    return poses[base..<base + Self.joints]
  }

  func value(
    _ frame: Int,
    _ field: Int
  ) -> Float {
    poses[frame * Self.stride + 512 + field]
  }
}

extension Rig {
  /// Match Tools/unit.py on each frame.
  /// Trailing drive and clock values are
  /// scalars outside the joint matrices.
  static func validate(
    _ values: [Float], width: Int
  ) throws {
    guard width == stride
      || width == ExtraMotion.width,
      values.count == frames * width,
      values.allSatisfy(\.isFinite)
    else { throw Problem.invalid }
    for frame in 0..<frames {
      for joint in 0..<(width / 16) {
        let start = frame * width
          + joint * 16
        guard rigid(values, at: start)
        else { throw Problem.invalid }
      }
    }
  }

  private static func rigid(
    _ values: [Float], at start: Int
  ) -> Bool {
    guard values[start + 3] == 0,
      values[start + 7] == 0,
      values[start + 11] == 0,
      values[start + 15] == 1
    else { return false }
    func axis(_ offset: Int)
      -> SIMD3<Double> {
      let index = start + offset
      return SIMD3(
        Double(values[index]),
        Double(values[index + 1]),
        Double(values[index + 2])
      )
    }
    let x = axis(0)
    let y = axis(4)
    let z = axis(8)
    let limit = 1e-5
    for vector in [x, y, z]
    where abs(simd_length(vector) - 1)
      > limit {
      return false
    }
    return abs(simd_dot(x, y)) <= limit
      && abs(simd_dot(y, z)) <= limit
      && abs(simd_dot(z, x)) <= limit
      && simd_distance(simd_cross(x, y), z)
        <= limit
  }
}
