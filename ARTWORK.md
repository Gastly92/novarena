# Novarena artwork plan

Gerald is the first native art experiment.
Open **Animation playground** from Home in
0.0.50 or later. Battle integration starts
in 0.0.51.
[Iteration](ITERATION.md) tracks how battles
feel on the phone.

## Start a unit or take over a clip

Read the [production guide][guide] and
copy the [unit brief][brief-unit].
The guide covers the Blender bridge,
texture and motion export, a second
test model, and native integration.

[guide]: Packages/ArenaArt/README.md
[brief-unit]: Packages/ArenaArt/BRIEF.md

## Gerald in 0.0.78

Keep Gerald modest between attacks. His
open eyes, small smile and simple armor
carry the portrait. Save divine light
for skills. Both crops use the new Oak
sheet at the same size as in 0.0.75.

- Holy Blade keeps the swing. A wider
  gold trail ends in a flash and sparks.
- Judgement Thrust coils low and rises
  into the stab. Aim the flash along
  the sword from grip to tip. Lock the
  rings to that line at impact and fade
  them before he lifts into guard.
- Hilt of Dawn hops, drives the pommel
  down and rebounds. Keep the sunburst.

Scrub frames 19, 31, 38 and 45 from
both sides. Check the blade angle,
contact and return to idle. Check the
face at turn order size on the phone.

## Gerald's portraits in 0.0.75

Gerald's portrait.png is a 576 × 288
export of the approved Oak sheet. Keep
both square cells together. The left
bust fills the turn header and zooms
closer for the order. The right pose
shows sword and shield on his unit card.
The party has a solid white rim and foes
a dashed one. The initial underneath
keeps its VoiceOver label and gestures.
Other units still show initials.

## Gerald in 0.0.73

Check frames 19, 31 and 38 on both sides
in the playground, then at battle scale.
A halo gathers at the striking end. On
frame 31 it opens into a winged arc
for Holy Blade, a lance through two rings
for Judgement Thrust or a twelve-ray sun
for Hilt of Dawn. The seals face the
camera and fade by frame 55.

PortraitBuffer renders the arena sprite.

## Animation status in 0.0.69

