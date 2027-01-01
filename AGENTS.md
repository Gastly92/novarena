# AGENTS.md

Shared instructions for every agent in
this repo; `CLAUDE.md` imports them for
Claude. Use your session's equivalents
for Claude-specific tools and hooks.

For any pull request work, follow
[REVIEWING.md](REVIEWING.md):
@REVIEWING.md
When authoring a pull request, follow
[WORKFLOW.md](WORKFLOW.md):
@WORKFLOW.md
For local time and notifications, follow
[PREFERENCES.md](PREFERENCES.md):
@PREFERENCES.md
For decisions and session handoffs, follow
[CONTINUITY.md](CONTINUITY.md):
@CONTINUITY.md
All four are identical copies of the
masters in `Gastly92/agent-city`. Change
them there first, then copy every master
to every repo.

Use your agent's default branch prefix
and target main. Push to your own branch.
CI can push snapshots to PR branches,
so fetch the head before pushing.

If the session hook is unavailable, get
the shared scripts and the pinned
checkers with:

```sh
bash .github/setup-ci.sh
export PATH="$HOME/.cache/app-venv/bin:$PATH"
```

Novarena: a SwiftUI iPhone app, set up for
developing entirely from an iPhone with
Claude Code and the GitHub app, never a
desktop or Mac. Everything that needs a
Mac (building, testing, signing,
uploading) runs in CI.

## This app
- What it is: an endless, turn-based
  tactics game with roguelike runs. An
  interdimensional entity pulls hand-made,
  named heroes from every era of fantasy
  into its pocket world to fight
  gladiator-style against random teams,
  with no dice mid-battle. Design notes:
  `brainstorm-2.md` (current),
  `brainstorm-3.md` (ideas beyond the
  battle, from iterating) and
  `brainstorm.md` (the earlier ship idea).
  The roadmap is at the end of
  `brainstorm-2.md`, which is left as
  written.
- Now: iterating on the battle until it's
  good, then building the game from there
  (`ITERATION.md`: how it works, each
  build and how it felt, decisions, and
  the next pull requests). One pull
  request at a time. Through the plan
  to 0.1.0 there (owner's call, after
  0.0.91), one follows the last as it
  merges, and TestFlight and feedback
  wait for the owner to ask; otherwise,
  after one that changes the game
  merges, send it to TestFlight and ask
  how it felt, and let that choose the
  next. Record decisions and feedback
  in `ITERATION.md`.
- For animation work start with the
  [unit guide][art-guide] and run its
  round-trip tests before changing art.
- [Artwork plan](ARTWORK.md): studies
  can run alongside battle iteration.
- The name: nova (a new star) and arena
  (Latin for sand, the fighting floor).
  Written as one word, never with a
  capital A in the middle (it reads as
  "Nov").
- Bundle ID `com.gastly92.novarena`.
- Repo `gastly92/novarena` (first
  created as `ios-game-01`).

[art-guide]: Packages/ArenaArt/README.md

## The rules (Packages/RuleSteward)
- The game's rules, carried out, with no
  UI: units, the timeline, damage,
  shields, resources and a battle played
  turn by turn. The design is in
  `brainstorm-2.md`. The app imports it
  (`project.yml`); `Models/Fight.swift`
  runs a battle for the screen, so view
  code never decides a rule.
- Text from the rules (unit and ability
  names, the log) isn't translated yet:
  views show it with `Text(verbatim:)`
  and a `data-` identifier, which
  `LocalizationTests` lets through. When
  the rules get translations, drop the
  prefix there.
- Words: a **unit** is any character in a
  fight, either side (not all fight); the
  player's group is the **party**. Not
  hero, fighter, clan or roster. Foundation
  has its own `Unit` (measurements), so a
  module importing both says `typealias
  Unit = RuleSteward.Unit` once (see
  `Tests/RuleStewardTests/Fixtures.swift`).
- No dice, ever: whole numbers only,
  rounded down; no random numbers, clock
  or floating point. The same choices
  always give the same battle.
