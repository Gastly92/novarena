@testable import ArenaArt
import MetalKit
import RuleSteward
import SpriteKit
import XCTest

@MainActor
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

  private func pair() throws -> URL {
    let files = FileManager.default
    let root = files.temporaryDirectory
      .appending(path: UUID().uuidString)
    try files.createDirectory(
      at: root,
      withIntermediateDirectories: true
    )
    addTeardownBlock {
      try FileManager.default.removeItem(
        at: root
      )
    }
    _ = try fixture(root, "gerald")
    let other = try fixture(root, "dummy")
    try changeModel(other)
    return root
  }

  func testNeighbors() throws {
    let root = try pair()
    let other = root.appending(path: "dummy")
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
    try translate(folder)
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

  private func translate(
    _ folder: URL
  ) throws {
    // Translate the first joint of the
    // thrust on every frame.
    let file = folder.appending(
      path: "thrust.bin"
    )
    var data = try Data(contentsOf: file)
    for frame in 0..<Rig.frames {
      let index = 4 * (frame * 129 + 12)
      data.replaceSubrange(
        index..<(index + 4),
        with: [0, 0, 0, 63]
      )
    }
    try data.write(to: file)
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

extension PackTests {
  func testInvalidJoints() throws {
    let root = try pair()
    let other = root.appending(path: "dummy")
    for name in [
      "motion", "thrust", "hilt", "down",
    ] {
      let file = other.appending(
        path: name + ".bin"
      )
      let raw = try Data(contentsOf: file)
      let start = name == "motion" ? 16 : 0
      for field in [0, 3, 5, 10] {
        var data = raw
        let index = start + field * 4
        // Scale, break the affine row,
        // or reflect a unit axis.
        let value: Float = field == 0
          ? 2 : -1
        withUnsafeBytes(of: value) {
          data.replaceSubrange(
            index..<(index + 4), with: $0
          )
        }
        try data.write(to: file)
        let catalog = ArtCatalog(root)
        XCTAssertNil(
          catalog.pack("dummy"), name
        )
        XCTAssertNotNil(
          catalog.pack("gerald"), name
        )
      }
      try raw.write(to: file)
    }
  }

  private func duel() -> Battle {
    let base = RuleSteward.Unit.gerald
    let move = Ability(
      "Holy Blade",
      power: 1000,
      kind: .slash,
      discipline: .blades,
      contentID: "dummy.a"
    )
    let other = RuleSteward.Unit(
      base.name,
      kind: base.kind,
      stats: Stats(speed: 150),
      layers: base.layers,
      abilities: [move],
      contentID: "dummy",
      size: base.size,
      pools: base.pools
    )
    return Battle(
      party: [other],
      foes: [base],
      places: [
        Point(x: 500, y: 400),
        Point(x: 575, y: 400),
      ]
    )
  }

  func testMixedBattle() throws {
    let catalog = try ArtCatalog(pair())
    let old = duel()
    XCTAssertEqual(old.next, 0)
    let keys = BattleMotion.models(
      old, catalog: catalog
    )
    XCTAssertEqual(
      keys, [0: "dummy", 1: "gerald"]
    )
    var battle = old
    try battle.use(0, on: 1, reacting: true)
    var motion = BattleMotion()
    motion.perform(
      Action(0, on: 1),
      from: old,
      to: battle,
      catalog: catalog
    )
    XCTAssertEqual(
      motion.tracks[0]?.first?.clip, .thrust
    )
    XCTAssertEqual(
      motion.tracks[1]?.first?.clip, .recoil
    )
    let pack = try XCTUnwrap(
      catalog.pack(keys[0])
    )
    XCTAssertEqual(
      pack.model.sample(31, .thrust)
        .dropFirst(12).first,
      0.5
    )
    try render(keys, catalog, motion)
  }
}

extension PackTests {
  private func render(
    _ keys: [Int: String],
    _ catalog: ArtCatalog,
    _ motion: BattleMotion
  ) throws {
    let player = BattlePlayer(
      catalog: catalog
    )
    func bind(
      _ id: Int, _ key: String?
    ) throws -> BattlePlayer.Resources {
      let piece = BattlePlayer.Piece(
        id: id,
        place: Point(x: 500, y: 400),
        enemy: id == 1,
        model: key,
        foot: .zero
      )
      let node = player.attach(
        piece,
        body: SKNode(),
        base: SKNode(),
        motion: motion
      )
      let pair = try XCTUnwrap(
        player.resources(for: piece)
      )
      XCTAssertIdentical(
        pair.buffer.sprite.parent?.parent,
        node
      )
      return pair
    }
    let first = try bind(0, keys[0])
    let second = try bind(1, keys[1])
    checkPainters(first, second)
    try checkReuse(
      first, second, bind: bind
    )
  }

  private func checkReuse(
    _ first: BattlePlayer.Resources,
    _ second: BattlePlayer.Resources,
    bind: (Int, String?) throws
      -> BattlePlayer.Resources
  ) throws {
    let twin = try bind(2, first.key)
    XCTAssertIdentical(
      first.painter.mesh, twin.painter.mesh
    )
    XCTAssertNotIdentical(
      first.buffer, twin.buffer
    )
    let reused = try bind(0, second.key)
    XCTAssertNotIdentical(
      first.buffer, reused.buffer
    )
    XCTAssertNotIdentical(
      second.buffer, reused.buffer
    )
    XCTAssertIdentical(
      reused.painter.mesh,
      second.painter.mesh
    )
  }

  private func checkPainters(
    _ first: BattlePlayer.Resources,
    _ second: BattlePlayer.Resources
  ) {
    let left = first.painter
    let right = second.painter
    XCTAssertNotIdentical(
      first.buffer, second.buffer
    )
    XCTAssertNotIdentical(
      left.mesh, right.mesh
    )
    XCTAssertNotIdentical(
      left.atlas, right.atlas
    )
    XCTAssertEqual(left.mesh.length, 64)
    XCTAssertNotEqual(right.mesh.length, 64)
    let clip = Rig.Clip.thrust
    XCTAssertNotEqual(
      left.model.sample(31, clip),
      right.model.sample(31, clip)
    )
  }
}