Gerald is the working example. His motion
can be edited and exported today. The
[unit brief](#copy-into-each-unit-brief)
and [checklist](#acceptance-checklist)
are ready to copy.
The rig 1 tools support offline packs.
Rig 1 now ships with folder discovery.
The broader design below is proposed.

| Part | Shipped | Next check or change |
|---|---|---|
| Gerald | Idle, trot, three attacks, recoil and a held downed pose | Verify contact and recovery on both teams. |
| Other units | Token movement and reactions to layer damage | Try splash, wards and interception. |
| Facing | Resting facing follows the rules since 0.0.56 | Compare the model with its arrow after Wait. |
| Skills | Optional unit and ability content IDs select motion. Unbound skills keep outcomes and hit reactions. | Check new skills at both ends of their reach. |
| Source | Editable motion scripts and packed geometry and paint | Recover the final mesh and atlas with the production guide. Preserve new editable sources. |

### Adding a skill

Give each ability a unique, permanent
`contentID` in RuleSteward. A missing or
unknown ID is safe. The rules select the
ability. Map its ID in the unit's
unit.json and export the pack. Keep
bindings independent of translated labels
and skill order. Check the contact frame,
recovery and a mirrored duel in tests.

The three extra files each store 132 rows
of 128 joint floats and a drive float in
little-endian order. Contact is frame 31.
Thrust plays at 1.25× and Hilt at 2.5×,
with the same rate on the recipient.
A knockout holds the final pose while
the unit is out, including after redraw.

### Phone checks for 0.0.69

- [ ] In Animation playground, reverse
  each attack and scrub around frame 31.
  Try Holy Blade • KO and watch the fall.
- [ ] In battle, chain Hilt and Thrust
  in each legal order. Check the fast
  pommel burst and narrow thrust flash.
- [ ] Compare a ward with a two-layer hit.
  Check one reaction per damaged unit and
  a held pose after knockout.

**Pending.** Playground results apply to
the study. Record battle results separately
with the build, device, scenario and a
short capture or observation.

- [ ] Watch two idle loops. Check the
  seam, ears, shield and planted feet.
- [ ] Try Holy Blade standing still and
  after walking. Check impact, the trail
  and recovery before the camera leaves.
  Repeat with automatic turn ending.
- [ ] Watch both teams move. Tap a moving
  unit and its empty destination. Try
  rapid steps, manual pan and Skip.
- [ ] Pick a facing at Wait and compare
  the resting model to its arrow. Repeat
  with an enemy Gerald and after a hit.

### Order of work alongside D5

1. Run the phone checks before tuning
   Gerald again. Keep the skills panel
   work independent of art approval.
2. Use the long-list and passive work to
   identify each source and its outcomes.
   Prototype stable bindings, fallback
   checks and an interception fixture.
3. Prove the shared path with Oswin's
   Bodyguard and a second unit export.
   Check two instances on opposing teams
   and a clean rebuild before scaling up.
4. Review the new clips on device. Track
   portraits and future abilities in each
   unit's own brief.

## Try Gerald on iPhone

Start with Holy Blade. Blue faces up and
right at 45°. Turn on Red attacks for the
enemy facing down and left at 225°. Facing
rotates the pair. Pause, scrub around frame
31 and check the tip through recovery at both
starts. Zoom out to judge readability, then
zoom in to check the trail against the
target. Repeat at side and rear angles.

Idle should show breathing and ear shifts
without squeezing the body. Trot loops in
place. Crowd staggers six pairs to stress
rendering. It does not simulate twelve
combatants. Snapshots show the controls with
a blank stage. Review motion on device.

Keep the oak design, illustrated face, big
ears and shield. Use continuous heading with
the same gear on either team. The study uses
SpriteKit rings and a shared Metal depth
buffer for the actors and trail. It uses a
half-height floor projection and fixed study
spacing. Real battle placement, walls, turns,
gestures and action events remain to be
tested.

### Edit the motion

From `Packages/ArenaArt`, change only the
relevant source under `Tools/Source`.
Start with `rig.js` for the base pose,
`swing.js` for the attack or `reaction.js`
for the response. Edit `finish.js` for
Thrust, Hilt or the downed pose. Run:

```sh
node Tools/export.cjs
node Tools/check.cjs
```

Check the diff and commit the source and
updated motion together. Xcode bundles the
files in the gerald asset folder. No
JavaScript runs on the phone. Keep the
imported oak.bin mesh and paint.rgba atlas as
masters for Gerald. The production guide
rebuilds editable copies of both.

Motion v1 starts with four little-endian
UInt32 values (version, Hz, frames, floats
per frame). Each of 132 samples at 60 Hz
holds idle, trot, Holy Blade and recoil in
order. Each pose has eight column-major 4×4
joint matrices. Four final floats hold drive,
recoil offset, action time and padding. Trot
loops after 120 samples. Keep the ribbon on
the same joint and clock as the blade.

## Art per unit

- **Turn portrait.** An expressive head
  and shoulders crop for the active turn
  card, like Final Fantasy Tactics
  Advance. Keep enough space around the
  face for the card to crop it.
- **Turn order portrait.** Start with a
  tighter crop from the same portrait.
  Draw a separate icon only if the crop
  is hard to read at its actual size.
- **Enemy treatment.** Reuse the same
  unit art when the same unit can appear
  on both sides. Use a distinct frame
  or badge as well as color. Check a
  mirrored matchup with two Geralds.
- **Arena sprite.** Start with a still
  ready pose seen from the arena view.
  Add a short idle loop only if it
  helps the arena feel alive without
  making positions harder to read.
- **Movement and actions.** Plan for a
  walk or appropriate move loop, a
  readable attack with a windup and
  impact, a hit reaction, and a downed
  pose or effect. Try shared recoil and
  impact effects before drawing a new
  reaction for every unit or skill.
- **Directions.** Derive facing from world
  movement or an end-turn heading. Apply
  camera rotation separately. Preserve the
  last heading at rest. Test the wrap across
  north.
- **Unit info.** A full-body illustration
  can show the whole silhouette and
  equipment. It can share the portrait's
  design, but defer final crops until
  the info screen has a layout.

## Effects we can reuse

Make layer hits, layer breaks, heals,
blocks and status effects separate from
the base sprite. A shield flicker, bits
of armor, or a sputtering exhaust can
show what happened without needing a
new pose for each layer or pool state.
Use the same distinction in the UI so
color or an animation is never the only
way to tell what happened. Effects show
the result from the battle rules; they
don't change timing, reach or damage.

## Battle trial in 0.0.51

Build 53 felt smooth on the owner's iPhone,
including Crowd. Keep that playground for
comparison. Idle jumped at the seam. Its
breath, sway and ear flicks now share the
clip period. The exporter checks the wrap
for position and velocity.

Fight supplies the before and after states
of committed moves and skills. BattleMotion
keeps a timeline by instance ID, following
the walk's corners. Heading is continuous
and persists at rest. Ghost plans stay
instant. Committing a move and Holy Blade
together schedules the swing after arrival.
One layer hit or several cue one response
on the struck ID. Other skills and walls
still use the existing outcome UI.

BattlePlayer keeps a Metal render target
per Gerald and copies completed frames to
SpriteKit textures. This lets the existing
scene order models and blobs together.
Measure this transfer on device. Crowd
uses a direct Metal surface and does not
measure this part. Missing art retains the
token. Blobs sway on the walk and recoil
on a landed Holy Blade.

Check both sides at minimum and maximum
reach. Pan and zoom during movement and
impact. Try rapid steps, a restart, two
Geralds, an intercepted hit and overlapping
units. A knockout still uses the faded
treatment.

### Camera and timing in 0.0.52

Rules resolve immediately. The camera
samples the same clock and path as the
unit. Player walks keep the scene still
until the unit needs room. Follow enemy
feet without the bounce. Fit both sides
of a strike where possible. The swing
and recoil share all 132 frames at 60 Hz.
After the action, allow 0.2 seconds to
see the result and ease to the next unit
over 0.4 seconds. Skip bypasses queued
turns it resolves. Panning takes control.
A press captures the camera and animated
feet together at touch-down. Body and
circle picks use those positions through
lift. Rules still use committed positions.

## Battle integration roadmap

| Integration point | Target behavior and remaining checks |
|---|---|
| [ArenaPaint](https://github.com/Gastly92/novarena/blob/main/Novarena/Views/Components/ArenaPaint.swift) replaces its world node on repaint. | Keep the SpriteKit floor, camera, rings and input. Retain unit playback by battle instance ID outside the replaceable node. Reconcile additions and removals separately. Verify a pan does not restart a clip. |
| [ArenaDrawing.Token](https://github.com/Gastly92/novarena/blob/main/Novarena/Models/ArenaDrawing.swift) includes an instance ID and D4 facing. | Add a stable art key and pass resting facing through BattlePlayer.Piece. Two Geralds share assets and have separate clocks, facing, equipment poses and effects. |
| [ArenaScale](https://github.com/Gastly92/novarena/blob/main/Novarena/Support/ArenaScale.swift) uses a 45° floor rotation and 0.5 vertical scale. The duel uses 0.4226 and a view-specific spacing adjustment. | Project feet with the app’s transform at every zoom. Remove the study’s spacing adjustment for this test. Match the model camera to the floor. Solve overlap with pose, depth and effects while the base, hit target and rules position stay aligned. |
| [Fight](https://github.com/Gastly92/novarena/blob/main/Novarena/Models/Fight.swift) applies commands. [FightSteps](https://github.com/Gastly92/novarena/blob/main/Novarena/Models/FightSteps.swift) advances foe steps. | Collect ordered results for both paths before formatting text. Keep a before/after snapshot for playback. Skip, restart and interruption must converge on the same rules state. |
| [Event](https://github.com/Gastly92/novarena/blob/main/Packages/RuleSteward/Sources/RuleSteward/Event.swift) has a struck ID on layer damage, while several other cases carry names. | Capture instance IDs at resolution, including the actual recipient after interception. If ambiguity remains, extend structured output. Never infer identities from log text, initials or nearest character. |

Check shared depth against walls and UI,
touch pass-through and the camera during
impact. Use tokens for unsupported units. If
compositing, performance or fidelity fails,
compare baked SpriteKit frames of the same
action before committing to a production
format.

**Evidence to bring back.** On a physical
iPhone via TestFlight, capture the opening
player and enemy views, a full orbit, a pan
during impact, and the busiest supported
battle. Compare against the placeholder build
on the same device. Record device, build,
frame times including slow frames, peak
memory, load time and installed asset delta.
Agree budgets from that evidence. Record
whether the 3D path preserves the illustrated
face, ears, shield and smooth rotation.
Browser approval alone is visual approval.

## Proposed unit packages

The tools and iPhone share a smaller
rig 1 record. See the [guide][guide]
for the shipping folder layout. Each
unit owns its mesh, atlas, seven clips,
skill bindings and optional portrait.

Use a stable unit key as the folder boundary.
Suggested layout under `Units/<key>/` is
`brief.md`, `manifest.json`, `source/`,
`portraits/`, `motions/`, `effects/`,
`runtime/` and `review/`. Preserve editable
masters and reproducible export instructions
separately from the assets bundled in the
app. Pin the exporter, shared rig conventions
and effect versions. Generated outputs must
be reproducible from a named source revision.

The manifest records the following. Proposed
keys below are examples, pending integration.

- **Identity** — schema version, unit key,
  asset revision, compatible rig version,
  source revision and supported renderer.
- **Placement** — unit scale, foot origin,
  forward axis, named attachment points,
  portrait crop rectangles, selectable
  footprint reference and visual bounds.
  Allow different skeletons, locomotion and
  attachment sets.
- **Motion** — ready, idle, move, turn, hit
  and downed states. Each clip declares
  looping, interruption, return state and any
  release, contact or recovery markers. Use a
  list of markers for multi-hit actions. Keep
  displacement cosmetic unless the rules
  report movement.
- **Bindings** — an extensible map from
  stable skill or passive key to a clip,
  shared effect, persistent indicator, or
  explicitly silent presentation. Map assets
  to rule identifiers through a versioned
  adapter. Avoid translated names, array
  positions and hard-coded three-slot
  layouts.
- **Fallbacks** — missing optional effect
  uses a shared cue. Unknown action shows its
  resolved result with a neutral pose.
  Missing unit art uses the existing token.
  Report missing bindings in review and CI.

### Action and passive playback

RuleSteward owns targeting, costs, order,
damage, layer changes and timing of turns.
The presentation layer receives a sequence
ID, actor instance, source key, intended
target, resolved recipients, outcomes and any
movement. Play each sequence once. A marker
synchronizes the visible result to the
motion. It never applies damage or triggers
another rule. Preserve result order for
simultaneous targets, chained events and
bonus actions. A single blow crossing layers
has one swing and one reaction with separate
layer cues.

| Case | Presentation |
|---|---|
| Active skill | Windup, optional release, contact or result, recovery. Branch on the resolved outcome. Never show a successful hit for a dodge or counter. |
| Triggered passive | Play a short cue once when the trigger resolves. Queue a full-body response only when required. For Oswin’s Bodyguard, show interception before impact and react on the actual recipient. |
| Persistent passive | Derive a badge or restrained loop from current state. Restore it after a scene rebuild without replaying its activation. Remove it on expiry, knockout or restart as appropriate. |
| Silent modifier | Show it in unit information if relevant. No forced animation. |
| Competing cues | Preserve ordered outcomes. Let brief overlays coexist with locomotion. A downed pose supersedes ordinary recovery. Cancel stale cues on reset. Provide text or icons and a reduced-motion path. |

### Statuses

From 0.0.64 a hit can leave a status:
Shocked, Burning, Stunned or Chilled.
Without motion they are easy to miss
on the phone (0.0.64's notes), so each
needs three cues, all read from the
rules' log and the unit's statuses:

| Moment | Presentation |
|---|---|
| Lands | A short burst on the unit as the hit resolves, after the layer cue: sparks, a flare, stars, frost. Its name rises as a word. |
| Stopped | The layer flashes and the burst glances off. No status word. For a foe's layer not seen yet, a plain glance with no layer shown. |
| Lasts | A small looping overlay and a badge by the unit for as long as it has the status, rebuilt from state after a scene rebuild. Stack badges for more than one. |
| Acts | Burning flares and the layer cue plays as the turn ends. Shocked and Stunned show on the timeline as the unit's turn slides later. Chilled shows a shorter move area. |
| Ends | The overlay fades and the badge goes. Knockout clears both at once. |

From 0.0.74 a skill can give a status
that helps: Focused (a stance, on the
unit itself) or Shrouded (an
enchantment, on an ally or itself).
They use the same cues, with these
differences:

| Moment | Presentation |
|---|---|
| Lands | No hit comes first: the giver plays a short cast or brace, then the burst rises on the receiver. A helpful tint, apart from the harmful four. |
| Lasts | The same overlay and badge. Shrouded reads as a thin shell round the unit; Focused as a glint by its weapon. |
| Acts | Shrouded shimmers as a hit lands on it for less. Focused flares on the unit's own hits. |

Overlays are shared across units, tinted
by status, and sit apart from the base
sprite (see Effects we can reuse). Each
has a still form for reduced motion. A
placeholder unit gets the badge alone
until its sprite exists.

### Gerald reference record

[Current unit
definitions](https://github.com/Gastly92/novarena/blob/main/Packages/RuleSteward/Sources/RuleSteward/Units.swift)
are the starting reference. Keep numbers in
the rules.

| Proposed key | Direction | Status |
|---|---|---|
| gerald.holy-blade | Broad golden arc, ear follow-through, readable impact | Existing swing is the reference. Check 45° contact at actual game spacing. |
| gerald.judgement-thrust | Gather light, drive forward, narrow flash, deliberate recovery | Check the narrow flash and recovery. |
| gerald.hilt-of-dawn | Short pommel motion, small burst, quick return | Test before and after a main action where legal. |
| Gerald passives | Empty until defined in the rules | Exercise the passive path with Oswin’s existing Bodyguard. |

## Parallel production and review

1. **Brief.** Record the current rules
   revision, silhouette, personality, scale,
   gear, active skills and passives. List the
   moving parts and required attachment
   points. Identify one action that could
   invalidate the design.
2. **Visual approval.** Approve portrait,
   same-source turn-order crop, complete
   silhouette and arena pose at phone size.
   Include both sides, distinct team marks
   and a mirrored matchup.
3. **Motion proof.** Export one
   representative action early. Review idle,
   movement, arbitrary turns, the signature
   action, reaction and recovery with fixed
   foot anchors. Record approved source
   revisions before expanding the set.
4. **Coverage.** Bind every current ability
   and passive. Add downed and special
   movement where relevant. Reuse shared
   outcome effects. For a new skill, update
   its binding, clip or effect and fixtures
   without reopening approved portraits or
   unrelated units.
5. **Integration.** Run pack validation and
   phone review. Record visual approval,
   native verification and release inclusion
   independently. A unit can be under art
   review while its native support is
   pending.

**Parallel ownership.** One shared change
owns the schema, native player, exporter,
shared cues and fixtures. Pin a compatible
version. Independent unit branches own their
own folder, review evidence and bindings.
Build the catalog by deterministic discovery
and reject duplicate keys. If a shared
feature is missing, request it separately and
keep other units on the last compatible
version. Avoid concurrent edits to a central
switch or roster. Keep gameplay changes on
the existing battle iteration track.

**First parallel test.** While Gerald proves
the native path, a second contributor can
prepare Oswin’s brief, silhouette and
Bodyguard storyboard against the same
template. Use a placeholder for him in the
first interception test. Delay full
production until both the visual and
technical gates pass.

### Copy into each unit brief

- Unit key, owner, branch, rules revision,
  asset revision, shared version
- Personality, shape, size, equipment,
  forward direction, foot origin, attachments
- Source files, export command, expected
  runtime outputs, portrait crops
- Active bindings and markers, passive
  triggers and lifetimes, silent entries,
  fallback behavior
- Review fixtures, reference capture, latest
  change, known limitations, approval status

### Iterating on an approved unit

- [ ] Record the build, source revision,
  owner and issue. Keep a before capture.
- [ ] Change one motion or binding. Export
  twice, compare outputs and run checks.
  Review the diff for unrelated changes.
- [ ] Replay the same angle, range and
  outcome. Check the neighboring actions
  and the return to idle on both teams.
- [ ] Attach the comparison to the unit
  brief. Record visual approval, tests,
  phone result and shipped build separately.
  Mark missing evidence pending. Explain
  any checks that do not apply.

### Acceptance checklist

- [ ] Clean export, valid IDs and references,
  compatible rig, no missing required clips
  or attachments. Every ability and passive
  has an explicit disposition.
- [ ] Same-unit opponents, reversed roles,
  45° and 225° starts, four camera positions,
  continuous rotation, short and maximum
  legal range, wall overlap and moving
  camera.
- [ ] Verify the blade and effect together at
  contact. Inspect real pixels at phone size.
  A tip-coordinate test alone missed the
  earlier overlap.
- [ ] Check normal hit, layer break, ward,
  immunity, dodge, counter, interception,
  knockout and passive expiry where
  supported. Verify duplicate names, restart,
  skip and reduced motion.
- [ ] Compare outcomes with animation enabled
  and skipped. Confirm controls, rings, card,
  turn order and tap targets remain usable.
  Record native performance and review links.
