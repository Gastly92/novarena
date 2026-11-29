# CI speed

Where the time goes in a run of
`ios-build.yml`, and what could make it
faster. Each idea is a CI-only pull
request to try, measure, and keep only if
it helps.

## Where the time goes

From PR #20's run 80 (November 2026), about
10½ minutes from push to result:

| Stage | Time | Notes |
|---|---|---|
| Linux checks | under 1 min | In parallel; never the slow part |
| Build for testing | 2 min 45 s | The build 1 min 51 s, Periphery 25 s |
| Each test shard | about 6 min 20 s | About 3 min of it is downloading the build while the simulator boots; tests 2½–2¾ min |
| Coverage, CI Gate | 30 s | |

## Ideas

### 1. Build in each shard (tried: slower)

Tried in PR #33 and dropped. The idea was
that each shard spends 2-5 minutes on the
9 MB `test-build` download (main's run
167: 2 min 14 s and 5 min 8 s, 14 min 15 s
in all) while the build takes 1½.

What happened:

- Booting the simulator at the start of
  the shard, then building (run 174):
  26 min 51 s. The boot slowed every step
  on the 3-core runner: `xcodebuild
  -version` took 1-5 min instead of 0 s,
  XcodeGen 1½-2½ min instead of 7 s, the
  build 7-9½ min instead of 1½.
- Building first, then booting (run 178):
  19 min 10 s. The builds took 38 s and
  1 min 12 s, but the boot moved into the
  tests: finding the simulator took 6
  min, and the main shard's tests 9 min
  instead of 5½.

So the simulator's first boot costs
minutes of CPU wherever it goes. Waiting
on the download hid it, and the boot is
probably why the 9 MB download is so
slow in the first place. Anything that
puts CPU work in that window makes the
run slower.

Merging coverage from the two shards'
separate builds worked, if a later idea
needs it.

### 1b. Boot during the build (slower)

Tried in PR #33 (run 185) and dropped: the
shards started alongside the build job,
booted at once, and waited for the build
(about 2 min) before downloading it.

- 16 min 49 s, against 14 min 15 s.
- With two more minutes to boot first,
  the 9 MB download still took 3 min 18 s
  and 3 min 56 s, and the main shard's
  tests 9 min instead of 5½.

### What the tries show

On these 3-core runners, the simulator's
first boot keeps the machine busy for
something like 6-10 minutes, wherever it
goes. Moving it around only moves the
wait. Before trying more, measure the boot
itself (`xcrun simctl bootstatus` with a
timer, in a shard that does nothing else),
and look for ways to make it lighter (a
fresh device, or the runner image's
documented tips) rather than hide it.
The runs also vary a lot: the main shard's
tests took 5½ min in one run and 9 in
another. One run is not enough to judge a
change of a minute or two.

### 1c. Measure the boot (done)

Run 190 on PR #33 (`watch-boot.sh`):

- About 3 minutes after the boot, the
  busiest processes were iOS's first-boot
  services: `PhotosPosterProvider` (99%
  CPU), `sociallayerd` (83%), two
  `EmojiPosterExtension` (39%, 22%),
  `diagnosticd` and
  `MercuryPosterExtension`. Most of them
  draw the lock screen's wallpapers
  ("posters") for a new iPhone.
- Not a system cache: the simulator's
  dyld cache folder held 32 KB.
- CoreSimulator barely answered while it
  ran: listing the booted device took
  about 3 minutes.
- Only one sample: the logger's loop
  stopped after the first (`ps` piped to
  `head` under `pipefail`).

Run 196 (the logger fixed), localization
shard, from the boot at 18:57:22:

| After | Load (1 min) | Busiest |
|---|---|---|
| 1 s | 7 | SpringBoard |
| 32 s | 60 | lsd, tccd |
| 67 s | 126 | accountsd (100%) |
| 2 min | 280 | sharingd |
| 2½ min | 357 | PosterBoard, Screen Time |
| 3 min | 440 | widget extensions, 85-90% each |
| 3¼ min | 470 | (simctl says booted: 194 s) |
| 4 min | 503 | the tests start |
| 8 min | 628 | parsecd, shortcuts, crash reports |
| 9¾ min | 476 | still busy at the end |

- The runner (3 cores) is overloaded for
  the whole job, the tests included, not
  only while booting. The logger itself
  got no sample in for 3½ minutes.
- It's many services, not one: widgets,
  wallpapers, accounts, sharing,
  shortcuts, Screen Time, crash reports.
- That shard failed with "Failed to
  terminate com.gastly92.novarena:0" (as
  in `LocalizationCheck` before), at a
  load of about 500. The re-run passed.
- Baseline per shard (boot to done): main
  13 min 23 s (download 3½ min, tests
  8); localization's re-run 14 min 20 s
  (download 4¾ min, tests 8).

### 1d. Pause the first-boot work (slower)

