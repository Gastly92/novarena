"""Render the approved one-shot cue."""

import sys
from pathlib import Path

import numpy as np
from scipy.io.wavfile import read
from scipy.signal import resample_poly

here = Path(__file__).resolve().parent
rate = 32_000
hit = 73_600
tail = 10_880


def render():
  sample_rate, source = read(
    here / "source.wav"
  )
  assert sample_rate == 48_000
  assert source.shape == (192_000, 2)
  assert source.dtype == np.int16
  cue = resample_poly(
    source.astype(np.float32) / 32768,
    2, 3, axis=0
  )
  cue = cue[10_240:10_240 + hit + tail]
  fade = 1_440
  cue[:fade] *= np.linspace(
    0, 1, fade
  )[:, None]
  cue *= np.float32(1.22)
  cue[hit:] *= np.cos(
    np.linspace(0, np.pi / 2, tail)
  )[:, None] ** 2
  assert np.max(np.abs(cue)) < 1
  return np.rint(cue * 32767).astype("<i2")


if __name__ == "__main__":
  path = (
    here.parent / "Glide" / "Layers"
    / "TitleIntro.pcm"
  )
  data = render().tobytes()
  if "--check" in sys.argv:
    assert data == path.read_bytes()
  else:
    path.write_bytes(data)
