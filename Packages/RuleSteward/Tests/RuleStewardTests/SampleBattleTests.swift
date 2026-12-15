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
  "  Ashka: Brimstone Comet → Oswin",
  "  Oswin's Tower Shield -2250 (0)",
  "  Ashka turns to face Gerald",
  "[121] Kestrel-9",
  "  Kestrel-9 moves to (1062, 556)",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -1004 (1856)",
  "  Kestrel-9 turns to face Gerald",
  "[125] Oswin",
  "  Oswin moves to (660, 452)",
  "  Oswin turns to face Ashka",
  "[199] Gerald",
  "  Gerald moves to (792, 248)",
  "  Gerald: Judgement Thrust → Ashka",
  "  Ashka's Ember Hide -1450 (2750)",
  "  Gerald: Hilt of Dawn → Ashka",
  "  Ashka's Ember Hide -446 (2304)",
  "  Gerald turns to face Ashka",
  "[234] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -1015 (841)",
  "  Kestrel-9 turns to face Gerald",
  "[262] Oswin",
  "  Oswin moves to (756, 397)",
  "  Oswin: Bulwark Rush → Ashka",
  "  Ashka's Ember Hide -1052 (1252)",
  "  Oswin turns to face Ashka",
  "[289] Ashka",
  "  Ashka's Ember Hide regrows +250 (1502)",
  "  Ashka: Brimstone Comet → Oswin",
  "  Oswin's Mail -1650 (0)",
  "  Ashka turns to face Gerald",
  "[331] Gerald",
  "  Gerald: Judgement Thrust → Ashka",
  "  Ashka's Ember Hide -1482 (20)",
  "  Gerald: Hilt of Dawn → Ashka",
  "  Ashka's Ember Hide -20 (0)",
  "  Ashka is knocked out",
  "  Gerald turns to face Kestrel-9",
  "[343] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Oswin guards Gerald",
  "  Oswin's Body -900 (0)",
  "  Oswin is exposed",
  "  Kestrel-9 turns to face Oswin",
  "[352] Oswin",
  "  Oswin moves to (921, 483)",
  "  Oswin: Bulwark Rush → Kestrel-9",
  "  Kestrel-9's Energy Shield -1064 (436)",
  "  Oswin turns to face Kestrel-9",
  "[447] Oswin",
  "  Oswin: Bulwark Rush → Kestrel-9",
  "  Kestrel-9's Energy Shield -436 (0)",
  "[452] Kestrel-9",
  "  Kestrel-9: Hydraulic Ram → Oswin",
  "  Oswin is knocked out",
  "  Kestrel-9 turns to face Gerald",
  "[459] Gerald",
  "  Gerald moves to (967, 448)",
  "  Gerald: Judgement Thrust → Kestrel-9",
  "  Kestrel-9's Plating -1122 (828)",
  "  Gerald: Hilt of Dawn → Kestrel-9",
  "  Kestrel-9's Plating -460 (368)",
  "  Gerald turns to face Kestrel-9",
  "[561] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -841 (0)",
  "  Gerald's Body -206 (2104)",
  "  Kestrel-9 turns to face Gerald",
  "[609] Gerald",
  "  Gerald: Judgement Thrust → Kestrel-9",
  "  Kestrel-9's Plating -368 (0)",
  "  Kestrel-9's Frame -777 (623)",
  "  Gerald: Hilt of Dawn → Kestrel-9",
  "  Kestrel-9's Frame -470 (153)",
  "[670] Kestrel-9",
  "  Kestrel-9: Hydraulic Ram → Gerald",
  "  Gerald's Body -980 (1124)",
  "[737] Gerald",
  "  Gerald: Holy Blade → Kestrel-9",
  "  Kestrel-9's Frame -153 (0)",
  "  Kestrel-9 is knocked out",
  "The party wins",
]
