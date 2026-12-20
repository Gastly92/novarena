"""Render Glide layers and title hit."""

import sys
from pathlib import Path
import numpy as np
from scipy.signal import resample_poly

here = Path(__file__).resolve().parent
sys.path.insert(
    0, str(here.parent / "Vanguard")
)
from orchestra import render
from score import (
    BARS,
    END,
    RATE,
    STEP,
    frame,
)
from sounds import (
    clock,
    sin,
    gate,
    stereo,
    room,
    filt,
    drums,
    impact,
)
from menu_voice import voice

N = frame(END)
t = np.arange(N) / RATE
beat = t % (4 * STEP)


def ramp(a, b):
    u = np.clip((t - a) / (b - a), 0, 1)
    return u * u * (3 - 2 * u)


def put(bank, i, y, delay=0):
    a = frame(i) + round(delay * RATE)
    n = min(N - a, len(y))
    if n > 0:
        bank[a : a + n] += y[:n]


def bass(m, w):
    x = clock(w * STEP + 0.28)
    p = (
        440
        * 2 ** ((m - 69) / 12)
        * (
            x
            + 0.00059
            * (1 - np.exp(-x / 0.018))
        )
    )
    y = (
        sin(p)
        + 0.78 * sin(2 * p)
        + 0.31 * sin(3 * p)
        + 0.24
        * sin(4 * p)
        * np.exp(-x / 0.145)
    )
    y += 0.3 * sin(
        2 * p
        + 0.9
        * np.exp(-x / 0.14)
        * sin(2 * p)
    )
    return np.tanh(y * 1.18) * gate(
        x, 0.004, w * STEP, 0.042
    )


def key(m, w, pan):
    x = clock(w * STEP + 1)
    p = 440 * 2 ** ((m - 69) / 12) * x
    y = np.zeros((len(x), 2))
    for side in (-1, 1):
        q = p * (1 + side * 0.0026)
        a = sin(
            q
            + (
                0.18
                + 0.27 * np.exp(-x / 0.1)
            )
            * sin(q)
        )
        a += (
            0.46 * sin(q * 2)
            + 0.24 * sin(q * 3)
            + 0.085 * sin(q * 4)
        )
        a += 0.21 * sin(q * 0.5)
        env = gate(
            x, 0.013, w * STEP, 0.128
        ) * (
            0.51 + 0.49 * np.exp(-x / 0.205)
        )
        y += (
            stereo(
                a * env, pan + side * 0.45
            )
            * 0.5
        )
    return y


def echo(y, d, g):
    k = frame(d)
    z = np.zeros_like(y)
    z[k:] = y[:-k, ::-1] * g
    return z


