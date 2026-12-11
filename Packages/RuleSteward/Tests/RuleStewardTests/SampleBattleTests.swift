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
  "[121] Kestrel-9",
  "  Kestrel-9 moves to (1062, 556)",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -1004 (1556)",
  "[125] Oswin",
  "  Oswin moves to (660, 452)",
  "[199] Gerald",
  "  Gerald moves to (792, 248)",
  "  Gerald: Judgement Thrust → Ashka",
  "  Ashka's Ember Hide -1450 (2350)",
  "  Gerald: Hilt of Dawn → Ashka",
  "  Ashka's Ember Hide -446 (1904)",
  "[234] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -1015 (541)",
  "[262] Oswin",
  "  Oswin moves to (756, 397)",
  "  Oswin: Bulwark Rush → Ashka",
  "  Ashka's Ember Hide -1052 (852)",
  "[289] Ashka",
  "  Ashka's Ember Hide regrows +250 (1102)",
  "  Ashka: Brimstone Comet → Oswin",
  "  Oswin's Mail -1650 (0)",
  "[331] Gerald",
  "  Gerald moves to (1003, 424)",
  "  Gerald: Judgement Thrust → Kestrel-9",
  "  Kestrel-9's Energy Shield -1482 (18)",
  "  Gerald: Hilt of Dawn → Kestrel-9",
  "  Kestrel-9's Energy Shield -18 (0)",
  "[343] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -541 (0)",
  "  Gerald's Body -485 (325)",
  "[352] Oswin",
  "  Oswin moves to (921, 483)",
  "  Oswin: Bulwark Rush → Kestrel-9",
  "  Kestrel-9's Plating -1064 (886)",
  "[439] Ashka",
  "  Ashka's Ember Hide regrows +250 (1352)",
  "  Ashka moves to (877, 363)",
  "  Ashka: Hellclaw → Oswin",
  "  Oswin's Body -900 (0)",
  "  Oswin is exposed",
  "[447] Oswin",
  "  Oswin: Bulwark Rush → Ashka",
  "  Ashka's Ember Hide -1075 (277)",
  "[452] Kestrel-9",
  "  Kestrel-9: Hydraulic Ram → Oswin",
  "  Oswin is knocked out",
  "[483] Gerald",
  "  Gerald: Judgement Thrust → Kestrel-9",
  "  Kestrel-9's Plating -886 (0)",
  "  Kestrel-9's Frame -235 (365)",
  "  Gerald: Hilt of Dawn → Kestrel-9",
  "  Kestrel-9's Frame -365 (0)",
  "  Kestrel-9 is exposed",
  "[541] Ashka",
  "  Ashka's Ember Hide regrows +250 (527)",
  "  Ashka moves to (901, 374)",
  "  Ashka: Hellclaw → Gerald",
  "  Gerald's Body -325 (0)",
  "  Gerald is exposed",
  "[561] Kestrel-9",
  "  Kestrel-9: Hydraulic Ram → Gerald",
  "  Gerald is knocked out",
  "The foes win",
]
