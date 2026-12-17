"""Original oscillator orchestra."""

from functools import lru_cache

import numpy as np

from sounds import (
    clock, filt, gate, noise, sin, stereo
)
from score import END, RATE, frame, events

# Gain, attack, release, decay, pan, players
SECTIONS = [
    (1., .023, .062, 2.8, 52, 3),  # Horn
    (.68, .047, .125, 4.2, 80, 7), # Strings
    (.57, .003, .055, .09, 32, 1), # Pluck
    (.255, .105, .19, 7., 87, 5),  # Pad
    (.86, .018, .049, .202, 42, 3), # Cello
    (.94, .004, .078, .184, 62, 1), # Drum
    (.61, .016, .045, .29, 69, 3), # Brass
    (.29, .002, .15, .17, 96, 1),  # Harp
    (1.1, .042, .135, 2.85, 59, 2), # Bass
]
MODES = (
    1, 1.503, 2.011, 2.447, 2.939,
    3.32, 4.215
)


def bell(f, center, width):
    return np.exp(-.5*((f-center)/width)**2)


def harmonics(ch, f, h):
    u = h*f
    if ch in (0, 6):
        shape = .27 + .82*bell(u, 550, 220)
        shape += .24*bell(u, 880, 240)
        weight = {1: .84, 2: 1.44, 3: .62}
        shape *= weight.get(h, .39)
        exponent = -.3 if ch == 0 else -.17
        shape *= h**exponent
        cutoff = 2040 if ch == 0 else 2560
        return shape*np.exp(
            -(u/cutoff)**1.38
        )
    if ch in (2, 7):
        return np.sin(.82*h)*h**(-.98)
    if ch == 5:
        levels = [
            1, .62, .34, .25, .18, .14, .09
        ]
        return levels[h-1]
    body = .56 + .65*bell(u, 470, 165)
    body += .48*bell(u, 1030, 380)
    body += .78*bell(u, 2580, 615)
    body += .5*bell(u, 4020, 660)
    return body*h**(-.87)*np.exp(
        -(u/5200)**2
    )


def player(ch, f, t, rng, loc, bowed):
    cents = (9 if bowed else 4.1)*loc
    rate = rng.uniform(4.45, 6.12)
    grid = np.arange(0, t[-1]+.1, .085)
    drift = rng.normal(0, 1, len(grid))
    spread = 3.6 if bowed else 1.35
    cents += np.interp(t, grid, drift)*spread
    wobble = sin(rate*t+rng.random())
    depth = 9 if bowed else 3.3
    cents += wobble*(1-np.exp(-t/.12))*depth
    if ch in (0, 6):
        cents -= 28*np.exp(-t/.029)
    if ch == 5:
        cents += 124*np.exp(-t/.034)
    p = f*np.cumsum(np.exp2(cents/1200))/RATE
    offset = rng.random()
    p += offset if ch != 0 else loc*.083
    part = np.zeros_like(t)
    top = 7 if ch == 5 else min(
        24, int(7800/f)
    )
    for h in range(1, top+1):
        harmonic = h
        env = 1
        if ch == 5:
            harmonic = MODES[h-1]
            env = np.exp(-t*h**.72/.59)
        elif ch in (2, 7):
            harmonic *= 1+.000049*h*h
            env = np.exp(-t*h**.85/.34)
        elif ch in (0, 6):
            env = 1-np.exp(-t/(.007+.004*h))
            env *= 1+.24*np.exp(-t/.14)
        phase = rng.random()
        if ch == 0:
            phase = phase*.1+h*.12
        wave = sin(harmonic*p+phase)
        part += harmonics(ch, f, h)*env*wave
    return part*(1+.072*sin(
        t*rate+rng.random()
    ))


@lru_cache(maxsize=256)
def tone(ch, m, length):
    gain, a, r, decay, pan, n = SECTIONS[ch]
    f = 440*2**((m-69)/12)
    t = clock(length/RATE+r*6)
    rng = np.random.default_rng(m*100+ch)
    y = np.zeros((len(t), 2))
    pan = (pan-64)/62
    bowed = ch in (1, 3, 4, 8)
    for i in range(n):
        loc = (2*i-n+1)/max(1, n-1)
        part = player(
            ch, f, t, rng, loc, bowed
        )
        pos = np.clip(pan+.545*loc, -1, 1)
        y += stereo(part, pos)/np.sqrt(n)
    if bowed:
        rasp = noise(t, 820, 5400, rng)
        rasp *= .016+.035*np.exp(-t/.035)
        y += stereo(rasp, pan)
    env = gate(t, a, length/RATE, r)
    env *= np.exp(-t/decay)
    return gain*y*env[:, None]


def render():
    n = frame(END)
    y = np.zeros((n, 2))
    starts = {}
    for stop, on, ch, m, v in sorted(
        events()
    ):
        if on:
            if (ch, m) in starts:
                raise ValueError("Overlap")
            starts[ch, m] = stop, v
            continue
        start, vel = starts.pop((ch, m))
        voice = tone(ch, m, stop-start)
        k = min(n-start, len(voice))
        if k > 0:
            y[start:start+k] += (
                voice[:k]*(vel/100)**1.68
            )
    # Early reflections across the stage.
    wet = np.zeros_like(y)
    for delay, gain in [
        (.017, .124), (.032, .105),
        (.049, .080), (.076, .068),
        (.109, .055),
    ]:
        k = round(delay*RATE)
        wet[k:] += y[:-k, ::-1]*gain
    return filt((y+wet*1.4).T, 3700).T