def menu():
    low, pulse, top, bed = [
        np.zeros((N, 2)) for _ in range(4)
    ]
    for j in range(END // 16):
        b = j if j < 4 else (j - 4) % 8 + 4
        i = 16 * j
        rng = np.random.default_rng(53 + b)
        r, c = BARS[b]
        for k, up, w, v in [
            (0, 0, 2.65, 0.26),
            (3, 12, 1, 0.16),
            (6, 7, 1.45, 0.20),
            (8, 0, 2.68, 0.25),
            (11, 12, 0.9, 0.147),
            (14, 7, 1.3, 0.19),
        ]:
            if b in (7, 11) and k == 14:
                continue
            put(
                low,
                i + k,
                stereo(
                    bass(r + up, w) * v, 0
                ),
            )
        pitches = (
            [c[0], c[2] - 12, c[1], c[2]]
            if b % 2
            else [
                c[0],
                c[2] - 12,
                c[1],
                c[0] - 2,
            ]
        )
        if b in (3, 6, 10):
            pitches = [51, 46, 55, 53]
        if b == 11:
            pitches = [53, 48, 56, 60]
        for k, m in zip(
            [3, 6, 11, 14], pitches
        ):
            a, l = voice(m, rng)
            put(pulse, i + k, a * 0.86)
            put(pulse, i + k, l, 0.012)
        for m in c[:3]:
            put(
                bed,
                i,
                key(m, 13, 0.19) * 0.026,
            )
        # Soft pairs shadow the drum pulse.
        for k in (
            [2, 7, 10]
            if b % 2 == 0
            else [2, 10, 13]
        ):
            for m in c[:3]:
                put(
                    pulse,
                    i + k,
                    key(m, 0.74, -0.24)
                    * 0.030,
                )
        hook = {
            3: [
                (0, 63, 5.6),
                (6, 58, 4.4),
                (12, 60, 1.4),
                (14, 63, 1.35),
            ],
            4: [
                (0, 65, 4.7),
                (6, 60, 1.6),
                (8, 68, 4.2),
                (14, 67, 1.5),
            ],
            5: [
                (0, 65, 4),
                (6, 63, 1.2),
                (8, 61, 2.2),
                (12, 60, 2.6),
            ],
            6: [
                (3, 58, 2),
                (6, 63, 4.5),
                (12, 65, 2.5),
            ],
            7: [(0, 64, 5.2), (8, 60, 2.6)],
            8: [(6, 56, 1.3), (8, 60, 3.5)],
            9: [
                (2, 61, 2),
                (6, 60, 2.5),
                (12, 56, 2),
            ],
            10: [
                (0, 55, 3.5),
                (6, 58, 3.5),
                (12, 63, 2),
            ],
            11: [
                (0, 60, 5),
                (11, 56, 1.6),
                (14, 60, 1.3),
            ],
        }
        for k, m, w in hook.get(b, []):
            put(
                top,
                i + k,
                key(m, w, 0.02)
                * (
                    0.128
                    if b < 8
                    else 0.109
                ),
            )
            put(
                top,
                i + k,
                key(m - 12, w, -0.14)
                * 0.053,
            )
    high = top + bed + pulse
    return (
        low,
        bed,
        pulse + echo(pulse, 3, 0.098),
        top + echo(top, 3, 0.20),
        room(high) * 0.18,
    )


dry = render()
orch = filt(dry.T, 102, "high").T
orch *= 0.165 / np.std(
    orch[RATE // 2 : RATE * 37 // 2]
)
orch += 0.16 * room(orch)
orch *= (
    0.65
    + 0.4 * ramp(0, 0.73)
    - 0.105 * np.exp(-beat / 0.07)
)[:, None]
shared = (
    drums()
    * (0.68 + 0.21 * ramp(0, 1.875))[
        :, None
    ]
)
hit = impact()
hit *= (1 - 0.35 * np.exp(-beat / 0.056))[
    : len(hit), None
] * (1 - ramp(3.15, 3.7))[: len(hit), None]
low, bed, pulse, top, reverb = menu()
strike = hit * 1.32 * 10 ** (3 / 20) / 1.58
shared[: len(hit)] += strike
ps = filt(pulse.T, 530).T
ks = filt(top.T, 800).T
duck = (1 - 0.31 * np.exp(-beat / 0.071))[
    :, None
]
parts = [
    shared,
    orch,
    filt(orch.T, 285).T,
    low * duck,
    (bed + reverb + ps) * duck,
    (pulse - ps) * duck,
    ks * duck,
    (top - ks) * duck,
]


def save(i, samples):
    assert abs(samples).max() < 2
    pcm = np.rint(samples * 16384).astype(
        "<i2"
    )
    path = here / "Layers" / f"{i}.pcm"
    if "--check" in sys.argv:
        if (
            pcm.tobytes()
            != path.read_bytes()
        ):
            raise ValueError(path)
    else:
        pcm.tofile(path)


save(
    8,
    resample_poly(strike, 320, 441, axis=0)
)
for i, y in enumerate(parts):
    # Join after the downbeat.
    z = resample_poly(
        y[: 24 * RATE], 320, 441, axis=0
    )
    k = 736000
    w = np.linspace(0, 1, 8000)[:, None]
    w = w * w * (3 - 2 * w)
    z[k - 8000 : k] += w * (
        z[k - 488000 : k - 480000]
        - z[k - 8000 : k]
    )
    save(i, z[:k])
