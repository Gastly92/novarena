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
  "  Oswin's Tower Shield -150 (0)",
  "[121] Kestrel-9",
  "  Kestrel-9 moves to (1062, 556)",
  "  Kestrel-9: Arc Beam → Gerald",
  "  Gerald's Plate -66 (124)",
  "[125] Oswin",
  "  Oswin moves to (660, 452)",
  "[199] Gerald",
  "  Gerald moves to (792, 248)",
  "  Gerald: Lunge → Ashka",
  "  Ashka's Ember Hide -111 (119)",
  "  Gerald: Pommel Strike → Ashka",
  "  Ashka's Ember Hide -13 (106)",
  "[234] Kestrel-9",
  "  Kestrel-9: Arc Beam → Gerald",
  "  Gerald's Plate -67 (57)",
  "[262] Oswin",
  "  Oswin moves to (756, 397)",
  "  Oswin: Shield Bash → Ashka",
  "  Ashka's Ember Hide -65 (41)",
  "[289] Ashka",
  "  Ashka's Ember Hide regrows +15 (56)",
  "  Ashka: Fireball → Oswin",
  "  Oswin's Mail -110 (0)",
  "[331] Gerald",
  "  Gerald moves to (1003, 424)",
  "  Gerald: Lunge → Kestrel-9",
  "  Kestrel-9's Energy Shield -100 (0)",
  "  Gerald: Pommel Strike → Kestrel-9",
  "  Kestrel-9's Plating -13 (117)",
  "[343] Kestrel-9",
  "  Kestrel-9: Arc Beam → Gerald",
  "  Gerald's Plate -57 (0)",
  "  Gerald's Body -11 (49)",
  "[352] Oswin",
  "  Oswin moves to (921, 483)",
  "  Oswin: Shield Bash → Kestrel-9",
  "  Kestrel-9's Plating -66 (51)",
  "[439] Ashka",
  "  Ashka's Ember Hide regrows +15 (71)",
  "  Ashka moves to (877, 363)",
  "  Ashka: Claw → Oswin",
  "  Oswin's Body -60 (0)",
  "  Oswin is exposed",
  "[447] Oswin",
  "  Oswin: Shield Bash → Ashka",
  "  Ashka's Ember Hide -67 (4)",
  "[452] Kestrel-9",
  "  Kestrel-9: Piston Fist → Oswin",
  "  Oswin is knocked out",
  "[483] Gerald",
  "  Gerald: Lunge → Kestrel-9",
  "  Kestrel-9's Plating -51 (0)",
  "  Kestrel-9's Frame -34 (6)",
  "  Gerald: Pommel Strike → Kestrel-9",
  "  Kestrel-9's Frame -6 (0)",
  "  Kestrel-9 is exposed",
  "[541] Ashka",
  "  Ashka's Ember Hide regrows +15 (19)",
  "  Ashka moves to (901, 374)",
  "  Ashka: Claw → Gerald",
  "  Gerald's Body -49 (0)",
  "  Gerald is exposed",
  "[561] Kestrel-9",
  "  Kestrel-9: Piston Fist → Gerald",
  "  Gerald is knocked out",
  "The foes win",
]
