"""Render a new listening copy."""

import argparse
from pathlib import Path

import numpy as np
from scipy.io.wavfile import write

from orchestra import render
from score import END, RATE, STEP, frame
from sounds import drums, filt, impact, room



def mix(opening_db, percussion):
    t = np.arange(frame(END)) / RATE

    def ramp(a, b):
        x = np.clip((t-a)/(b-a), 0, 1)
        return x*x*(3-2*x)

    beat = t % (4*STEP)
    dry = render()
    orch = filt(dry.T, 102, "high").T
    ref = orch[RATE//2:RATE*37//2]
    orch *= .165 / np.std(ref)
    orch += .16*room(orch)
    gain = .65 + .4*ramp(0, .73)
    gain -= .105*np.exp(-beat/.07)
    beat_gain = .68 + .21*ramp(0, 1.875)
    x = drums()*percussion*beat_gain[:, None]
    x += orch*gain[:, None]
    x *= 1.58

    hit = impact()
    env = 1 - .35*np.exp(-beat/.056)
    env *= 1 - ramp(3.15, 3.7)
    hit *= env[:len(hit), None]
    x[:len(hit)] += (
        hit*1.32*10**(opening_db/20)
    )
    x = filt(np.tanh(x).T, 26, "high").T
    x *= 18546.795/32767
    mask = abs(x) > .82
    tail = (abs(x[mask])-.82)/.07
    x[mask] = np.sign(x[mask])*(
        .82 + .07*np.tanh(tail)
    )
    end = frame(END)/RATE
    x *= (1-ramp(end-1.35, end-.01))[:, None]
    if not np.isfinite(x).all():
        raise ValueError("Invalid mix")
    return np.rint(x*32767).astype("int16")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("output", type=Path)
    p.add_argument(
        "--impact-db", type=float, default=3
    )
    p.add_argument(
        "--drums", type=float, default=1
    )
    a = p.parse_args()
    audio = mix(a.impact_db, a.drums)
    with a.output.open("xb") as out:
        write(out, RATE, audio)
