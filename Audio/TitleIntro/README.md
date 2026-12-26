# Title introduction

One-shot orchestral F minor crescendo.
Generated specifically for Novarena
using OpenAI Sound on 2026-12-26.
No reference recordings or existing
compositions were used as input.

Contributor approved the listening
preview and use on this review branch.
No third-party samples were supplied.
The original generated stereo WAV is
source.wav. Keep the source and this
record with the render. Maintainer
review of rights and any required
notices is pending before release.

## Rebuild

From repo root, use the pinned NumPy
and SciPy dependencies in
Audio/Vanguard/requirements.txt:

```sh
python Audio/TitleIntro/build.py
python Audio/TitleIntro/build.py --check
```

The WAV is 4 s at 48 kHz. Resample
to 32 kHz, trim 0.32 s, fade in over
45 ms and apply 1.22 gain. The first
73,600 frames (2.3 s) stand alone.
Fade the next 10,880 frames (0.34 s)
with a squared cosine over the
original score's downbeat. The output
has 84,480 stereo Int16 frames, with
32767 units per amplitude; its final
frame is silent. The score's own
layers, gain and loop stay unchanged.

The app loads the cue from
Audio/Glide/Layers/TitleIntro.pcm.
If absent, use the original title
score without the buildup. The cue is
loaded once before playback, not
decoded on the render thread.

Source SHA-256:

```
c4548c05debcf77dcba4540b8f8a28d20eec07f296ee31551d36c40f3653dcf4
```

Render SHA-256:

```
778d38fcc37f7cb4ada8a006f51d00f61e8f4f4a293d9a827dac996d013d179d
```
