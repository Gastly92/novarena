"""Vanguard. One step is a sixteenth."""

BPM = 128
RATE = 44100
STEP = 60 / BPM / 4
INTRO = 64
LOOP = 128
PASSES = 3
END = INTRO + LOOP * PASSES


def frame(step):
    return round(step * STEP * RATE)


# Chord tones from low to high.
F = (53, 56, 60, 65)
DB = (49, 53, 56, 60)
EB = (51, 55, 58, 63)
BARS = [
    (29, F),
    (25, DB),
    (32, (51, 56, 60, 63)),
    (27, (51, 55, 58, 65)),
    (29, F),
    (25, DB),
    (27, EB),
    (24, (48, 52, 55, 60)),
    (29, F),
    (25, DB),
    (27, EB),
    (29, F),
]

# Onset, MIDI pitch, length in steps.
THEME = [
    (0, 65, 5.5),
    (6, 63, 1.8),
    (8, 60, 3),
    (12, 56, 3.8),
    (16, 58, 6),
    (22, 60, 2),
    (24, 61, 5),
    (30, 60, 1.8),
    (32, 63, 5.7),
    (38, 68, 5.5),
    (44, 67, 2),
    (46, 65, 2),
    (48, 63, 6),
    (54, 58, 4),
    (60, 60, 2),
    (62, 63, 2),
    (64, 65, 5.6),
    (70, 60, 2),
    (72, 68, 5.5),
    (78, 67, 2),
    (80, 65, 6),
    (86, 63, 2),
    (88, 61, 3.5),
    (92, 60, 3.5),
    (96, 58, 5.5),
    (102, 63, 5.5),
    (108, 65, 3.5),
    (112, 64, 7),
    (120, 60, 3),
    (124, 55, 2),
    (126, 60, 2),
    (128, 65, 5.5),
    (134, 68, 2),
    (136, 72, 6),
    (142, 70, 2),
    (144, 68, 4),
    (148, 65, 4),
    (152, 61, 4),
    (156, 65, 3),
    (160, 67, 6),
    (166, 63, 2),
    (168, 58, 3),
    (172, 63, 3.5),
    (176, 65, 10),
]

# Lead time in ms for synth attacks.
EARLY = [45, 50, 15, 40, 40, 15, 15, 15, 50]


def notes():
    for i, m, w in THEME:
        yield i, 0, m, .998*w, 101
        high = i >= 128 and m <= 68
        pitch = m + 12 if high else m
        vel = 76 if i < INTRO else 92
        yield i, 1, pitch, .998*w, vel

    for bar, (bass, chord) in enumerate(
        BARS
    ):
        j = bar * 16
        for m in chord:
            yield j, 3, m, 15.8, 72
        yield j, 8, bass, 15.72, 86
        if bar < 11:
            pattern = [0,2,1,2,0,2,3,2]
            for i, k in enumerate(pattern):
                t = j + 2*i
                v = 84 if i % 2 else 98
                yield t, 2, chord[k], 1.2, v
                up = 19 if i in (3,6) else 12
                v = 88 if i % 2 else 108
                yield t, 4, bass+up, 1.42, v
                if bar >= 8 and i % 2 == 0:
                    m = chord[3-k] + 12
                    yield t+1, 7, m, 1.5, 76
        if bar in (4, 5):
            continue
        hits = [0] if bar == 11 else [0,6,10]
        for i in hits:
            v = 74 if i else 105
            yield j+i, 5, bass+12, 3, v
            for m in chord[::2]:
                v = 60 if i else 76
                yield j+i, 6, m-12, 2, v


def events():
    for i, ch, m, w, v in notes():
        # Round once on the recording grid.
        t = (i+64)*STEP - EARLY[ch]/1000
        start = round(t*RATE) - frame(64)
        count = PASSES if i >= INTRO else 1
        for n in range(count):
            a = max(0, start+n*frame(LOOP))
            b = start+n*frame(LOOP)+frame(w)
            # Skip fully clipped notes.
            if b <= a:
                continue
            yield a, 1, ch, m, v
            yield b, 0, ch, m, 0
