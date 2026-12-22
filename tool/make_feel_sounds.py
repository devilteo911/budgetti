#!/usr/bin/env python3
"""Synthesises the five clicks of `Feel` (lib/core/feel.dart) into
android/app/src/main/res/raw/feel_*.wav, so the sounds are reproducible and carry
no licence: a burst of noise (the hit) plus a few damped sines (the body).

    python3 tool/make_feel_sounds.py

Phone speakers say little below ~300 Hz, so the bodies sit between 240 Hz and a
few kHz. Tune a click by changing its row, rerun, listen on the phone."""

import math
import random
import struct
import wave
from pathlib import Path

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "android/app/src/main/res/raw"

# name: (length ms, noise decay ms, noise level, [(Hz, decay ms, level)], peak)
CLICKS = {
    # a mark of the scale passing: the lightest, highest tick
    "feel_scrub": (10, 0.6, 0.6, [(2800, 1.4, 0.7), (4600, 0.9, 0.3)], 0.30),
    # a notch of a rotary switch: crisp, with a little wooden body
    "feel_detent": (24, 0.9, 0.5, [(1250, 3.2, 0.8), (2400, 1.8, 0.4)], 0.50),
    # a thumb settling in its place: rounder and lower
    "feel_land": (42, 1.4, 0.3, [(520, 8.0, 0.9), (1300, 3.5, 0.4)], 0.50),
    # the end of the travel: a dull knock
    "feel_stop": (75, 2.0, 0.25, [(240, 15.0, 1.0), (700, 7.0, 0.5)], 0.65),
    # the coin in its slot: a knock with a short ring of metal over it
    "feel_coin": (110, 1.2, 0.3, [(420, 10.0, 0.8), (3150, 22.0, 0.3), (5230, 14.0, 0.18)], 0.55),
}


def render(ms, noise_ms, noise_level, tones, peak):
    rng = random.Random(7)  # the same noise every run
    n = int(RATE * ms / 1000)
    out = []
    for i in range(n):
        t = i / RATE
        v = noise_level * rng.uniform(-1, 1) * math.exp(-t / (noise_ms / 1000))
        for hz, decay_ms, level in tones:
            v += level * math.sin(2 * math.pi * hz * t) * math.exp(
                -t / (decay_ms / 1000)
            )
        out.append(v)
    # 1 ms fade-out so the file never ends on a step, then to the peak
    fade = int(RATE * 0.001)
    for i in range(fade):
        out[n - 1 - i] *= i / fade
    top = max(abs(v) for v in out) or 1
    return [v / top * peak for v in out]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, spec in CLICKS.items():
        samples = render(*spec)
        with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes(
                b"".join(struct.pack("<h", int(v * 32767)) for v in samples)
            )
        print(f"{name}.wav  {spec[0]} ms  peak {spec[4]}")


if __name__ == "__main__":
    main()
