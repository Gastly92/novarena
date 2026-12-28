# Novarena audio

Before any public preview or release,
record rights for the rendered sound
and any required notices. Keep renders
local while permission is unverified.

## Title and main menu

The iPhone preview of Glide v2 won the
listening test. The app plays Vanguard
v17 into that menu arrangement. See
the [editing guide][edit] to rebuild
the title reference or design a voice.

[edit]: Audio/Vanguard/README.md

### Title screen

Open with the deep sustained "boemmm"
and horns together on beat one. Keep
the individual round drum hits under
the melody. The first four bars happen
once. Then repeat the eight-bar phrase.
Keep the bass and room tails moving
through the joins. No lead-in, synth
buildup. On the title only, bring back
the impact every 30 seconds. Fade a
repeating hit already in progress as
the menu mix comes in.

The owner preferred the original
orchestral melody and a stronger first
hit. Earlier versions traded synth and
orchestra in a long handoff that felt
busy. Starting the horns immediately
worked best. Avoid alarms, high squeaks,
clacking drums and a hiss on every beat.

The early reference was the Souther
fight in Streets of Rage, Yuzo Koshiro's
[Attack the Barbarian][ost]. It informed
the weight and timing of the opening.
Keep recordings and game samples out
of sources, previews and exports.

[ost]: https://music.apple.com/us/album/streets-of-rage-official-game-soundtrack/1513110952

### Proposed one-shot title buildup

This branch uses the orchestral swell
approved in the contributor listening
test. See [cue source][intro-source]
for the original generated audio,
provenance and reproducible render.
The first 2.3 s grows from a single
F minor chord into the original score.
The blended orchestral percussion is
part of that cue; do not layer separate
synthetic timpani or cymbal effects.
The 0.34 s tail uses the score's spare
headroom. The existing music layers
and their loop stay unchanged.

The studio credit is deferred until
the maintainer approves a name. Start
on black and gradually reveal the art
and gathering gold particles during
the swell. At 2.3 s the title lands
oversized with the original first beat
and an expanding gold ring. It settles
by 2.6 s. The playing audio cursor
drives the title reveal. The mouse and
cliff stay in place. The cape ripples
while motion is enabled.

A tap skips the buildup and opens the
menu with a short fade to avoid a click.
Return to Title does not replay it.
A muted or paused engine uses elapsed
monotonic time. A stalled cursor may
lag that time by at most 0.25 s; late
audio cannot rewind the animation.
Reduce Motion shows the settled title.

Listening direction approved for this
review branch. Pending: iPhone
alignment and interruption checks,
rights review
and maintainer approval for release.
The prior approved direction above
remains the release reference.

[intro-source]: Audio/TitleIntro/README.md

### Glide v2 in the app

Tap anywhere. The menu opens at once.
The 128 BPM mix starts changing on tap.
Bass comes in first, then the plucked
chords and upper keys. A brief 8% lift
peaks at 0.4 s as the camera settles
on the arena lights. The blend takes
1.5 s (48,000 frames at 32 kHz).
The shared drum layer keeps playing.
The opening never loops.

The eight layers and extra hit use our
synthesis code in Audio/Vanguard and
Audio/Glide. No sampled recordings.
Keep Vanguard's pinned dependencies.
From the repo root run

```sh
python Audio/Glide/build.py --check
```

Drop the flag to regenerate the layers.
Edit menu notes in build.py, timing and
gains in Novarena/Audio/Glide.swift.
Layer order is drums with impact, full
orchestra, low orchestra for thinning,
bass, bed with soft pulse, pulse detail,
soft lead and lead detail. Stereo Int16
at 32 kHz, 16384 units per amplitude.
8.pcm holds the isolated 3.7 s impact.
Trigger it at 15 s on alternate passes
only if still on the title. The eight
full layers remain unchanged.
The join at 23 s returns to 8 s. Keep
the quarter-second blend in the render.

Return to Title winds the blend back
from its current position. The layers
keep playing forward, so the opening
hit is never triggered by navigation.
Enter again during the return to reverse
it in place.

Menu music stays on through submenus.
Settings can mute it. Battle and going
inactive pause the clock. Test a tap on
launch, at 22.9 seconds and after two
loops. Check mute, return from battle,
headphones and calls on a real phone.

The title uses an original generated
illustration (Spire.jpg) with the text,
star and motion rendered by SwiftUI.
Reduce Motion keeps the scene still.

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