- Tests: `.github/rules/rules-tests.sh`
  runs them on Linux in Docker (Swift
  pinned in `docker/swift/Dockerfile`,
  outside `.github`, where Dependabot
  can't open PRs but for actions),
  all but `BalanceTests`, and fails
  unless they run every line and region
  of `Sources/`. CI's `Rule tests` job
  runs the same script, so run it before
  pushing rules changes. For quicker
  loops, a Linux Swift toolchain from
  swift.org runs `swift test` in the
  package directly.
- Balance: `BalanceTests` plays every
  team of one to three of `Unit.all`
  against every other, both ways round,
  with plain choices and no commander,
  in the open arena, among the pillars,
  in the fen and on the ramparts, and
  fails unless each unit
  wins 33-66% one on one and 40-60% in
  teams. `.github/rules/balance.sh
  [arena]` runs them in an optimised
  build (a debug one takes several
  times as long). Not in CI while the
  battle system changes (owner's call,
  from 0.0.32: slow, and win rates
  mean little yet); run it by hand
  when tuning, and bring the check
  back once the system settles. To see
  the numbers while tuning, run
  `.github/rules/simulate.sh`
  (`Simulator`, `SimulateTests`):
  settings `SIMULATE_SIZES`,
  `SIMULATE_UNITS`,
  `SIMULATE_COMMANDER`, `SIMULATE_MATRIX`
  (who beats whom one on one) and
  `SIMULATE_PARTY_MIND` /
  `SIMULATE_FOES_MIND` (`tactical` for
  the tactical AI) and `SIMULATE_ARENA`
  (`pillars`, `fen`, `ramparts`) are in
  the script.
  Teams of three take a couple of
  minutes. Record the numbers a change
  gave in `ITERATION.md`.
- `SampleBattleTests` pins the whole log
  of the four sample units' battle. A rule
  change that changes that fight changes
  the log: check the new lines read right
  (turn ticks, damage by the formula),
  then update them in the same PR, so the
  diff shows what the change did.

## Building
- This container is Linux: nothing
  Swift/Xcode builds locally. CI is the
  compiler.
- CI is shared. `ios-build.yml` and
  `record-snapshots.yml` call the template's
  `app-ci.yml`, `testflight.yml` its
  `app-upload.yml`, `pages.yml` its
  `app-pages.yml` and `snapshot-status.yml`
  its `app-status.yml`, all pinned to one
  release of `Gastly92/ios-template`, and run
  its scripts at that release from `.ci`. The
  pin is whatever `ios-build.yml` says
  (`app-ci.yml@v...`): read it there, as a
  version written in a doc goes stale. A CI
  or script fix is made in the template and
  reaches here as a Dependabot PR moving
  every pin to the new release: check its CI
  and the release notes; the maintainer
  merges.
- How that CI works is the template's to
  explain, at the release pinned, not this
  file's: the jobs and test sessions, what a
  docs-only PR or push skips, when a run
  reuses an earlier one, which stalls get a
  second try, how images are recorded and
  what holds a merge. Read its `AGENTS.md`
  ("Building") and `docs/` at that release,
  `docs/CI-REUSE.md` above all. After running
  `.github/setup-ci.sh`:

  ```sh
  git -C .ci show HEAD:AGENTS.md
  git -C .ci show HEAD:docs/CI-REUSE.md
  ```

  or open the tag on GitHub. A green check
  alone doesn't say a build was tested: read
  the run's summary, and report reuse as
  WORKFLOW.md says.
- This app's settings: the shared workflows'
  inputs are off here (turn on
  `compiled-strings` in both callers once the
  app gets translated), so one Mac runs every
  session. The rules' job (`Rule tests`)
  stays in `ios-build.yml`, with its scripts
  in `.github/rules/`. `CI Gate` (`gate.sh`,
  a job of `ios-build.yml` itself) is the
  single pass/fail check for a PR and needs
  the shared jobs (`Checks`) and
  `Rule tests`; a job added there goes in the
  gate's `needs`. The `main` ruleset requires
  `CI Gate` and `Snapshots`, so keep both
  names.
- Tests: `NovarenaTests/` (unit tests for
  logic in `Novarena/Models/`) and
  `NovarenaUITests/` (XCTest UI tests that
  launch the app and check the screen).
  Both run in the scheme's test action.
- Screens: every full screen is a view in
  `Novarena/Views/Screens/` (one per file;
  pieces of screens go in
  `Views/Components/`). Each screen and
  screen state has a case in `ScreenID`
  (`Novarena/Support/`, also compiled into
  the UI tests) and is shown by
  `Novarena/Views/ScreenHost.swift`, which
  UI tests open directly with
  `-showScreen <id>`. CI's `Screen list`
  check fails if a screen in
  `Views/Screens/` isn't in `ScreenHost`.
  `Build & Test`'s `Screen list gate`
  (`unpictured.sh`) fails on view code no
  ScreenID draws (from the localization
  shard's coverage), so every state gets a
  snapshot. Lines that are never drawn
  (what a tap does, a sheet's contents) go
  in `.github/unpictured.txt` with why.
- Accessibility: use text styles (or
  `@ScaledMetric` for big custom sizes)
  so text scales; the `fixed_font_size`
  lint rule flags fixed sizes.
  No large text snapshots, and no
  time spent on large text sizes, while
  the battle is placeholder shapes
  (owner's call, from 0.0.32: sprites
  will replace them). Check on the phone
  before a release.
- The look: the game styles its own
  panels and buttons and sets light or
  dark itself, not from the phone
  (owner's call, from 0.0.37): colors,
  `.panel()`, `GameButton` (`.game`,
  `.gameMain`, `.gameRound`) and
  `Look.scheme` are in
  `Views/Components/Look.swift`. Panels
  opened over the battle (the log, a
  card) are `GameSheet`s, not iOS
  sheets.
- All user-facing text must be
  translatable:
  - In views, pass literals to `Text`,
    `Label`, `Button`, etc. Helper
    parameters that reach `Text` are
    `LocalizedStringKey`, not `String`.
    Never join text with `+` (one literal,
    or a `"""` literal with `\` line
    breaks).
  - Text built in `Models/` or `Support/`
    uses `String(localized:)`, as whole
    sentences (no gluing words together).
    A SwiftLint rule flags plain sentences
    there.
  - Words that change with a number ("1
    day" / "2 days") get plural forms in
    `Novarena/Localizable.xcstrings`; edit
    its JSON by hand (no Xcode here).
  - CI's `String catalog` check
    (`check-strings.py`) fails on catalog
    keys no Swift string uses any more;
    delete them with the code.
  - `LocalizationTests` runs every
    `ScreenID` in a pseudo-language that
    brackets translatable text, and fails
    on unbracketed text
    (`LocalizationCheck`; tell it which
    system text to let through).
- SwiftLint runs in CI with `--strict`
  (warnings fail). Config:
  `.swiftlint.yml`. Every opt-in rule is
  on; the few turned off each say why
  there. When two rules disagree, keep the
  one that makes code shorter. No
  `swiftlint:disable` comments in code:
  fix the cause (a flagged line usually
  has a cleaner form), or turn the rule
  off in `.swiftlint.yml` with a reason.
  Run `.github/scripts/swiftlint.sh`
  before pushing Swift changes: CI's
  `SwiftLint` check runs the same script, in
  Docker with the version the template
  pins (the session start hook prepares
  it).
- Lines max 45 chars, so a diff line fits
  a phone in portrait without wrapping.
  This covers docs, YAML and scripts too:
  CI's `Line length` check runs
  `check-lines.py` (it skips URLs, single
  unbreakable words, Markdown tables and
  code blocks, and `uses:` lines). It
  reads only files git tracks, so `git
  add` new files before running it.
  Indent with 2 spaces. To fit:
  - Prefer short, clear names; a long line
    often means a name could be shorter.
  - Pull deeply nested view code into a
    small helper view or property, but
    only where nesting is what pushes lines
    over.
  - Use the helpers: `.testID(_:)`,
    `.fullWidth(_:)`, `.wrapsText()`
    (`Views/Components/ViewHelpers.swift`);
    in UI tests `App.start`,
    `app.text(_:)`, `element.appears()`.
  - Long text uses a `"""` literal with
    `\` line breaks (one key, still one
    sentence).
  - Otherwise wrap: one argument per line
    is fine.
- Wrapped Swift lines go in one level (2
  spaces), never aligned by hand:
  SwiftLint's `indentation_width` rule
  checks it.
- Compiler warnings are errors, and every
  target builds in Swift 6 language mode,
  so data races are compile errors. The
  `unchecked_concurrency` lint rule bans
  the ways around that check
  (`@unchecked Sendable`,
  `nonisolated(unsafe)`,
  `@preconcurrency`). A handler for
  notifications Apple posts from
  background threads (Core Data,
  CloudKit) is `@Sendable` and hops to
  the main actor itself (`Task {
  @MainActor in … }`): a main-actor
  handler compiles but crashes when the
  post comes from another thread.
- Coverage gate (`coverage.sh`): every line
  of the app must run in tests (unit,
  snapshot and UI tests all count); the
  log names each untested function. Keep
  decisions out of views: put them in
  `Models/` or `Support/` and unit test
  them. Pass in outside pieces (store,
  clock, notifications) so tests can fake
  them. For an Apple class tests can't
  fake (e.g. `CKContainer`), declare a
  protocol with only the methods used,
  conform the class in an empty extension
  (`extension CKContainer: Cloud {}`), and
  pass fakes in tests. An Apple object
  tests can't make (e.g. a CloudKit
  event): read its fields by key-value
  coding, so a test can post an
  `NSObject` with the same `@objc`
  properties. Every button and branch in
  a view needs a UI test or snapshot that
  reaches it; code nothing can reach gets
  deleted. A view using Swift's automatic
  initializer shows its private property
  defaults as untested; give it an
  explicit `init`.
- UI tests launch the app with `App.start`,
  which passes `-uiTesting`; the app then
  turns off UIKit animations, so a test never
  acts on a screen still sliding in. No
  retries or longer waits in UI tests. When
  CI runs a test session once more is the
  template's rule, at the release pinned
  (`launch-stall.py` and its `AGENTS.md`):
  only on a detected stall sign, never blind,
  with a warning and a summary line. Any
  other failure stands, a failed screen jump
  included. (The template's long-press
  helper, `menuItem`, retried a long-press
  read as a tap after a runner stall; bring
  it back from `gastly92/ios-template` when a
  screen needs a long-press.)
- A launch takes 10-15 s on CI's
  overloaded runners (the iOS simulator
  keeps the 3 cores busy the whole run),
  so UI tests launch as little as they
  can. Tests that open a battle screen
  call `App.show(screen)`: the first
  launches with `-screenJumps`, and the
  rest jump within that app with hidden
  buttons (`ScreenHost`'s `screenJumps`),
  which empty the settings as a launch
  does (`AppLaunch.reset`) and build the
  screen afresh, launching again (logged)
  only if a jump fails.
  `LocalizationCheck` checks every screen
  in one launch the same way, and fails
  a screen whose jump fails. A test of
  the jump itself uses `app.jump(to:)`,
  which fails instead of launching the
  app (`JumpTests`). Tests that need launch
  arguments or the whole app
  (`HomeTests`) launch fresh with
  `App.start`.
- The jumps (`screenJumps`, for the app)
  and `ScreenJumping` and
  `LocalizationCheck` (for UI tests) are
  the template's `Screens` package,
  which `project.yml` lists from `.ci`
  (the template's `.github` at the
  release this repo pins), so a release
  bump brings its fixes; never edit it
  in `.ci`. The app keeps what's its
  own: `ScreenID` (`Sendable`, and
  `Jumpable` in `ScreenID+Jumps.swift`),
  what a jump resets and the check's
  allow-list.
- The arena is a SpriteKit scene, which
  snapshot tests can't draw: they show a
  still placeholder (`stillArena`). Under
  `-uiTesting` the arena's accessibility
  value is the spot its middle shows, so
  UI tests tap spots in centimetres:
  `app.spot(x:y:)`
  (`NovarenaUITests/Arena.swift`) pans
  to one off the screen first.
- Don't end a UI test, or a step of
  one, with `app.terminate()`: the next
  `App.start` closes the app anyway, and
  an explicit terminate now and then hung
  on CI for a minute, then failed the
  run ("Failed to terminate", pid 0),
  three times in `LocalizationCheck`.
- In `@MainActor` tests, wait with
  `await fulfillment(of:)`, never
  `wait(for:)`: it blocks the main actor,
  so work that needs it never runs.
- Read many elements in one accessibility
  snapshot (`app.snapshot()`), not
  element by element: hundreds of separate
  queries a screen timed out when a runner
  stalled.
- Snapshot tests take a picture of every
  `ScreenID` with `Looks.check` in the
  look the game sets, phone-sized. Once
  screens show dates, fix the day too
  (the template's `\.now` environment
  value). Images live in
  `NovarenaTests/__Snapshots__/`.
  How images are recorded and compared is the
  template's, at the release pinned (its
  `AGENTS.md`, "Building", with
  `docs/SNAPSHOT-APP.md` and
  `docs/IOS-UPDATES.md`): missing images, the
  `record-snapshots` label, the `Snapshots`
  hold, the iOS saved in
  `__Snapshots__/iOS.txt` and the precision.
  What to do here: CI commits missing images
  to the PR branch, so fetch before pushing
  again, and look at them in that commit, as
  a new image was only compared with itself.
  After an intended visual change, add the
  `record-snapshots` label first, then push,
  and don't delete images in that push; the
  label comes off after one recording, so a
  later visual change needs it again. A
  failed comparison uploads `snapshot-diffs`.
  A run GitHub holds behind "Approve and run"
  is the owner's to approve: inspect it,
  never approve it yourself. Re-record after
  Xcode, iOS or snapshot library updates.
  Nothing animated on a snapshot screen (a
  `ProgressView` spinner draws a different
  frame each run): use a still image. Don't
  loosen `precision: 0.9999`: at 0.99 a
  changed date format passed.
  Tests run in US English and UTC whatever
  the simulator's settings (`project.yml`
  scheme, `App.start`).
- Test-only Swift packages are declared in
  `Packages/TestSupport/Package.swift`
  (pinned with `exact:`), which tests
  `import TestSupport` to get. Dependabot
  opens weekly PRs for them, and for the
  GitHub Actions and the Swift image:
  check CI and summarize what changed
  (release notes); the user merges. If
  snapshots change, re-record them before
  merging.
- CI's `actionlint` and `ShellCheck` checks
  (steps of the template's `Quick checks`
  job) run actionlint on `.github/workflows/`
  and ShellCheck on every `*.sh`. The session
  start hook installs both, at the versions
  the template pins, so run them before
  pushing workflow or script changes.
- `.github/scripts` is not this repo's: it is
  an ignored link into `.ci` (the template's
  `.github` at the release pinned), which
  `.github/setup-ci.sh` makes and
  `.gitignore` lists. Git tracks nothing in
  it, so a file added or edited there never
  reaches a commit or CI; locally it may
  linger and skew later checks, or be lost
  when `.ci` is made again, so put nothing
  there. This app's own scripts live in
  tracked paths outside it (`.github/rules/`,
  the rules' test and balance scripts), and
  workflows and docs name them there. A fix
  to a shared script is made in
  `Gastly92/ios-template` and arrives with a
  release.
- Periphery (CI step after the build)
  fails on unused code. Delete it rather
  than ignore it; no `periphery:ignore`
  comments. For a real false positive,
  restructure the code or ask the user.
- Settings (`Support/Settings.swift`,
  `SettingsView`) are `@AppStorage` in
  the `UserDefaults` `AppLaunch` passes
  in: the phone's, or an emptied suite in
  UI tests (snapshots get one a screen,
  `TestScreens`). A fight reads them as
  it starts; the sample stages play
  `Settings.manual` (turns end by hand),
  so their snapshots don't move with the
  defaults. The privacy manifest gives
  `CA92.1` (`PrivacyInfoTests`), and the
  privacy page says settings stay on the
  phone.
- No saved data or notifications yet.
  When they come, start from the
  template's versions
  (`gastly92/ios-template`): SwiftData
  with a frozen, versioned schema and
  migration tests (saved data must never
  be lost); a `Notifier` passed in at
  launch.
- The Xcode project is generated from
  `project.yml` by XcodeGen. Never add a
  `.xcodeproj`; put new source files under
  `Novarena/` (picked up automatically) and
  build settings in `project.yml`.
  Info.plist is generated from
  `INFOPLIST_KEY_*` settings there. Add
  permission strings the same way.
- After pushing, check CI with the GitHub
  MCP tools (`actions_list`,
  `get_job_logs`) and fix failures before
  calling the work done. Re-read Swift
  changes carefully first, since each CI
  round trip takes a few minutes.
- While watching a PR, tell the user only
  what's new: a new failure and its fix,
  a merge, a TestFlight upload. Stay
  quiet on events that change nothing,
  such as `CI Gate` failing on a run
  already looked at, or a check-in that
  finds CI still running.

## Shipping to the phone (TestFlight)
- `.github/workflows/testflight.yml`
  (manual, `workflow_dispatch`) archives,
  cloud-signs with an App Store Connect
  API key, uploads to TestFlight, and tags
  the commit (e.g. `v0.4.6-build12`).
- One-time setup (bundle ID, App Store
  Connect app, an API key, and the repo
  secrets `APPLE_TEAM_ID`,
  `ASC_ISSUER_ID`, `ASC_KEY_ID` and
  `ASC_KEY_P8`): the steps are in the
  template's `docs/NEW-APP.md`; walk the
  user through
  them. Never print, log, or ask for the
  secrets.
- When asked to ship or test on the
  phone, trigger it with
  `actions_run_trigger` (`run_workflow`,
  `workflow_id: testflight.yml`,
  `ref: main`). Verify the log shows
  "Upload succeeded". The build shows in
  TestFlight about 5–15 min later.
- Version scheme (`MARKETING_VERSION` in
  `project.yml`; Apple allows only three
  numbers): early builds are `0.0.x`,
  starting at 0.0.1 (the hello world),
  bumped in the PR that changes what
  reaches the phone. The scheme past that
  is decided once the battle prototype
  feels right (roadmap step 4).
  1.0.0 is the first App Store release;
  after that, patch for bug fixes, minor
  for new features. Build number =
  workflow run number (automatic).
- iOS 17+, iPhone only, portrait.
  `ITSAppUsesNonExemptEncryption` is NO;
  keep it that way unless adding real
  encryption.
- Capabilities that need entitlements
  (HealthKit, push, iCloud, App Groups)
  need extra signing setup: a
  `.entitlements` file via `project.yml`,
  the capability enabled on the App ID,
  and the file named in `testflight.yml`
  (`entitlements:`), which signs them in
  and checks the signed app has each.
  iCloud sync step by step, with what was
  learned building it: the template's
  `docs/ICLOUD.md`.
- Keep the privacy manifest
  (`Novarena/PrivacyInfo.xcprivacy`) and
  the privacy page (`site/privacy.html`)
  true to what the app does: update both
  when adding tracking, collected data, or
  APIs Apple requires a reason for (e.g.
  `UserDefaults` / `@AppStorage`: reason
  `CA92.1`). `PrivacyInfoTests` checks the
  manifest.
- Claims about the app are accurate and
  scoped, wherever they appear: the App Store
  listing and its privacy answers, posters
  and captions, `site/`, the README and
  in-app copy. Say what the app itself does,
  not what happens to the user's data
  everywhere. Before writing "nothing leaves
  the phone", "offline", "no data collected"
  or the like, account for each way out: what
  the user shares or saves on purpose (the
  Share Sheet, Files, Photos), what the
  system syncs or backs up (iCloud, CloudKit,
  device backups, App Groups and the
  Keychain), and every outside service the
  app or its backend talks to (an API, a
  sign-in, a bank or AI provider). Name the
  exception or narrow the claim, and keep the
  listing, the privacy manifest and the
  privacy page saying the same thing. A claim
  no test or code path backs is rewritten or
  dropped. For this app: no account or
  backend, and settings stay on the phone;
  recheck both when saved runs, sync or
  online play arrive.
- `site/` holds the App Store support and
  privacy pages; `pages.yml` publishes
  them to GitHub Pages (the template's
  `app-pages.yml`) on each push to
  `main` that changes them, at
  `https://<owner>.github.io/<repo>/` and
  `.../privacy.html` (the URLs App Store
  Connect asks for). Keep the support page
  true to the app's features.
- App Store screenshots: none while the
  game is changing this fast (owner's
  call). Before the first App Store
  release, bring back the template's
  (`gastly92/ios-template`):
  `AppStoreTests` draws them with
  `AppStoreShots` and `Poster` from the
  same screens as the snapshots, framed
  and captioned, at the sizes App Store
  Connect takes.
- The app icon comes from
  `.github/scripts/app-icon.sh <mark>
  <color> <color>` (a letter or two on a
  gradient, in light, dark and tinted),
  and the product page header from
  `.github/scripts/app-header.sh`. Both
  run in the cloud session (ImageMagick).
  Use the same colors in the App Store
  screenshots, once they're back.
