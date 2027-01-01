#!/usr/bin/env python3
"""Makes Moly's own sounds out of plain sine waves. Nothing recorded, nothing licensed.

    python3 design-system/scripts/make_sounds.py

collect.wav      Today's Hearts are collected: a soft pop, and four rising notes of a music box.
celebrate.wav    A whole week, or something unlocked: the same tune goes on, and ends in a chord.
achievement.wav  An achievement: three warm horns climb, ta-ta-daaa, and a sparkle runs up behind them.
"""
import array
import math
import pathlib
import random
import wave

RATE = 44100
OUT = pathlib.Path(__file__).resolve().parents[2] / 'mobile/assets/sounds'

# How a music box rings: what sounds along with each note, how loud, and how soon it is gone.
PARTIALS = ((1.0, 1.0, 1.0), (2.0, 0.34, 0.62), (3.01, 0.13, 0.36), (5.43, 0.07, 0.16))
E4, GS4, B4 = 329.63, 415.30, 493.88
E5, FS5, GS5, A5, B5, CS6, E6, FS6, GS6, B6, CS7, E7 = (
    659.26, 739.99, 830.61, 880.0, 987.77, 1108.73, 1318.51, 1479.98, 1661.22, 1975.53, 2217.46, 2637.02)


def note(track, at, pitch, loud, rings):
    """One tine, struck at [at] seconds."""
    start = int(at * RATE)
    for i in range(min(int(rings * 4.5 * RATE), len(track) - start)):
        t = i / RATE
        rise = min(1.0, t / 0.004)  # no click at the beginning
        track[start + i] += loud * rise * sum(
            part * math.exp(-t / (rings * lasts)) * math.sin(2 * math.pi * pitch * ratio * t)
            for ratio, part, lasts in PARTIALS)


def pop(track, at, loud):
    """A small bubble: a low note that jumps up and is gone."""
    start, phase = int(at * RATE), 0.0
    for i in range(int(0.09 * RATE)):
        t = i / RATE
        phase += 2 * math.pi * (240 + 520 * (t / 0.09) ** 0.6) / RATE
        track[start + i] += loud * math.sin(math.pi * t / 0.09) ** 2 * math.sin(phase)


def horn(track, at, pitch, loud, lasts):
    """A warm horn, and a second one that is the least bit out of tune. Its bright part fades first, as breath does."""
    start = int(at * RATE)
    for i in range(min(int((lasts + 0.5) * RATE), len(track) - start)):
        t = i / RATE
        swell = min(1.0, t / 0.014) * (0.78 + 0.22 * math.exp(-t / 0.06))
        gone = math.exp(-max(0.0, t - lasts) / 0.09) * math.exp(-t / (lasts * 2.6))
        bright = 0.35 + 0.65 * math.exp(-t / 0.16)
        # A few beats in a second at most, however high it is. More would sound like a tremble.
        for apart, share in ((-0.5, 0.7), (0.8, 0.3)):
            turn = 2 * math.pi * (pitch + apart) * t
            track[start + i] += loud * share * swell * gone * sum(
                math.sin(turn * n) / n ** 1.25 * (1 if n == 1 else bright ** (n - 1)) for n in range(1, 7))


def glitter(track, at, loud, rings):
    """Something like a very small cymbal. Always the same one."""
    any_, before, start = random.Random(7), 0.0, int(at * RATE)
    for i in range(min(int(rings * 5 * RATE), len(track) - start)):
        now = any_.uniform(-1, 1)
        track[start + i] += loud * (now - before) * 0.5 * min(1.0, i / 90) * math.exp(-i / RATE / rings)
        before = now


def room(track):
    """A little air around it: a few quiet echoes, each one softer."""
    dry = track[:]
    for delay, loud in ((0.031, 0.20), (0.053, 0.15), (0.083, 0.11), (0.127, 0.07)):
        shift = int(delay * RATE)
        for i in range(shift, len(track)):
            track[i] += dry[i - shift] * loud


def save(name, track, peak):
    room(track)
    fade = int(0.12 * RATE)
    for i in range(fade):
        track[-1 - i] *= i / fade
    top = max(map(abs, track))
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / name), 'wb') as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(array.array('h', (round(v / top * peak * 32767) for v in track)).tobytes())


def collect():
    track = [0.0] * int(1.15 * RATE)
    pop(track, 0, 0.5)
    for at, pitch, loud, rings in ((0.04, E5, 0.62, 0.16), (0.11, GS5, 0.66, 0.17), (0.18, B5, 0.72, 0.19), (0.26, E6, 0.9, 0.27)):
        note(track, at, pitch, loud, rings)
    note(track, 0.34, B6, 0.16, 0.18)
    note(track, 0.40, E7, 0.12, 0.16)
    save('collect.wav', track, 0.62)


def celebrate():
    track = [0.0] * int(2.1 * RATE)
    pop(track, 0, 0.5)
    for at, pitch, loud, rings in ((0.04, E5, 0.6, 0.17), (0.13, GS5, 0.62, 0.18), (0.22, B5, 0.66, 0.2), (0.31, E6, 0.78, 0.24),
                                   (0.49, CS6, 0.56, 0.22), (0.58, E6, 0.66, 0.24)):
        note(track, at, pitch, loud, rings)
    for pitch, loud in ((E5, 0.34), (B5, 0.4), (E6, 0.5), (GS6, 0.66)):
        note(track, 0.72, pitch, loud, 0.38)
    for i, pitch in enumerate((B6, E7, B6, E7)):
        note(track, 0.86 + i * 0.09, pitch, 0.13 - i * 0.02, 0.18)
    save('celebrate.wav', track, 0.66)


def achievement():
    track = [0.0] * int(2.0 * RATE)
    for at, chord, lasts in ((0.0, (E5, GS5, B5), 0.09), (0.15, (FS5, A5, CS6), 0.09), (0.31, (GS5, B5, E6), 0.62)):
        for pitch, loud in zip(chord, (0.22, 0.25, 0.42)):
            horn(track, at, pitch, loud, lasts)
        note(track, at, chord[-1] * 2, 0.16, 0.14)
    for pitch, loud in ((E4, 0.17), (B4, 0.14)):
        horn(track, 0.31, pitch, loud, 0.6)
    glitter(track, 0.31, 0.22, 0.16)
    for i, pitch in enumerate((B5, CS6, E6, FS6, GS6, B6, CS7, E7)):
        note(track, 0.56 + i * 0.055, pitch, 0.2 + 0.02 * i, 0.17)
    for pitch, loud in ((GS6, 0.2), (B6, 0.2), (E7, 0.26)):
        note(track, 1.06, pitch, loud, 0.3)
    glitter(track, 1.06, 0.1, 0.12)
    save('achievement.wav', track, 0.68)


collect()
celebrate()
achievement()
