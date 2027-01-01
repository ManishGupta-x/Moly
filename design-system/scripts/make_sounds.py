#!/usr/bin/env python3
"""Makes Moly's own sounds out of plain sine waves. Nothing recorded, nothing licensed.

    python3 design-system/scripts/make_sounds.py

collect.wav    Hearts are collected: a soft pop, and four rising notes of a music box.
celebrate.wav  A whole week, an achievement, something unlocked: the same tune goes on, and ends in a chord.
"""
import array
import math
import pathlib
import wave

RATE = 44100
OUT = pathlib.Path(__file__).resolve().parents[2] / 'mobile/assets/sounds'

# How a music box rings: what sounds along with each note, how loud, and how soon it is gone.
PARTIALS = ((1.0, 1.0, 1.0), (2.0, 0.34, 0.62), (3.01, 0.13, 0.36), (5.43, 0.07, 0.16))
E5, GS5, B5, CS6, E6, GS6, B6, E7 = 659.26, 830.61, 987.77, 1108.73, 1318.51, 1661.22, 1975.53, 2637.02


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


collect()
celebrate()
