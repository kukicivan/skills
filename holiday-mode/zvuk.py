#!/usr/bin/env python3
"""Napravi zvuk.wav: kratka vesela melodija na zvončićima, računata ovdje, bez tuđih snimaka."""
import array, math, wave
from pathlib import Path

RATE = 44100
NOTE = [(0.00, 784), (0.13, 988), (0.26, 1175), (0.39, 1568), (0.62, 1319), (0.75, 1568), (0.75, 1175), (0.75, 784)]  # sekunda, Hz
DUZINA = 2.3
BOJA = [(1, 1.0, 3.2), (2, 0.35, 5.0), (3.01, 0.18, 8.0), (5.4, 0.07, 14.0)]  # koliko puta viši ton, jačina, brzina gašenja

zbir = [0.0] * int(RATE * DUZINA)
for pocetak, hz in NOTE:
    od = int(pocetak * RATE)
    for i in range(len(zbir) - od):
        t = i / RATE
        zbir[od + i] += min(t / 0.004, 1) * sum(j * math.exp(-g * t) * math.sin(2 * math.pi * hz * k * t) for k, j, g in BOJA)
kraj = int(0.25 * RATE)  # tiho gašenje, da zvučnik ne „pukne”
for i in range(kraj):
    zbir[-1 - i] *= i / kraj
vrh = max(map(abs, zbir))
with wave.open(str(Path(__file__).parent / "zvuk.wav"), "wb") as w:
    w.setparams((1, 2, RATE, 0, "NONE", ""))
    w.writeframes(array.array("h", (int(x / vrh * 0.5 * 32767) for x in zbir)).tobytes())
