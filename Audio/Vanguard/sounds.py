"""Original percussion and title impact."""

import numpy as np
from scipy.signal import (
    butter, fftconvolve, sosfilt
)

from score import (
    END, INTRO, LOOP, RATE, frame
)


def clock(seconds):
    n = round(seconds * RATE)
    return np.arange(n) / RATE


def sin(cycles):
    return np.sin(2 * np.pi * cycles)


def filt(x, freq, kind="low"):
    sos = butter(
        2, freq, kind, fs=RATE, output="sos"
    )
    return sosfilt(sos, x)


def noise(t, low, high, rng):
    x = rng.normal(size=t.size)
    y = filt(x, [low, high], "bandpass")
    return y / np.std(y)


def gate(t, attack, hold, release):
    a = 1 - np.exp(-t / attack)
    return a * np.exp(
        -np.maximum(0, t - hold) / release
    )


def stereo(y, pan):
    return y[:, None] * np.sqrt(
        [1 - pan, 1 + pan]
    )


def kick():
    t = clock(.45)
    p = 51*t + 2.5*(1-np.exp(-t/.04))
    p += .325*(1-np.exp(-t/.004))
    y = sin(p) + .44*sin(2*p)*np.exp(-t/.052)
    y += .17*sin(3*p)*np.exp(-t/.028)
    rng = np.random.default_rng(53)
    tick = noise(t, 1050, 5900, rng)
    y += .23*tick*np.exp(-t/.006)
    body = np.tanh(2*y*np.exp(-t/.108))
    return body*gate(t, .00045, .135, .043)


def drums():
    bar = np.zeros((frame(END), 2))
    hit = stereo(kick(), 0)*.88
    for i in range(END//4):
        s = 4*i
        if s >= INTRO:
            s = INTRO + (s-INTRO) % LOOP
        gain = 1 if s % 16 == 0 else .91
        if 64 <= s < 96:
            gain = 1
        if s >= 180:
            gain = .92
        a = frame(i*4)
        bar[a:a+len(hit)] += hit*gain

    t = clock(.68)
    p = 116*t + .9*(1-np.exp(-t/.03))
    y = np.tanh(1.4*sin(p))*np.exp(-t/.093)
    tom = .132*filt(y, 550)
    for s in range(END):
        pos = s if s < INTRO else (
            INTRO + (s-INTRO) % LOOP
        )
        if pos in (
            61, 63, 123, 126, 127, 174, 175
        ):
            a = frame(s)
            pan = -.26 if s % 2 else .26
            bar[a:a+len(tom)] += stereo(
                tom, pan
            )
    return bar


def impact():
    t = clock(3.7)
    phase = t + .018*(1-np.exp(-t/.082))
    phase += .0014*(1-np.exp(-t/.005))
    phase *= 440 * 2**((29-69)/12)
    env = gate(t, .004, 1.48, .32)
    env *= .88 + .12*np.exp(-t/.6)
    center = 3.5 + 4.9*np.exp(-t/.66)
    out = np.zeros((len(t), 2))
    for side in (-1, 1):
        p = phase * (1 + side*.00043)
        y = sin(p) + 1.39*sin(2*p)
        y += .65*sin(3*p) + .54*sin(4*p)
        y += .14*sin(5*p)
        mod = 1.04*np.exp(-t/.57)*sin(2*p)
        y += .42*sin(2*p + mod)
        y += .28*sin(6*p)*np.exp(-t/.75)
        ring = sum(
            sin(p*k) * np.exp(
                -((k-center)/1.65)**2
            )
            for k in range(2, 11)
        )
        tone = np.tanh(.53*y + .54*ring)
        out += stereo(
            filt(tone, 560)*env, side*.5
        )
    return out*.89*.61


def room(x):
    rng = np.random.default_rng(53)
    # Freeze v16's noise stream offset.
    rng.bit_generator.advance(4911658)
    t = clock(1.55)
    wet = np.zeros_like(x)
    for ch in (0, 1):
        ir = noise(t, 440, 6350, rng)
        ir *= np.exp(-t/.26)*(t>.022)
        ir /= np.linalg.norm(ir)
        y = fftconvolve(x[:, ch], ir)
        wet[:, ch] = y[:len(x)]
        tail = y[len(x):]
        wet[:len(tail), ch] += tail
    return wet
