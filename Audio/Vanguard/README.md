# Vanguard v17

See the [audio plan](../../AUDIO.md)
for the next main menu study, battle
layers and per-unit sound checklist.

[Listen to v17][cue]. This is the
approved title arrangement. Keep the
opening impact and drums from v16.
All nine orchestral voices now use
original synthesis. There is a short
listening fade at the end.

[cue]: Novarena-Vanguard-v17.mp3

Never loop the MP3 itself in the game.
The source is an offline Linux tool.
Nothing here goes into the app target.

| Section | Start | Stereo sample frame at 44.1 kHz |
|---|---|---|
| One-time entrance | 0 s | 0 |
| Pass 1 | 7.5 s | 330750 |
| Pass 2 | 22.5 s | 992250 |
| Pass 3 | 37.5 s | 1653750 |
| End, exclusive | 52.5 s | 2315250 |

Each pass lasts 661500 frames. For a
future player, render PCM without the
preview fade. Keep early note attacks
and effects tails across the boundary.
Verify the wrap and the first entry in
the actual player before shipping.

## Rebuild on Linux

Use Python 3.12 and FFmpeg. The
renderer needs only NumPy and SciPy.
FFmpeg decodes the approved MP3 for
comparison and encodes new previews.
Run from the repository root.

```sh
cd Audio/Vanguard
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
python -m unittest
python render.py reference.wav
python check.py reference.wav
```

The renderer takes no audio files as
input. The check verifies the approved
MP3 hash and compares a fresh render
against it for timing, levels, peaks,
loop joins and per-beat waveform error.
Run this on the unchanged preset. A new
arrangement should sound different.

## Make one change

Start in a clean directory or use new
output names. The tools refuse to
overwrite a file. From the same shell
try a softer opening, then audition the
older menu sound in isolation.

```sh
python render.py softer.wav --impact-db 1
python menu_voice.py menu.wav
ffmpeg -n -i softer.wav -b:a 192k softer.mp3
ffmpeg -i softer.mp3 -af ebur128=peak=true -f null -
```

- The approved impact is +3 dB before
  saturation. `--drums 1` is unity.
  Match loudness for comparisons. The
  approved MP3 measures about −12.2
  LUFS integrated and −1.3 dBTP.
- In `score.py`, change THEME tuples
  (sixteenth, MIDI pitch, duration)
  or BARS (bass and chord). The horn
  and strings share THEME. EARLY values
  compensate for slow attacks.
  Notes ending by frame zero drop out.
  A note spanning zero starts there
  and keeps its original end.
- In `orchestra.py`, SECTIONS sets the
  gain, attack, release, decay, pan and
  player count for each instrument.
  Try a shorter horn attack in the
  first row. Keep pan near 64 and use
  positive times. Run a fresh process
  for each edit to clear cached notes.
- Edit `sounds.py` for the opening,
  kick, fills and room. Use `render.py`
  for balance. Keep the 128 BPM grid
  for this cue. A new tempo also needs
  a fresh pass over envelopes, note
  offsets, loop frames and checks.
- `menu_voice.py` isolates the early
  pluck and delayed lower keys. It is
  a starting sound for another study.
  It never enters the title render.

Compare matched A/B previews with
one stated difference. On a phone,
check the first hit, both joins and
fatigue while reading. Record the
decision, tool versions and new file
hash before promoting a new baseline.
Keep previous source versions in Git.

## Build a new sound

Give each cue a sibling folder under
`Audio/` and one owner. Include a short
brief, editable source, build command,
listening example and review status.
Use a stable cue key independent of the
filename. Work on separate keys in
parallel. Coordinate changes to shared
voices with their owner.

1. Name the moment and what the player
   should hear. For example, try a
   quiet focus tick on a target change.
   Record its trigger, cancellation,
   maximum overlap and silent fallback.
2. Start with one sound. For a tick,
   shape a short sine with a quick
   attack and a 50 ms decay. Add a
   quiet filtered noise transient only
   if the tick gets lost on a phone.
   Use a fixed seed. Change one thing
   between takes.
3. Export dry, then in context. Try a
   single tick, quick browsing and a
   tap over the loudest horn phrase.
   Check tails, mono, low volume and
   peaks. Keep the UI usable on mute.
4. For music, save the grid, section
   map, stem starts, loop frames and
   transition rules. For unit effects,
   use the per-unit handoff in AUDIO.md.
   Keep musical timing out of combat
   rules. Record listening, device and
   release decisions separately.

## Rights before publication

The Novarena score and sound design
were developed with the owner in Codex.
No third-party audio samples, banks,
recordings or impulse responses enter
the v17 render. There are no external
sample licenses or credits to carry
over. The prior TimGM6mb recording was
a listening reference only. Keep it
out of new commits and exports.

| Source | Sound and origin |
|---|---|
| score.py | Original notes, harmony, velocities and timing |
| orchestra.py | Horn and brass from weighted partials. Bowed strings, cello and bass from detuned oscillators and seeded noise. Plucks and harp from decaying partials. Timpani from seven resonant modes. |
| sounds.py | Synthesized opening impact, kick and tom. The room response uses filtered noise. |
| render.py | Mix, impact level, saturation and preview fade |
| menu_voice.py | Separate oscillator and noise study, absent from the title |

Before posting any preview, including
a PR attachment, Git blob or CI output,
document sample and bank permissions
for the render and required notices.
Until cleared, keep audio local. If
necessary, use a cleared bank and
repeat listening review. Recheck the
intended use before app distribution.
