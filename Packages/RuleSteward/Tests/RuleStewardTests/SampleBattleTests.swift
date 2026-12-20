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
  "  Oswin's Tower Shield -2139 (661)",
  "  Oswin is Burning (2 turns)",
  "[121] Kestrel-9",
  "  Kestrel-9 moves to (1062, 556)",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -985 (1715)",
  "  Gerald is Shocked (2 turns)",
  "[125] Oswin",
  "  Oswin moves to (660, 452)",
  "  Oswin suffers: Burning",
  "  Oswin's Tower Shield -208 (453)",
  "[199] Gerald",
  "  Gerald moves to (792, 248)",
  "  Gerald: Judgement Thrust → Ashka",
  "  Ashka's Ember Hide -1488 (3412)",
  "  Gerald: Hilt of Dawn → Ashka",
  "  Ashka's Ember Hide -465 (2947)",
  "[234] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -996 (719)",
  "  Gerald is Shocked (2 turns)",
  "[262] Oswin",
  "  Oswin moves to (756, 397)",
  "  Oswin: Bulwark Rush → Ashka",
  "  Ashka's Ember Hide -752 (2195)",
  "  Oswin suffers: Burning",
  "  Oswin's Tower Shield -211 (242)",
  "  Oswin is no longer Burning",
  "[289] Ashka",
  "  Ashka's Ember Hide regrows +250 (2445)",
  "  Ashka: Brimstone Comet → Gerald",
  "  Oswin guards Gerald",
  "  Oswin's Tower Shield -242 (0)",
  "  Oswin is Burning (2 turns)",
  "[343] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Oswin guards Gerald",
  "  Oswin's Mail -1007 (993)",
  "  Oswin is Shocked (2 turns)",
  "[352] Oswin",
  "  Oswin: Bulwark Rush → Ashka",
  "  Ashka's Ember Hide -760 (1685)",
  "  Oswin suffers: Burning",
  "  Oswin's Mail -142 (851)",
  "[364] Gerald",
  "  Gerald: Judgement Thrust → Ashka",
  "  Ashka's Ember Hide -1520 (165)",
  "  Gerald: Hilt of Dawn → Ashka",
  "  Ashka's Ember Hide -165 (0)",
  "  Ashka is knocked out",
  "[452] Kestrel-9",
  "  Kestrel-9 moves to (887, 356)",
  "  Kestrel-9: Hydraulic Ram → Gerald",
  "  Oswin guards Gerald",
  "  Oswin's Mail -851 (0)",
  "  Oswin's Body -109 (991)",
  "[457] Oswin",
  "  Oswin: Bulwark Rush → Kestrel-9",
  "  Kestrel-9's Energy Shield -768 (732)",
  "  Oswin suffers: Burning",
  "  Oswin's Body -180 (811)",
  "  Oswin is no longer Burning",
  "  Oswin is no longer Shocked",
  "[524] Gerald",
  "  Gerald: Holy Blade → Kestrel-9",
  "  Off Kestrel-9's front: +8%",
  "  Kestrel-9's Energy Shield -732 (0)",
  "  Gerald: Hilt of Dawn → Kestrel-9",
  "  Kestrel-9's Plating -485 (1265)",
  "  Gerald is no longer Shocked",
  "[562] Oswin",
  "  Oswin: Bulwark Rush → Kestrel-9",
  "  Kestrel-9's Plating -776 (489)",
  "[582] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Oswin guards Gerald",
  "  Oswin's Body -811 (0)",
  "  Oswin is exposed",
  "  Oswin is Shocked (2 turns)",
  "[630] Gerald",
  "  Gerald: Judgement Thrust → Kestrel-9",
  "  Kestrel-9's Plating -489 (0)",
  "  Kestrel-9's Frame -687 (713)",
  "  Gerald: Hilt of Dawn → Kestrel-9",
  "  Kestrel-9's Frame -490 (223)",
  "[646] Oswin",
  "  Oswin: Bulwark Rush → Kestrel-9",
  "  Kestrel-9's Frame -223 (0)",
  "  Kestrel-9 is knocked out",
  "The party wins",
]
