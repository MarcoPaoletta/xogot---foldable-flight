#!/usr/bin/env python3
"""Synthesizes every sound of Foldable Flight (music and effects) from scratch.

Run from the project root:  python3 -E -P tools/make_audio.py
Needs only the standard library. Output: assets/audio/*.wav (compressed to QOA on import)

Music loops are written circularly: note tails and reverb wrap around to the start,
so each track loops with no seam.
"""
import math
import os
import random
import struct
import sys
import wave
from array import array

SR = 32000
OUT = "assets/audio"
TAU = math.tau
rnd = random.Random(20261221)


def hz(midi):
    return 440.0 * 2.0 ** ((midi - 69) / 12.0)


def note(name):
    """'C4' -> 60, 'F#3' -> 54."""
    steps = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
    n = steps[name[0]]
    rest = name[1:]
    if rest[0] == "#":
        n += 1
        rest = rest[1:]
    elif rest[0] == "b":
        n -= 1
        rest = rest[1:]
    return n + 12 * (int(rest) + 1)


def silence(seconds):
    return array("d", bytes(8 * int(seconds * SR)))


# ------------------------------------------------------------------ instruments

_cache = {}


def cached(fn):
    def wrap(*args):
        key = (fn.__name__,) + args
        if key not in _cache:
            _cache[key] = fn(*args)
        return _cache[key]
    return wrap


@cached
def pluck(midi, dur, bright):
    """Karplus Strong string: ukulele when bright, pizzicato when dull and short."""
    f = hz(midi)
    period = SR / f
    n = int(period)
    frac = period - n
    ring = [rnd.uniform(-1, 1) for _ in range(n)]
    prev = 0.0
    for i in range(n):  # soften the pick
        prev = prev + (ring[i] - prev) * bright
        ring[i] = prev
    mean = sum(ring) / n
    ring = [v - mean for v in ring]
    total = int(dur * SR)
    out = silence(dur)
    decay = 0.001 ** (1.0 / (f * dur))
    idx = 0
    last = ring[-1]
    apc = (1 - frac) / (1 + frac)
    ax = ay = 0.0
    for i in range(total):
        cur = ring[idx]
        avg = 0.5 * (cur + last) * decay
        last = cur
        y = apc * avg + ax - apc * ay  # fractional delay keeps it in tune
        ax, ay = avg, y
        ring[idx] = y
        out[i] = cur
        idx += 1
        if idx >= n:
            idx = 0
    peak = max(abs(v) for v in out) or 1.0
    fade = int(0.02 * SR)
    for i in range(total):
        out[i] /= peak
    for i in range(min(int(0.002 * SR), total)):  # no click on the pick
        out[i] *= i / (0.002 * SR)
    for i in range(min(fade, total)):
        out[total - 1 - i] *= i / fade
    return out


@cached
def partials(midi, dur, spec, attack):
    """Additive tone. spec is a tuple of (ratio, amplitude, decay seconds)."""
    f = hz(midi)
    total = int(dur * SR)
    out = silence(dur)
    atk = max(1, int(attack * SR))
    for ratio, amp, tau in spec:
        if f * ratio > SR * 0.45:
            continue
        w = TAU * f * ratio / SR
        k = 2.0 * math.cos(w)
        s1, s2 = math.sin(-w), math.sin(-2 * w)
        env = amp
        mul = math.exp(-1.0 / (tau * SR))
        for i in range(total):
            s0 = k * s1 - s2
            s2, s1 = s1, s0
            out[i] += s0 * env
            env *= mul
    for i in range(min(atk, total)):
        out[i] *= i / atk
    fade = min(total, int(0.03 * SR))
    for i in range(fade):
        out[total - 1 - i] *= i / fade
    return out


BELL = ((1.0, 1.0, 0.55), (2.76, 0.32, 0.16), (5.40, 0.12, 0.07), (8.93, 0.05, 0.04))
PIANO = ((1.0, 1.0, 1.3), (2.001, 0.42, 0.85), (3.004, 0.2, 0.55), (4.01, 0.1, 0.36), (5.02, 0.055, 0.25), (6.04, 0.03, 0.18))


