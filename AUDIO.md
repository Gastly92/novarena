# Novarena audio plan

**For review.** The main menu reference
comes from the owner. The arrangements,
workflow and technical choices below are
proposals. No audio has been approved or
added to the app.

## Start with the main menu

The reference is the fight with Souther,
the clawed second boss in the original
Streets of Rage. The likely cue is Yuzo
Koshiro's **Attack the Barbarian**,
track 4 on the [official soundtrack][ost].
Confirm the reference by ear at the first
listening review.

[ost]: https://music.apple.com/us/album/streets-of-rage-official-game-soundtrack/1513110952

Aim for the feeling of waiting at the
arena gate and hearing the fight inside.
Give the player a pulse to latch onto in
the first two seconds. Leave enough space
to read a roster or change settings.

- Start with syncopated synth bass,
  punchy drums and a short, bright FM
  synth answer. Make the bass audible
  through a phone speaker.
- Write an original hook, bass line,
  rhythm and arrangement. Keep reference
  recordings and game samples out of the
  project.
- Let the hook drop out for a few bars.
  Keep the groove through the loop seam
  so the opening never feels like a
  repeated title announcement.

### First listening review

After plan approval, make two comparable
menu sketches. Use the same original
motif, tempo and loudness in both.

| Take | What to listen for |
|---|---|
| A. Arcade | Dry drums, elastic bass and clipped metallic replies. Does it have the urgency of the boss entrance? |
| B. Arena | Keep that bass and pulse. Answer with plucked strings, low brass and a small bell. Does it feel at home with the illustrated units? |

Share phone-playable previews with two
passes through each loop. Mark the seam.
Listen once at low volume and once while
reading the menu. Pick a direction based
on the opening, clarity and how it feels
on repeat. Stop for feedback before
producing full tracks or wiring playback.

## Music after the menu

1. **Battle.** Try two arrangements of a
   new battle theme. Carry one sound or
   interval from the menu into both.
   Leave room for long decisions and
   short bursts of action.
2. **Intensity.** Compare a single loop
   with a version split into synchronized
   parts. Start with a rhythmic bed, add
   percussion, then a high answering line.
   Export all parts from the same first
   beat with identical loop lengths.
3. **Results.** Try a short victory phrase
   and a quieter defeat answer. Let the
   final impact land before the result.
   Return gently to the menu groove.

Read the battle's resolved intensity.
Use a few musical levels and change the
mix on a bar boundary. Cap the number of
parts, keep the tempo steady and allow
the mix to settle if intensity falls.
Test the thresholds on actual short and
long fights before choosing values.
Keep a single loop as the fallback.

## Sound effects

Start with a short Gerald sequence in
isolation and over the chosen music.
Listen for intent, contact and outcome.
Keep important feedback visible with
the phone muted.

| Moment | Proposed sound | Timing |
|---|---|---|
| Browse skills, pick a target, confirm | Soft tick, distinct focus tone, firmer confirmation | Once per change. Keep rapid browsing quiet. |
| Turn handoff | Short ally or enemy accent | Once on arrival. Camera motion itself stays silent. |
| Gerald trots | Light steps with a small armor rattle | On footfalls. Stop at rest. |
| Holy Blade | Bright rising tone, quick sweep, brief shimmer | Windup, arc, recovery. Add contact only for the resolved outcome. |
| Layer hit or break | Neutral impact while hidden. Once revealed, use a metal ring, soft thud or magical crackle. | One impact per blow. Accent a visible break without stacking a hit per layer. |
| Oswin intercepts | Shield movement followed by the actual impact | Play Bodyguard once. Apply the same visibility rule to the actual recipient’s layer. |
| Dodge, ward or counter | Passing air, muffled chime or sharp reply | Follow the resolved event order. Suppress any hit that never landed. |

Reuse shared outcome sounds across units.
Vary repeated steps subtly. Give contact
and reactions priority over footsteps and
UI ticks. Check the loudest combination
on speakers and headphones.

### Hidden layers

Use the same information as the battle log
at each event in playback (D4). For a hit
or mend on a hidden layer, play a neutral
hit or mend cue. Keep the sound identical
across hidden materials. Apply this to
repairs, regrowth and recharges too.

Capture visibility in event order. A later
break in the same sequence must never
change an earlier queued sound. Once the
layer above breaks, subsequent events may
use the revealed material. Repairing the
outer layer keeps the inner one known.

## Playback contract

Use the [artwork plan](ARTWORK.md) for
motion markers and [iteration notes][it]
for the rules and phone feedback.

[it]: ITERATION.md

- Rules own outcomes. Audio consumes
  events and never advances combat.
  A forecast or ghost move stays quiet
  apart from deliberate UI feedback.
- Bind stable skill and passive keys to
  cues. Track each occurrence by action,
  instance and marker. Repeated strikes
  can sound separately. Repainting or
  panning must never replay a sound.
- Follow the presentation clock through
  movement, contact and recovery. Use a
  shared outcome cue when a unit has no
  clip. Missing audio must be harmless.
- Trigger a passive once when it fires.
  Leave persistent modifiers silent by
  default. Stop any sustained sound when
  its source expires or leaves play.
- Skip drops unheard cues for skipped
  actions. Restart clears pending sounds.
  Avoid a backlog on resume. Keep one
  music stream across menu subviews.
- Prototype separate music and effects
  levels, including mute. Respect silent
  mode and existing audio. Check calls,
  backgrounding and headphone removal
  before choosing the iOS session policy.

## Per-unit handoff

Add an audio section to each unit brief.
Use one row per skill, passive or shared
motion. Mark each as custom, shared,
silent or pending. Keep pending work
distinct from an approved silent choice.

| Record | Include |
|---|---|
| Identity | Owner, unit and source keys, rules and animation revisions |
| Cue | Trigger, actor, actual recipient, marker, variations and fallback |
| Lifetime | Loop, stop condition, interruption, skip and restart behavior |
| Assets | Editable source, provenance, license, export steps, runtime files and mix level |
| Review | Fixture, preview link, device and build, feedback and approval state |

One owner maintains shared cues, the
player and validation. Unit contributors
can prepare briefs and isolated previews
in parallel. Keep shared changes separate.
Use Gerald and Oswin together to prove
the handoff before adding more units.

## Acceptance checklist

- [ ] Record the approved direction and
  source rights. Rebuild from the saved
  project and compare exports.
- [ ] Check repeated loops and transitions
  for gaps, clicks and volume jumps.
- [ ] Test Holy Blade from rest and after
  walking, a layer break and Bodyguard.
  Repeat with two Geralds and both teams.
- [ ] Hit and mend a hidden layer beneath
  an intact outer layer. Queue the outer
  break before playback starts. Verify
  neutral cues for both earlier events.
  Repeat the hit after reveal and after
  outer repair. Expect the material cue
  both times. Run with two materials and
  compare the hidden cues for equality.
- [ ] Verify one cue per marker, correct
  recipient, silent previews and no stale
  cues after skip, restart or interruption.
- [ ] Check mute, separate levels, other
  audio and route changes on an iPhone.
- [ ] Measure latency, frame time, memory
  and app size in a busy fight. Record
  listening approval, native verification
  and release inclusion separately.
