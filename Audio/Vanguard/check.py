"""Regression check for the v17 preset."""

import hashlib
import argparse
from pathlib import Path
import subprocess

import numpy as np
from scipy.io.wavfile import read

from score import (
    END, INTRO, LOOP, RATE, events, frame
)

GOLD = "Novarena-Vanguard-v17.mp3"


def require(ok, why):
    if not ok:
        raise SystemExit(why)


def approved(mp3):
    digest = hashlib.sha256(
        mp3.read_bytes()
    ).hexdigest()
    require(
        digest == (
            "922a11f22b0742110813fd90fd1efae2"
            "b8511ef79e897b946f37fe4aba7f47c7"
        ),
        "Approved preview changed",
    )
    data = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i",
        str(mp3), "-f", "f32le", "-"
    ])
    ref = np.frombuffer(data, "<f4")
    return ref.reshape(-1, 2)


def check(path):
    ref = approved(Path(__file__).with_name(
        GOLD
    ))
    rate, pcm = read(path)
    require(rate == RATE, "Wrong rate")
    require(pcm.dtype == np.int16, "PCM16")
    shape = (frame(END), 2)
    require(
        pcm.shape == shape == (2315250, 2),
        "Wrong duration or channels",
    )
    x = pcm.astype(float)/32768
    require(np.max(abs(x)) < .99, "Peaks")
    horns = {
        t for t, on, ch, m, v in events()
        if on and ch == 0
    }
    require(0 in horns, "Late horn")
    for i in range(INTRO, END, LOOP):
        t = frame(i)
        require(
            any(t-2500 <= h <= t
                for h in horns),
            "Missing horn at loop",
        )
        jump = abs(x[t]-x[t-1]).max()
        require(jump < .1, "Seam transient")
    require(ref.shape == shape, "MP3")
    for i in range(0, END, 4):
        s = slice(frame(i), frame(i+4))
        error = f"Beat {i//4+1} differs"
        level = np.std(ref[s])
        ratio = np.std(x[s])/level
        db = 20*np.log10(ratio + 1e-12)
        require(abs(db) < .7, error)
        diff = np.std(x[s]-ref[s])
        require(diff < .16*level, error)
    print("Vanguard v17 checks passed")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("wav")
    check(p.parse_args().wav)