def bell(midi, dur=1.4):
    return partials(midi, dur, BELL, 0.003)


def piano(midi, dur=2.4):
    return partials(midi, dur, PIANO, 0.006)


@cached
def bowed(midi, dur, attack, release):
    """A small string section: three detuned saws through two soft low passes."""
    f = hz(midi)
    total = int((dur + release) * SR)
    out = silence(dur + release)
    phases = [rnd.random() for _ in range(3)]
    incs = [f * d / SR for d in (0.997, 1.0, 1.0035)]
    a = 1.0 - math.exp(-TAU * min(f * 3.2, 4200.0) / SR)
    l1 = l2 = 0.0
    for i in range(total):
        t = i / SR
        vib = 1.0 + 0.0028 * math.sin(TAU * 5.3 * t) * min(1.0, t / 0.6)
        v = 0.0
        for k in range(3):
            phases[k] = (phases[k] + incs[k] * vib) % 1.0
            v += 2.0 * phases[k] - 1.0
        l1 += (v / 3.0 - l1) * a
        l2 += (l1 - l2) * a
        env = min(1.0, t / attack) if t < dur else max(0.0, 1.0 - (t - dur) / release)
        out[i] = l2 * env
    return out


@cached
def flute(midi, dur):
    f = hz(midi)
    total = int((dur + 0.18) * SR)
    out = silence(dur + 0.18)
    ph = 0.0
    breath = 0.0
    for i in range(total):
        t = i / SR
        vib = 1.0 + 0.006 * math.sin(TAU * 5.0 * t) * min(1.0, max(0.0, t - 0.15) / 0.3)
        ph += TAU * f * vib / SR
        breath += (rnd.uniform(-1, 1) - breath) * 0.25
        env = min(1.0, t / 0.07) * (1.0 if t < dur else max(0.0, 1.0 - (t - dur) / 0.18))
        out[i] = (math.sin(ph) + 0.18 * math.sin(2 * ph) + 0.05 * math.sin(3 * ph) + breath * 0.06) * env
    return out


def noise_burst(dur, lo, hi, attack=0.002, curve=3.0, seed=None):
    """Band passed noise with a decaying envelope."""
    r = random.Random(seed) if seed is not None else rnd
    total = int(dur * SR)
    out = silence(dur)
    a_hi = 1.0 - math.exp(-TAU * hi / SR)
    a_lo = 1.0 - math.exp(-TAU * lo / SR)
    l1 = l2 = low = 0.0
    atk = max(1, int(attack * SR))
    for i in range(total):
        v = r.uniform(-1, 1)
        l1 += (v - l1) * a_hi
        l2 += (l1 - l2) * a_hi
        low += (l2 - low) * a_lo
        env = min(1.0, i / atk) * (1.0 - i / total) ** curve
        out[i] = (l2 - low) * env
    return out


def sweep(dur, f0, f1, curve=2.0, vib=0.0, vib_rate=0.0, harmonics=((1, 1.0),), attack=0.004):
    total = int(dur * SR)
    out = silence(dur)
    ph = 0.0
    atk = max(1, int(attack * SR))
    for i in range(total):
        u = i / total
        f = f0 * (f1 / f0) ** u
        if vib:
            f *= 1.0 + vib * math.sin(TAU * vib_rate * i / SR) * (1.0 - u * 0.5)
        ph += TAU * f / SR
        env = min(1.0, i / atk) * (1.0 - u) ** curve
        out[i] = sum(amp * math.sin(ph * h) for h, amp in harmonics) * env
    return out


def thump(f0=130.0, f1=50.0, dur=0.22):
    return sweep(dur, f0, f1, 2.6)


# ------------------------------------------------------------------ mixing