Run 198: `quiet-boot.sh` sent SIGSTOP
from the runner to the simulator's
extensions (`.appex`: widgets,
wallpapers) and to `sociallayerd`,
`accountsd`, `parsecd`,
`amsengagementd` and the shortcut
runner, as they started.

- Downloads were a little quicker (2 min
  40 s and 4 min 10 s, against 3½ and
  4¾).
- The tests were much slower: main's
  took 14½ min (against 8), and the
  localization shard hit the job's 25
  minute limit mid-test.
- Widget extensions kept showing up busy
  (they relaunch), and the load stayed
  in the hundreds for about 10 minutes.
  iOS waits on what it launched, so
  pausing parts of it holds up the rest.

### 1e. A saved, booted simulator (no help)

Tried in PR #33. A `Simulator cache`
job boots a fresh simulator, waits until
the runner's load settles (iOS's
first-boot work done, `warm-sim.sh`),
shuts it down and saves its device folder
with `actions/cache`, keyed by the
device's ID (which comes with the runner
image). It does that only when nothing is
saved yet, and never installs the app.
Each test shard restores the folder
before booting. The job can't fail the
run: the shards would boot a fresh one.

Run 199 (the first, which saved it):

- The simulator never fully settled: the
  load was still 6-16 at the 30 minute
  limit, so it was saved then. The device
  folder: 1.9 GB (1 GB compressed),
  saved in 27 s.
- Each shard restored it in 22-30 s.

| | Run 196 | Run 199 |
|---|---|---|
| Download (main / loc.) | 3½ / 4¾ min | 2 / 1½ min |
| Tests (main / loc.) | 8 / 8 min | 7¼ / 4¾ min |
| Shard, start to done | 13:23 / 14:20 | 10:34 / 8:05 |

The shards waited for the saving job this
time (30 min), so the run as a whole took
42 min. A run with the simulator already
saved is next.

Run 199's re-run (the simulator already
saved): no faster. The load still went
past 500, and the same widget, wallpaper,
Health and intelligence services ran
again, so iOS does this work on every
boot, not only the first. Run 199's
quicker shards were run-to-run variation.
Both shards failed tests ("Failed to
terminate" in `PlanTests.testUnpicks`).

### What the tries show (all of them)

- On the 3-core runners, the iOS 27.2
  simulator keeps the machine overloaded
  (load 300-600) for at least the first
  10-15 minutes of every boot: widgets,
  lock screen wallpapers, accounts,
  Health, shortcuts, intelligence,
  crash reports. A test shard runs
  inside that window.
- Moving the work around (1, 1b), pausing
  parts of it (1d) or starting from a
  booted simulator (1e) didn't help: it
  only moves the wait, or makes it worse.
- The "Failed to terminate" failures came
  at those loads, and are probably caused
  by them.
- What could still help is a bigger
  runner (more cores; GitHub charges for
  these, so it's the owner's call), or
  fewer UI tests on the simulator.

### 5. The localization check in one launch

Run 203 on PR #33: `LocalizationCheck`
launched the app once per screen (24),
and now launches once and shows each
screen with a hidden button. Its tests
took 2 min 13 s (against 8 min in run
196), the shard 7 min 41 s (against 14
min 20 s). Coverage and the Screen list
gate passed.

### 6. Jump between screens in UI tests

Trying it in PR #33. With `-screenJumps`,
`ScreenHost` shows a thin strip of hidden
buttons, one a screen, that build it
afresh. The battle and plan tests call
`App.show(screen)`: the first launches,
the rest jump within that app (a launch
again if a jump can't be tapped).
`HomeTests` still launch fresh, as they
change settings. 21 launches become about
6 in the main shard.

### 2. Let PR builds use main's cache

Maybe a minute a run.

- The cache key includes a hash of
  `Packages/`, and the restore key keeps
  that hash, so a PR that changes
  `RuleSteward` (almost every one now)
  never finds main's build: the log says
  "Cache not found" and the build starts
  from nothing.
- A broader fallback restore key (any main
  build on the same Xcode) would reuse the
  compiled dependencies, recompiling only
  what changed.
- Measure it: restoring a large build
  folder takes time too, and it has to be
  quicker than what it saves.

### 3. Snapshot recording (keep as is)

Recording takes two full runs: one records
the images, then the bot's commit runs
everything again (about 20 minutes in
all). The second run checks the images on
the final commit, which is worth the time.

### 4. Small things (not worth changing)

- Cleaning up at the end of each Mac job
  (stopping leftover simulator processes):
  about 20 s.
- Installing XcodeGen with Homebrew: about
  10 s.

## Not speed, but due

Homebrew warns that `periphery` is
deprecated because its upstream repository
is archived. It will be disabled on
2027-08-12, and the unused-code step
fails from then. Before that: install a
pinned release binary instead of the
Homebrew formula, or move to another tool
if nobody maintains it any more.
