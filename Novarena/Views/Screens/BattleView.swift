import RuleSteward
import SwiftUI

/// A battle: the turn order on top, the
/// arena filling the middle (what just
/// happened under it), and the unit on
/// turn's turn below (the plan, Move and
/// End turn, its skills). The log, a
/// unit's card and the battle's info open
/// as sheets. Text from the rules isn't
/// translated yet, so it carries a
/// `data-` identifier.
struct BattleView: View {
  @State private var fight: Fight
  /// Whether the battle info sheet is up.
  @State private var showsInfo = false
  /// Whether the log is up.
  @State private var showsLog = false

  init(fight: Fight) {
    _fight = State(initialValue: fight)
  }

  var body: some View {
    VStack(spacing: 0) {
      header
      ArenaView(fight: fight)
        .sheet(
          isPresented: $fight.showsCard
        ) {
          NavigationStack {
            UnitCardView(
              fight: fight, id: fight.card
            )
          }
        }
      lines
      List {
        Section {
          Controls(fight: fight)
        }
      }
      .sheet(isPresented: $showsLog) {
        NavigationStack {
          LogView(fight: fight)
        }
      }
    }
    .background(
      Color(.systemGroupedBackground)
    )
    .navigationTitle("Battle")
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { tools }
    .sheet(isPresented: $showsInfo) {
      NavigationStack {
        BattleInfoView(battle: fight.battle)
      }
    }
  }

  /// The log, the card of the unit last
  /// picked (or on turn), and the battle's
  /// info.
  @ToolbarContentBuilder
  private var tools: some ToolbarContent {
    ToolbarItemGroup {
      Button(
        "Log",
        systemImage: "list.bullet.rectangle"
      ) {
        showsLog = true
      }
      Button(
        "Unit info",
        systemImage: "person.text.rectangle"
      ) {
        fight.openCard()
      }
      Button(
        "Battle info",
        systemImage: "info.circle"
      ) {
        showsInfo = true
      }
    }
  }

  /// The turn order, with the zones'
  /// toggle.
  private var header: some View {
    HStack(alignment: .bottom) {
      TurnRow(fight: fight)
      Toggle(
        "Zones",
        systemImage: "scope",
        isOn: $fight.showsZones
      )
      .toggleStyle(.button)
      .font(.caption)
    }
    .padding(.horizontal)
    .padding(.vertical, 8)
  }

  /// What the last tap showed, and what
  /// just happened, a line each (later,
  /// the animation's subtitle).
  private var lines: some View {
    VStack(spacing: 2) {
      if let note = fight.note {
        Text(note)
          .font(.caption)
          .fullWidth(.leading)
          .testID("note")
      }
      ForEach(
        Array(fight.subtitle.enumerated()),
        id: \.offset
      ) {
        Text(verbatim: $0.element)
          .font(.caption.monospaced())
          .foregroundStyle(.secondary)
          .fullWidth(.leading)
          .testID("data-subtitle")
      }
    }
    .padding(.horizontal)
    .padding(.top, 4)
  }
}

/// The unit on turn's turn, all in one
/// list: the planned skill, Move and End
/// turn side by side (with Move on, the
/// move's buttons), then its skills; or
/// the outcome once the battle is over.
private struct Controls: View {
  @Bindable var fight: Fight

  init(fight: Fight) {
    self.fight = fight
  }

  var body: some View {
    if let outcome = fight.outcome {
      Text(outcome)
        .font(.headline)
      Button("Fight again") {
        fight.restart()
      }
    } else if fight.isCommanding {
      CommandPanel(fight: fight)
    } else if fight.isFoesTurn,
      let foe = fight.actor {
      foeTurn(foe)
    } else if let actor = fight.actor {
      plan
      turn
      if fight.moving {
        MovePanel(fight: fight)
      }
      SkillList(fight: fight, actor: actor)
    }
  }

  /// Move, a toggle (checked while on),
  /// and End turn, in one row, or one
  /// over the other when a row won't fit
  /// (large text sizes).
  private var turn: some View {
    ViewThatFits(in: .horizontal) {
      HStack {
        move
        Spacer()
        end
      }
      VStack(alignment: .leading) {
        move
        end
      }
    }
    .buttonStyle(.borderless)
  }

