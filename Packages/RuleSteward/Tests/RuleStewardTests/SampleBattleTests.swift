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
  "  Oswin's Tower Shield -2314 (486)",
  "[121] Kestrel-9",
  "  Kestrel-9 moves to (1062, 556)",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -1069 (1791)",
  "[125] Oswin",
  "  Oswin moves to (660, 452)",
  "[199] Gerald",
  "  Gerald moves to (792, 248)",
  "  Gerald: Judgement Thrust → Ashka",
  "  Ashka's Ember Hide -1488 (3412)",
  "  Gerald: Hilt of Dawn → Ashka",
  "  Ashka's Ember Hide -465 (2947)",
  "[234] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Plate -1081 (710)",
  "[262] Oswin",
  "  Oswin moves to (756, 397)",
  "  Oswin: Bulwark Rush → Ashka",
  "  Ashka's Ember Hide -752 (2195)",
  "[289] Ashka",
  "  Ashka's Ember Hide regrows +250 (2445)",
  "  Ashka: Brimstone Comet → Gerald",
  "  Oswin guards Gerald",
  "  Oswin's Tower Shield -486 (0)",
  "[331] Gerald",
  "  Gerald: Judgement Thrust → Ashka",
  "  Ashka's Ember Hide -1520 (925)",
  "  Gerald: Hilt of Dawn → Ashka",
  "  Ashka's Ember Hide -475 (450)",
  "[343] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Oswin guards Gerald",
  "  Oswin's Mail -1092 (908)",
  "[352] Oswin",
  "  Oswin: Bulwark Rush → Ashka",
  "  Ashka's Ember Hide -450 (0)",
  "  Ashka is knocked out",
  "[436] Oswin",
  "  Oswin moves to (921, 483)",
  "  Oswin: Bulwark Rush → Kestrel-9",
  "  Kestrel-9's Energy Shield -768 (732)",
  "[452] Kestrel-9",
  "  Kestrel-9 moves to (914, 325)",
  "  Kestrel-9: Hydraulic Ram → Gerald",
  "  Gerald's Plate -710 (0)",
  "  Gerald's Body -250 (2060)",
  "[459] Gerald",
  "  Gerald: Holy Blade → Kestrel-9",
  "  Kestrel-9's Energy Shield -732 (0)",
  "  Gerald: Hilt of Dawn → Kestrel-9",
  "  Kestrel-9's Plating -480 (1270)",
  "[531] Oswin",
  "  Oswin: Bulwark Rush → Kestrel-9",
  "  Kestrel-9's Plating -776 (494)",
  "[544] Gerald",
  "  Gerald: Judgement Thrust → Kestrel-9",
  "  Kestrel-9's Plating -494 (0)",
  "  Kestrel-9's Frame -669 (731)",
  "  Gerald: Hilt of Dawn → Kestrel-9",
  "  Kestrel-9's Frame -485 (246)",
  "[584] Kestrel-9",
  "  Kestrel-9: Arc Lance → Gerald",
  "  Gerald's Body -1115 (945)",
  "[615] Oswin",
  "  Oswin: Bulwark Rush → Kestrel-9",
  "  Kestrel-9's Frame -246 (0)",
  "  Kestrel-9 is knocked out",
  "The party wins",
]
