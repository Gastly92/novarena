@testable import ArenaArt
import RuleSteward
import XCTest

final class PackTests: XCTestCase {
  func testRoster() throws {
    var keys = Set<String>()
    let catalog = ArtCatalog.shared
    for unit in RuleSteward.Unit.all {
      let key = try XCTUnwrap(unit.contentID)
      XCTAssertTrue(
        keys.insert(key).inserted
      )
      var skills = Set<String>()
      for move in unit.abilities {
        let name = try XCTUnwrap(
          move.contentID
        )
        XCTAssertTrue(
          name.hasPrefix(key + ".")
        )
        XCTAssertTrue(
          skills.insert(name).inserted
        )
      }
      if catalog.keys.contains(key) {
        let pack = try XCTUnwrap(
          catalog.pack(key)
        )
        XCTAssertEqual(
          Set(pack.info.skills.keys), skills
        )
      }
    }
    XCTAssertTrue(
      catalog.keys.isSubset(of: keys)
    )
  }

  private func fixture(
    _ root: URL, _ name: String
  ) throws -> URL {
    let source = try XCTUnwrap(
      ArtCatalog.shared.pack("gerald")
    )
    let folder = root.appending(path: name)
    try FileManager.default.copyItem(
      at: source.folder, to: folder
    )
    return folder
  }

  func testNeighbors() throws {
    let files = FileManager.default
    let root = files.temporaryDirectory
      .appending(path: UUID().uuidString)
    try files.createDirectory(
      at: root,
      withIntermediateDirectories: true
    )
    defer { try? files.removeItem(at: root) }
    _ = try fixture(root, "gerald")
    let other = try fixture(root, "dummy")
    try changeModel(other)
    _ = try fixture(root, "wrong")
    let catalog = ArtCatalog(root)
    XCTAssertNil(catalog.pack("wrong"))
    XCTAssertNil(catalog.pack("absent"))
    XCTAssertNil(catalog.pack(nil))
    try compare(catalog)
    try damage(root, other)
  }

  private func compare(
    _ catalog: ArtCatalog
  ) throws {
    let second = try XCTUnwrap(
      catalog.pack("dummy")
    )
    XCTAssertEqual(second.offset, 58)
    XCTAssertEqual(second.atlas.first, 42)
    XCTAssertTrue(
      second.model.sigil(31, .hilt).isEmpty
    )
    XCTAssertEqual(
      catalog.clip(
        "dummy", skill: "dummy.a"
      ),
      .thrust
    )
    XCTAssertNil(
      catalog.clip("dummy", skill: "dummy.b")
    )
    let skill = "gerald.holy-blade"
    XCTAssertNil(
      catalog.clip("dummy", skill: skill)
    )
    XCTAssertEqual(
      catalog.clip("gerald", skill: skill),
      .swing
    )
  }

  private func changeModel(
    _ folder: URL
  ) throws {
    let spec = """
    {"unit":"dummy","rig":1,"vertices":3,
    "triangles":1,"skills":{
    "dummy.a":"thrust","dummy.b":"token"},
    "passives":{}}
    """
    try Data(spec.utf8).write(
      to: folder.appending(
        path: "manifest.json"
      )
    )
    var mesh = Data(count: 64)
    mesh[0] = 3
    mesh[60] = 1
    mesh[62] = 2
    try mesh.write(
      to: folder.appending(path: "oak.bin")
    )
    try Data(
      repeating: 42, count: 768 * 384 * 4
    ).write(
      to: folder.appending(
        path: "paint.rgba"
      )
    )
  }

  private func damage(
    _ root: URL, _ folder: URL
  ) throws {
    let path = folder.appending(
      path: "oak.bin"
    )
    var mesh = try Data(contentsOf: path)
    mesh[62] = 3
    try mesh.write(to: path)
    let catalog = ArtCatalog(root)
    XCTAssertNil(catalog.pack("dummy"))
    XCTAssertNotNil(catalog.pack("gerald"))
  }
}
