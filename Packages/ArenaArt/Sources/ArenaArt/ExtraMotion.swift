import Foundation

extension Gerald {
  /// Eight joint matrices and a drive
  /// distance per frame, at 60 Hz.
  struct ExtraMotion {
    static let width = Gerald.joints + 1
    let values: [Float]

    init(_ file: String) throws {
      let data = try Gerald.read(file)
      let count = Gerald.frames * Self.width
      guard data.count == count * 4 else {
        throw Problem.invalid
      }
      values = data.withUnsafeBytes { raw in
        (0..<count).map {
          raw.loadUnaligned(
            fromByteOffset: $0 * 4,
            as: Float.self
          )
        }
      }
    }
  }

  func drive(
    _ frame: Int, _ clip: Clip
  ) -> Float {
    if let extra = extras[clip] {
      let end = (frame + 1)
        * ExtraMotion.width
      return extra.values[end - 1]
    }
    return value(frame, 0)
  }
}

extension Gerald.Clip {
  static let bindings: [String: Self] = [
    "gerald.holy-blade": .holyBlade,
    "gerald.judgement-thrust": .thrust,
    "gerald.hilt-of-dawn": .hilt,
  ]

  var strikes: Bool {
    self == .holyBlade || self == .thrust
      || self == .hilt
  }

  var speed: Double {
    switch self {
    case .hilt:
      2.5
    case .thrust:
      1.25
    default:
      1
    }
  }
}
