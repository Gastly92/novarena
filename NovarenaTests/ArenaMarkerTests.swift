@testable import ArenaArt
@testable import Novarena
import RuleSteward
import SpriteKit
import XCTest

/// The target's diamond in the arena
/// (0.0.54's notes, Dot's review).
@MainActor
final class ArenaMarkerTests: XCTestCase {
  /// Gerald targeted by an order: his
  /// diamond rides his moving root, over
  /// his sprite's frame, so it stays when
  /// his placeholder hides behind a
  /// loaded sprite.
  func testKnightKeepsDiamond() throws {
    let fight = Fight(stage: .commanding)
    fight.pick(.ward)
    fight.select(0)
    let drawing = fight.drawing
    XCTAssertEqual(
      drawing.tokens
        .filter(\.targeted).map(\.id),
      [0]
    )
    XCTAssertEqual(
      drawing.models[0], "gerald"
    )
    let scene = ArenaPaint.scene()
    ArenaPaint.paint(scene, ArenaPaint.Shown(
      drawing: drawing,
      centre: fight.centre,
      shift: 0,
      zoom: 1,
      window: BattleWindow(
        width: 400, above: 300, below: 300
      ),
      manual: false
    ))
    let mark = try XCTUnwrap(
      scene.childNode(
        withName: "//"
          + ArenaPaint.diamondName
      ) as? SKShapeNode
    )
    let root = try XCTUnwrap(mark.parent)
    let body = try XCTUnwrap(
      root.children.first
    )
    XCTAssertNotIdentical(body, mark)
    body.isHidden = true
    XCTAssertFalse(
      mark.inParentHierarchy(body)
    )
    XCTAssertFalse(root.isHidden)
    let foot = ArenaPaint.placed(
      fight.battle.units[0].place
    )
    let low = try XCTUnwrap(
      mark.path?.boundingBox.minY
    )
    XCTAssertGreaterThan(
      low, foot.y + BattlePlayer.headroom
    )
  }
}