class Mix:
    def __init__(self, seconds, loop=True):
        self.n = int(seconds * SR)
        self.loop = loop
        self.l = array("d", bytes(8 * self.n))
        self.r = array("d", bytes(8 * self.n))

    def add(self, buf, at, gain=1.0, pan=0.0):
        """pan -1 left, 1 right. In a loop the tail wraps to the start."""
        gl = gain * math.cos((pan + 1) * math.pi / 4)
        gr = gain * math.sin((pan + 1) * math.pi / 4)
        start = int(at * SR)
        n, left, right = self.n, self.l, self.r
        if self.loop:
            j = start % n
            for v in buf:
                left[j] += v * gl
                right[j] += v * gr
                j += 1
                if j == n:
                    j = 0
        else:
            for i in range(min(len(buf), n - start)):
                left[start + i] += buf[i] * gl
                right[start + i] += buf[i] * gr

    def reverb(self, wet=0.18, size=1.0):
        for ch, offset in ((self.l, 0), (self.r, 23)):
            dry = array("d", ch)
            acc = array("d", bytes(8 * self.n))
            for delay, fb in ((1557, 0.78), (1617, 0.77), (1491, 0.79), (1422, 0.80)):
                d = int(delay * size) + offset
                line = [0.0] * d
                k = 0
                damp = 0.0
                for rep in range(2 if self.loop else 1):  # first pass fills the tail
                    for i in range(self.n):
                        y = line[k]
                        damp += (y - damp) * 0.55
                        line[k] = dry[i] + damp * fb
                        k += 1
                        if k == d:
                            k = 0
                        if rep == (1 if self.loop else 0):
                            acc[i] += y * 0.25
            for i in range(self.n):
                ch[i] = dry[i] * (1.0 - wet * 0.3) + acc[i] * wet


