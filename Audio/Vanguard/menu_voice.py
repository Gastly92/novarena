"""Audition the early menu sketch voice.

This isolated sound is absent from v17.
"""

from pathlib import Path
import sys

import numpy as np
from scipy.io.wavfile import write

from score import RATE, STEP, frame
from sounds import (
    clock, gate, noise, sin, stereo
)


def voice(midi, rng):
    t = clock(.86 + 1.4*STEP)
    p = t*440*2**((midi-69)/12)
    pluck = sum(
        sin(p*i*(1+.000018*i*i))
        * np.sin(i*.52)
        * np.exp(-t/(.66/i**.73))
        / i**.84
        for i in range(1, 17)
    )
    tick = noise(t, 850, 5200, rng)
    pluck += .075*tick*np.exp(-t/.009)
    pluck *= gate(t, .0012, 1.25*STEP, .1)

    p /= 2
    key = sin(
        p + .22*sin(2*p)
        + .76*np.exp(-t/.07)*sin(3*p)
    ) + .19*sin(2.004*p)
    key *= gate(t, .004, 1.4*STEP, .073)
    key *= np.exp(-t/.32)
    return (
        stereo(pluck, -.19)*.119*1.3,
        stereo(key, .2)*.085,
    )


def audition():
    rng = np.random.default_rng(53)
    x = np.zeros((frame(32)+RATE, 2))
    for i, m in enumerate([
        53, 48, 56, 51, 51, 46, 55, 53
    ]):
        step = (3, 6, 11, 14)[i % 4]
        a = frame(i//4*16 + step)
        pluck, key = voice(m, rng)
        x[a:a+len(pluck)] += pluck
        a += int(.012*RATE)
        x[a:a+len(key)] += key
    if abs(x).max() >= 1:
        raise ValueError("Clipping")
    return np.rint(x*32767).astype("int16")


if __name__ == "__main__":
    with Path(sys.argv[1]).open("xb") as f:
        write(f, RATE, audition())
