import RuleSteward
import XCTest

/// The four sample units, played with the
/// plain stand-in choices to the end. The
/// whole log is pinned, so any rule change
/// shows up here, line by line, as a change
/// in how this fight plays out.
final class SampleBattleTests: XCTestCase {
  func testFourSampleUnits() {
    var battle = Battle(
      party: [.gerald, .oswin],
      foes: [.ashka, .kestrel]
    )
    battle.playPlainly()
    XCTAssertEqual(
      Fixtures.lines(battle), sampleLog
    )
  }
}

/// What the sample battle's log reads.
private let sampleLog = [
  "[95] Gerald",
  "  Gerald moves to (750, 200)",
  "[111] Ashka",
  "  Ashka moves to (867, 333)",
  "  Ashka: Fireball → Oswin",
  "  Oswin's Tower Shield -1500 (0)",
  "[121] Kestrel-9",
  "  Kestrel-9 moves to (1062, 556)",
  "  Kestrel-9: Arc Beam → Gerald",
  "  Gerald's Plate -669 (1231)",
  "[125] Oswin",
  "  Oswin moves to (660, 452)",
  "[199] Gerald",
  "  Gerald moves to (792, 248)",
  "  Gerald: Lunge → Ashka",
  "  Ashka's Ember Hide -1116 (1184)",
  "  Gerald: Pommel Strike → Ashka",
  "  Ashka's Ember Hide -133 (1051)",
  "[234] Kestrel-9",
  "  Kestrel-9: Arc Beam → Gerald",
  "  Gerald's Plate -676 (555)",
  "[262] Oswin",
  "  Oswin moves to (756, 397)",
  "  Oswin: Shield Bash → Ashka",
  "  Ashka's Ember Hide -658 (393)",
  "[289] Ashka",
  "  Ashka's Ember Hide regrows +150 (543)",
  "  Ashka: Fireball → Oswin",
  "  Oswin's Mail -1100 (0)",
  "[331] Gerald",
  "  Gerald moves to (1003, 424)",
  "  Gerald: Lunge → Kestrel-9",
  "  Kestrel-9's Energy Shield -1000 (0)",
  "  Gerald: Pommel Strike → Kestrel-9",
  "  Kestrel-9's Plating -136 (1164)",
  "[343] Kestrel-9",
  "  Kestrel-9: Arc Beam → Gerald",
  "  Gerald's Plate -555 (0)",
  "  Gerald's Body -129 (471)",
  "[352] Oswin",
  "  Oswin moves to (921, 483)",
  "  Oswin: Shield Bash → Kestrel-9",
  "  Kestrel-9's Plating -665 (499)",
  "[439] Ashka",
  "  Ashka's Ember Hide regrows +150 (693)",
  "  Ashka moves to (877, 363)",
  "  Ashka: Claw → Oswin",
  "  Oswin's Body -600 (0)",
  "  Oswin is exposed",
  "[447] Oswin",
  "  Oswin: Shield Bash → Kestrel-9",
  "  Kestrel-9's Plating -499 (0)",
  "  Kestrel-9's Frame -173 (227)",
  "[452] Kestrel-9",
  "  Kestrel-9: Piston Fist → Oswin",
  "  Oswin is knocked out",
  "[483] Gerald",
  "  Gerald moves to (979, 413)",
  "  Gerald: Sword Cut → Ashka",
  "  Ashka's Ember Hide -693 (0)",
  "  Ashka is exposed",
  "  Gerald: Pommel Strike → Ashka",
  "  Ashka is knocked out",
  "[561] Kestrel-9",
  """
    Kestrel-9's Energy Shield recharges \
  +400 (400)
  """,
  "  Kestrel-9 moves to (1051, 537)",
  "  Kestrel-9: Piston Fist → Gerald",
  "  Gerald's Body -471 (0)",
  "  Gerald is exposed",
  "[569] Gerald",
  "  Gerald: Sword Cut → Kestrel-9",
  "  Kestrel-9's Energy Shield -400 (0)",
  "  Gerald: Pommel Strike → Kestrel-9",
  "  Kestrel-9's Frame -139 (88)",
  "[654] Gerald",
  "  Gerald: Sword Cut → Kestrel-9",
  "  Kestrel-9's Frame -88 (0)",
  "  Kestrel-9 is exposed",
  "  Gerald: Pommel Strike → Kestrel-9",
  "  Kestrel-9 is knocked out",
  "The party wins",
]