  /// Turns Move on or off.
  private var move: some View {
    Button {
      fight.moving.toggle()
    } label: {
      Label(
        "Move",
        systemImage: fight.moving
          ? "checkmark.circle.fill"
          : "figure.walk"
      )
    }
    .testID("move")
  }

  /// Ends the turn.
  private var end: some View {
    Button("End turn") {
      fight.endTurn()
    }
  }

  /// A foe's turn, a step at a time: what
  /// the last step did, then buttons for
  /// the next step and to skip to the
  /// party's turn. The log lines come from
  /// the rules, so a `data-` identifier.
  private func foeTurn(
    _ foe: BattleUnit
  ) -> some View {
    Group {
      Text("\(foe.unit.name)'s turn")
        .font(.headline)
      ForEach(
        Array(fight.shown.enumerated()),
        id: \.offset
      ) {
        Text(verbatim: $0.element)
          .font(.caption.monospaced())
          .testID("data-step")
      }
      if let ask = fight.question {
        counter(ask.reactor, ask.spell)
      } else {
        Button("Next") {
          fight.advance()
        }
      }
      if !fight.isLastStep {
        Button("Skip to your turn") {
          fight.skip()
        }
      }
    }
  }

  /// Asks whether `reactor` counters the
  /// foe's `spell` (names from the rules,
  /// so a `data-` identifier), for its
  /// mana.
  @ViewBuilder
  private func counter(
    _ reactor: BattleUnit,
    _ spell: String
  ) -> some View {
    let name = reactor.unit.name
    Text(verbatim: "\(name) · \(spell)")
      .font(.headline)
      .testID("data-question")
    Text("""
      Counter it, for \
      \(Battle.counterCost) mana?
      """)
    Button("Counter") {
      fight.answer(true)
    }
    Button("Let it through") {
      fight.answer(false)
    }
  }

  /// The planned skill and its target:
  /// a button to use it (off while it
  /// doesn't reach), a line saying
  /// whether it reaches and, when it
  /// does, what it would do, then Back
  /// away (to the edge of its reach) and
  /// Cancel side by side. The target's
  /// layers are in its row below (from
  /// 0.0.33: its whole row here, under
  /// the reach, was too much at once).
  /// Names come from the rules, in a
  /// sentence to translate.
  @ViewBuilder
  private var plan: some View {
    if let aimed = fight.aimed,
      let title = fight.useTitle {
      Button(title) {
        fight.use()
      }
      .disabled(!fight.canUse)
      .testID("use-skill")
      outcome(aimed.target)
      HStack {
        Button("Back away") {
          fight.backAway()
        }
        .disabled(!fight.canBackAway)
        .testID("back-away")
        Spacer()
        Button("Cancel", role: .cancel) {
          fight.cancel()
        }
      }
      .buttonStyle(.borderless)
    }
  }

  /// Whether the plan reaches `target`
  /// and, if so (or if nothing says,
  /// e.g. out of sight), what it would
  /// do: on one line when it fits, else
  /// a line each.
  private func outcome(
    _ target: Int
  ) -> some View {
    ViewThatFits(in: .horizontal) {
      HStack { said(target) }
      VStack(
        alignment: .leading, spacing: 2
      ) {
        said(target)
      }
    }
    .font(.caption.bold())
  }

  /// What `outcome` says, a view each.
  @ViewBuilder
  private func said(
    _ target: Int
  ) -> some View {
    if let says = fight.reachSays {
      Text(says)
        .foregroundStyle(
          fight.canUse ? Color.green : .red
        )
        .testID("reach")
    }
    if fight.canUse
      || fight.reachSays == nil {
      effects(target)
    }
  }

  /// What the plan would do to `target`, a
  /// line each: a wall's from the rules,
  /// so a `data-` identifier.
  @ViewBuilder
  private func effects(
    _ target: Int
  ) -> some View {
    let lines = fight.preview(of: target)
    if fight.battle.wall(of: target) != nil {
      ForEach(lines, id: \.self) {
        Text(verbatim: $0)
          .testID("data-wall-preview")
      }
    } else {
      ForEach(lines, id: \.self) {
        Text($0)
          .foregroundStyle(.tint)
      }
    }
  }
}