def write(name, channels, peak=0.89):
    top = max(max(abs(v) for v in c) for c in channels) or 1.0
    scale = peak / top * 32767
    n = len(channels[0])
    frames = array("h", bytes(2 * n * len(channels)))
    for c, data in enumerate(channels):
        frames[c::len(channels)] = array("h", (int(v * scale) for v in data))
    if sys.byteorder == "big":
        frames.byteswap()
    out = os.path.join(OUT, name + ".wav")
    with wave.open(out, "wb") as w:
        w.setnchannels(len(channels))
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(frames.tobytes())
    print("%-14s %6.1f s  %5d KB" % (name, n / SR, os.path.getsize(out) // 1024))


def mono(name, parts, seconds, peak=0.8):
    """A one shot built from (buffer, start, gain) parts."""
    out = silence(seconds)
    for buf, at, gain in parts:
        s = int(at * SR)
        for i in range(min(len(buf), len(out) - s)):
            out[s + i] += buf[i] * gain
    fade = min(len(out), int(0.012 * SR))
    for i in range(fade):
        out[len(out) - 1 - i] *= i / fade
    write(name, [out], peak)


# ------------------------------------------------------------------ music

def chord(name):
    shapes = {
        "C": ["G4", "C4", "E4", "C5"], "G": ["G4", "D4", "G4", "B4"], "Am": ["A4", "C4", "E4", "A4"],
        "F": ["A4", "C4", "F4", "A4"], "Em": ["G4", "E4", "G4", "B4"], "Dm": ["A4", "D4", "F4", "A4"],
    }
    return [note(x) for x in shapes[name]]


ROOTS = {"C": "C2", "G": "G2", "Am": "A2", "F": "F2", "Em": "E2", "Dm": "D2", "D": "D2", "A": "A1", "Bm": "B1",
         "F#m": "F#2", "Bb": "Bb1", "Gm": "G2"}
TRIADS = {
    "D": ("D4", "F#4", "A4"), "A": ("C#4", "E4", "A4"), "Bm": ("D4", "F#4", "B4"), "G": ("D4", "G4", "B4"),
    "Em": ("E4", "G4", "B4"), "F#m": ("C#4", "F#4", "A4"),
    "F": ("F3", "A3", "C4"), "C": ("E3", "G3", "C4"), "Dm": ("F3", "A3", "D4"), "Bb": ("F3", "Bb3", "D4"),
    "Gm": ("G3", "Bb3", "D4"), "Am": ("E3", "A3", "C4"),
}


def line(mix, instrument, bar_start, beat, text, gain, pan=0.0):
    """'E5:1 G5:0.5 -:0.5' placed from the start of a bar. '-' rests."""
    t = bar_start
    for token in text.split():
        name, length = token.split(":")
        if name != "-":
            mix.add(instrument(note(name), float(length) * beat), t, gain * rnd.uniform(0.9, 1.0), pan)
        t += float(length) * beat


def music_island():
    beat = 60.0 / 92.0
    bar = beat * 4
    chords = ["C", "G", "Am", "F", "C", "G", "F", "G",
              "Am", "Em", "F", "C", "Dm", "G", "Em", "G",
              "F", "G", "C", "G"]
    melody = [
        "E5:1 G5:1 C6:1.5 -:0.5", "D6:1 B5:0.5 G5:0.5 -:2", "C6:1 A5:1 E5:1 A5:1", "A5:1.5 G5:0.5 F5:2",
        "E5:0.5 F5:0.5 G5:1 E6:1 D6:1", "D6:1.5 B5:0.5 G5:2", "A5:1 C6:1 F6:1.5 E6:0.5", "D6:2 -:2",
        "A5:0.5 C6:0.5 E6:1 C6:2", "B5:0.5 G5:0.5 E5:1 G5:2", "A5:1 F5:1 C6:1 A5:1", "G5:3 -:1",
        "F5:1 A5:1 D6:1 F6:1", "E6:1 D6:1 B5:2", "G5:0.5 B5:0.5 E6:1.5 D6:0.5 B5:1", "D6:1 -:1 G5:0.5 A5:0.5 B5:1",
        "C6:1.5 A5:0.5 F5:1 A5:1", "B5:1.5 G5:0.5 D5:1 G5:1", "C6:1 E6:1 G6:1 E6:1", "D6:2 B5:1 G5:1",
    ]
    mix = Mix(bar * len(chords))
    strum = [(0.0, 1, 0.9), (1.0, 1, 0.7), (1.5, -1, 0.5), (2.5, -1, 0.6), (3.0, 1, 0.75), (3.5, -1, 0.45)]
    for i, name in enumerate(chords):
        t0 = i * bar
        tones = chord(name)
        for at, way, level in strum:
            order = tones if way > 0 else tones[::-1]
            for k, m in enumerate(order):
                mix.add(pluck(m, 0.9, 0.55), t0 + at * beat + k * 0.014, 0.17 * level * rnd.uniform(0.85, 1.0), -0.3 + k * 0.05)
        root = note(ROOTS[name])
        mix.add(pluck(root, 1.2, 0.25), t0, 0.34)
        mix.add(pluck(root + 7, 0.8, 0.25), t0 + 2 * beat, 0.24)
        line(mix, bell, t0, beat, melody[i], 0.17, 0.3)
        for e in range(8):
            accent = 0.055 if e % 2 else 0.03
            mix.add(noise_burst(0.07, 3500, 9000, 0.008, 2.0, seed=e), t0 + e * beat * 0.5, accent, 0.45)
        mix.add(thump(110, 52, 0.2), t0, 0.2)
        mix.add(thump(100, 50, 0.18), t0 + 2 * beat, 0.14)
        for b in (1, 3):
            mix.add(sweep(0.06, 900, 760, 4.0), t0 + b * beat, 0.07, -0.45)
        if i >= 8:
            for m in TRIADS.get(name, ())[:3]:
                mix.add(bowed(note(m), bar * 0.95, 0.5, 0.4), t0, 0.035, 0.1)
    mix.reverb(0.16)
    write("music_island", [mix.l, mix.r], 0.82)


def music_flight():
    beat = 60.0 / 112.0
    bar = beat * 4
    chords = ["D", "A", "Bm", "G", "D", "A", "G", "A",
              "Bm", "F#m", "G", "D", "Em", "Bm", "G", "A",
              "G", "A", "F#m", "Bm", "Em", "G", "A", "A"]
    melody = [
        "F#5:2 A5:2", "E5:3 C#5:1", "D5:1 F#5:1 B5:2", "A5:1 G5:1 D5:2", "A5:2 D6:2", "C#6:1.5 B5:0.5 A5:2",
        "B5:1 A5:1 G5:1 B5:1", "A5:3 -:1",
        "D6:1.5 C#6:0.5 B5:2", "A5:1.5 F#5:0.5 C#5:2", "D5:1 G5:1 B5:1 D6:1", "F#6:2 D6:2", "E6:1.5 D6:0.5 B5:2",
        "F#5:2 B5:1 C#6:1", "D6:2 B5:1 G5:1", "C#6:2 E6:2",
        "D6:1 B5:1 G5:2", "E6:1 C#6:1 A5:2", "C#6:2 A5:1 F#5:1", "B5:3 D6:1", "G5:1 B5:1 E6:2", "D6:2 B5:2",
        "E5:1 A5:1 C#6:1 E6:1", "A5:3 -:1",
    ]
    mix = Mix(bar * len(chords))

    def pizz(m, _dur):
        return pluck(m, 0.45, 0.22)

    for i, name in enumerate(chords):
        t0 = i * bar
        low, mid, high = [note(x) for x in TRIADS[name]]
        root = note(ROOTS[name])
        pattern = [low, mid, high, mid, low + 12, high, mid, high]
        for e, m in enumerate(pattern):
            mix.add(pizz(m, 0), t0 + e * beat * 0.5, 0.23 * (1.0 if e % 2 == 0 else 0.72), -0.35 if e % 2 else 0.3)
        mix.add(pluck(root + 12 if root < 36 else root, 0.7, 0.18), t0, 0.36)
        mix.add(pluck(root + 19 if root < 36 else root + 7, 0.6, 0.18), t0 + 2.5 * beat, 0.22)
        for k, m in enumerate((low - 12, mid, high)):
            mix.add(bowed(m, bar * 0.96, 0.35, 0.35), t0, 0.075, (-0.4, 0.0, 0.4)[k])
        line(mix, flute, t0, beat, melody[i], 0.13, 0.05)
        if i >= 8:
            line(mix, bell, t0, beat, "%s:4" % TRIADS[name][2], 0.06, 0.5)
        for e in range(4):
            mix.add(noise_burst(0.12, 2500, 8000, 0.03, 2.0, seed=10 + e), t0 + (e + 0.5) * beat, 0.045, 0.4)
        mix.add(thump(100, 48, 0.2), t0, 0.14)
    mix.reverb(0.22, 1.1)
    write("music_flight", [mix.l, mix.r], 0.8)


def music_ending():
    beat = 60.0 / 72.0
    bar = beat * 4
    chords = ["F", "C", "Dm", "Bb", "F", "C", "Bb", "C",
              "Dm", "Am", "Bb", "F", "Gm", "C", "F", "C"]
    melody = [
        "A5:2 C6:2", "G5:3 E5:1", "F5:2 A5:1 D6:1", "D6:1.5 C6:0.5 Bb5:2", "C6:2 F6:2", "E6:1.5 D6:0.5 C6:2",
        "D6:1 C6:1 Bb5:1 D6:1", "C6:4",
        "F6:1.5 E6:0.5 D6:2", "C6:1.5 A5:0.5 E5:2", "Bb5:1 D6:1 F6:2", "A6:2 F6:2", "G6:1.5 F6:0.5 D6:2",
        "E6:2 G6:1 E6:1", "F6:3 C6:1", "G5:2 C6:2",
    ]
    mix = Mix(bar * len(chords))
    for i, name in enumerate(chords):
        t0 = i * bar
        low, mid, high = [note(x) for x in TRIADS[name]]
        root = note(ROOTS[name])
        if root < 36:
            root += 12
        mix.add(piano(root, 3.2), t0, 0.22, -0.2)
        for e, m in enumerate([low, mid, high, low + 12, high, mid, high, mid]):
            mix.add(piano(m, 1.8), t0 + e * beat * 0.5 + rnd.uniform(0, 0.012), 0.13 * (1.0 if e % 4 == 0 else 0.75), -0.25 + 0.07 * e)
        for k, m in enumerate((low, mid + 12, high)):
            mix.add(bowed(m, bar * 0.97, 0.9, 0.6), t0, 0.07 if i < 8 else 0.1, (-0.45, 0.45, 0.1)[k])
        line(mix, lambda m, d: piano(m, max(1.6, d + 0.8)), t0, beat, melody[i], 0.24, 0.15)
        if i >= 8:
            line(mix, lambda m, d: bowed(m - 12, d * 0.95, 0.4, 0.35), t0, beat, melody[i], 0.075, -0.15)
    mix.reverb(0.3, 1.25)
    write("music_ending", [mix.l, mix.r], 0.8)


# ------------------------------------------------------------------ effects

def wind_loop():
    seconds, tail = 6.0, 1.0
    n, x = int(seconds * SR), int(tail * SR)
    raw = silence(seconds + tail)
    l1 = l2 = low = 0.0
    for i in range(n + x):
        t = i / SR
        f = 520 + 260 * math.sin(TAU * t / seconds) + 120 * math.sin(TAU * 3 * t / seconds + 1.0)
        a = 1.0 - math.exp(-TAU * f / SR)
        l1 += (rnd.uniform(-1, 1) - l1) * a
        l2 += (l1 - l2) * a
        low += (l2 - low) * 0.012
        raw[i] = (l2 - low) * (0.8 + 0.2 * math.sin(TAU * 2 * t / seconds + 0.5))
    out = array("d", raw[:n])
    for i in range(x):  # equal power cross fade of the overhang into the start
        k = i / x
        out[i] = raw[i] * math.sin(k * math.pi / 2) + raw[n + i] * math.cos(k * math.pi / 2)
    write("wind", [out], 0.6)


def grains(seconds, count, lo, hi, length, shape):
    parts = []
    for _ in range(count):
        at = rnd.random() * (seconds - length)
        parts.append((noise_burst(rnd.uniform(length * 0.4, length), lo, hi, 0.001, 2.5), at,
                      rnd.uniform(0.3, 1.0) * shape(at / seconds)))
    return parts


def effects():
    wind_loop()
    mono("fold", [(noise_burst(0.16, 700, 5200, 0.002, 3.0), 0.0, 1.0), (thump(190, 80, 0.12), 0.005, 0.45),
                  (noise_burst(0.1, 2000, 9000, 0.01, 2.0), 0.035, 0.35)], 0.22, 0.85)
    mono("paper", grains(0.28, 34, 1200, 7000, 0.035, lambda u: math.sin(math.pi * min(1, u + 0.12))), 0.3, 0.6)
    mono("crinkle", grains(0.55, 80, 1800, 10000, 0.028, lambda u: 1.0 - u * 0.7), 0.58, 0.65)
    mono("tick", [(sweep(0.035, 2300, 1900, 4.0), 0, 0.7), (noise_burst(0.02, 3000, 9000), 0, 0.5)], 0.045, 0.5)
    mono("nope", [(sweep(0.13, 330, 250, 2.0, harmonics=((1, 1), (3, 0.2))), 0.0, 0.8),
                  (sweep(0.18, 260, 180, 2.0, harmonics=((1, 1), (3, 0.2))), 0.11, 0.9)], 0.32, 0.6)
    mono("ding", [(bell(note("E6"), 0.9), 0, 0.8), (bell(note("B6"), 0.7), 0.05, 0.5)], 0.95, 0.65)
    mono("pop", [(sweep(0.11, 280, 900, 2.0), 0, 1.0), (noise_burst(0.03, 1500, 6000), 0, 0.3)], 0.14, 0.75)
    mono("pop_soft", [(sweep(0.09, 420, 760, 2.4), 0, 1.0)], 0.12, 0.45)
    cheer = [(bell(note(x), 1.1), k * 0.08, 0.6) for k, x in enumerate(["C5", "E5", "G5", "C6", "E6"])]
    cheer += [(bell(note(x), 1.2), 0.45, 0.35) for x in ["G6", "C7"]]
    cheer += grains(1.1, 46, 900, 4500, 0.03, lambda u: math.sin(math.pi * u))
    mono("cheer", cheer, 1.6, 0.8)
    mono("coin", [(bell(note("B5"), 0.35), 0.0, 0.7), (bell(note("E6"), 0.55), 0.055, 0.9),
                  (noise_burst(0.015, 4000, 11000), 0.0, 0.25)], 0.6, 0.6)
    mono("ui", [(sweep(0.06, 640, 900, 3.0), 0, 0.8), (noise_burst(0.015, 2000, 7000), 0, 0.3)], 0.08, 0.45)
    buy = [(bell(note(x), 0.8), k * 0.06, 0.6) for k, x in enumerate(["G5", "B5", "D6", "G6"])]
    buy += [(thump(150, 60, 0.18), 0, 0.6), (sweep(0.12, 300, 1100, 2.0), 0, 0.5)]
    mono("buy", buy, 1.1, 0.8)
    fan = [(sweep(2.2, 42, 150, 0.6, 0.06, 22, ((1, 1.0), (2, 0.5), (3, 0.25)), 0.35), 0.0, 0.45),
           (noise_burst(2.2, 150, 1400, 0.9, 1.2), 0.0, 1.6),
           (noise_burst(1.0, 500, 3500, 0.25, 1.6), 0.55, 1.1)]
    mono("fan", fan, 2.3, 0.85)
    mono("whoosh", [(noise_burst(0.6, 350, 2600, 0.24, 2.0), 0, 1.0), (noise_burst(0.35, 1500, 6000, 0.18, 2.0), 0.08, 0.4)], 0.65, 0.6)
    splash = [(noise_burst(0.7, 90, 900, 0.015, 2.2), 0, 1.0), (noise_burst(0.45, 900, 4500, 0.05, 2.5), 0.02, 0.35),
              (thump(120, 40, 0.3), 0, 0.5)]
    mono("splash", splash, 0.75, 0.8)
    mono("boing", [(sweep(0.55, 150, 330, 1.8, 0.16, 15, ((1, 1.0), (2, 0.35), (3, 0.12))), 0, 1.0),
                   (thump(160, 70, 0.1), 0, 0.5)], 0.58, 0.75)
    mono("step", [(noise_burst(0.085, 120, 1100, 0.004, 2.5), 0, 1.0), (noise_burst(0.05, 2000, 6000, 0.008, 2.0), 0.012, 0.2)], 0.1, 0.45)
    mono("squeak", [(sweep(0.09, 900, 1500, 1.2, 0.04, 40, ((1, 1.0), (2, 0.3)), 0.012), 0.0, 0.9),
                    (sweep(0.12, 1350, 1050, 1.4, 0.05, 36, ((1, 1.0), (2, 0.3)), 0.012), 0.1, 0.8)], 0.24, 0.5)
    notes = ["E7", "B6", "G#7", "D#7", "B7", "F#7"]
    mono("sparkle", [(bell(note(x), 0.5), k * 0.07, 0.55 - k * 0.05) for k, x in enumerate(notes)], 0.95, 0.5)
    mono("chirp", [(sweep(0.07, 2600, 3900, 1.0, attack=0.01), 0.0, 0.8), (sweep(0.06, 3100, 4200, 1.0, attack=0.01), 0.11, 0.7),
                   (sweep(0.11, 4000, 2700, 1.2, 0.08, 30, attack=0.012), 0.21, 0.9)], 0.36, 0.4)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    only = sys.argv[1:]
    for job in (effects, music_island, music_flight, music_ending):
        if not only or job.__name__ in only:
            job()
