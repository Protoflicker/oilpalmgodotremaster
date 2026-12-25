"""Short sounds that are easier to compute than to record: steps, warnings, stamps, the gong.

    python art_src/bunyi.py [output folder]        (default: soundeffect/)

Everything is 22 050 Hz mono 16 bit. Needs numpy.
"""
import os
import sys
import wave

import numpy as np

SR = 22050
rng = np.random.default_rng(1998)
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'soundeffect')


def t(sec):
    return np.arange(int(SR * sec)) / SR


def noise(sec):
    return rng.uniform(-1, 1, int(SR * sec))


def band(x, lo, hi):
    """Keep one band of frequencies, with soft edges."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    m = 1 / (1 + (lo / np.maximum(f, 1)) ** 6) * 1 / (1 + (f / hi) ** 6)
    return np.fft.irfft(np.fft.rfft(x) * m, len(x))


def env(n, attack, decay, power=1.0):
    x = np.arange(n) / SR
    return np.clip(x / attack, 0, 1) * np.exp(-x / decay) ** power


def place(total, parts):
    out = np.zeros(int(SR * total))
    for at, x in parts:
        i = int(SR * at)
        x = x[:len(out) - i]
        out[i:i + len(x)] += x
    return out


def save(name, x, peak=0.8):
    n = int(SR * 0.004)
    x = x.copy()
    x[:n] *= np.linspace(0, 1, n)
    x[-n * 4:] *= np.linspace(1, 0, n * 4)
    x = x / max(abs(x).max(), 1e-9) * peak
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())
    print('%-16s %.2f s' % (name, len(x) / SR))


def step(low, crunch):
    """A boot on laterite: a dull heel, then dry grass."""
    n = int(SR * 0.24)
    heel = np.sin(2 * np.pi * np.cumsum(np.linspace(low, low * 0.55, n)) / SR) * env(n, 0.004, 0.028)
    grass = band(noise(0.24), 900, 5200) * env(n, 0.012, 0.045) * (0.6 + 0.4 * np.abs(np.sin(np.arange(n) / SR * 210)))
    toe = np.roll(band(noise(0.24), 400, 2600) * env(n, 0.006, 0.03), int(SR * 0.07))
    toe[:int(SR * 0.07)] = 0
    return heel + grass * crunch + toe * crunch * 0.7


def splash(sec=0.4):
    n = int(SR * sec)
    x = band(noise(sec), 350, 3400) * env(n, 0.012, 0.09)
    for k in range(7):
        at = int(SR * rng.uniform(0.05, 0.26))
        m = int(SR * 0.05)
        f = rng.uniform(500, 1500)
        x[at:at + m] += np.sin(2 * np.pi * np.cumsum(np.linspace(f, f * 1.8, m)) / SR) * env(m, 0.003, 0.012) * 0.22
    return x


def knock(freq, sec=0.32):
    """One blow on a kentongan, the hollow wooden drum of an Indonesian night watch."""
    n = int(SR * sec)
    x = t(sec)
    tone = sum(a * np.sin(2 * np.pi * freq * r * x) * np.exp(-x / d) for r, a, d in ((1, 1, 0.075), (1.52, 0.55, 0.045), (2.74, 0.4, 0.022), (4.1, 0.2, 0.012)))
    return tone + band(noise(sec), 600, 4000) * env(n, 0.001, 0.008) * 0.9


def metal(freq, sec, bright=1.0):
    """A struck bronze bar or gong: partials that are not whole multiples."""
    x = t(sec)
    y = sum(a * np.sin(2 * np.pi * freq * r * x + p) * np.exp(-x / (d * sec)) for r, a, d, p in
            ((1, 1, 0.42, 0), (2.01, 0.42 * bright, 0.26, 1), (2.76, 0.5 * bright, 0.2, 2), (5.4, 0.28 * bright, 0.09, 0.4), (8.9, 0.14 * bright, 0.04, 1.1)))
    return y * np.clip(x / 0.003, 0, 1)


if __name__ == '__main__':
    for i, (low, crunch) in enumerate(((92, 0.8), (84, 1.0), (98, 0.65), (78, 0.9))):
        save('langkah_%d' % (i + 1), step(low, crunch), 0.55)
    for i in range(3):
        save('langkah_air_%d' % (i + 1), splash(), 0.6)

    save('curiga', place(0.75, [(0, knock(420)), (0.21, knock(395) * 0.75)]), 0.6)
    save('kentongan', place(1.5, [(k * 0.125, knock(640 if k % 2 == 0 else 560) * (1 - k * 0.035)) for k in range(9)]), 0.85)
    save('stempel', place(0.4, [(0, np.sin(2 * np.pi * np.cumsum(np.linspace(120, 48, int(SR * 0.3))) / SR) * env(int(SR * 0.3), 0.002, 0.05)),
                                (0, band(noise(0.3), 200, 2200) * env(int(SR * 0.3), 0.001, 0.016) * 0.9)]), 0.85)

    honk = sum(np.sign(np.sin(2 * np.pi * f * t(0.34))) * 0.5 + np.sin(2 * np.pi * f * t(0.34)) for f in (392, 494))
    honk = band(honk, 250, 2600) * np.clip(t(0.34) / 0.012, 0, 1) * np.clip((0.34 - t(0.34)) / 0.03, 0, 1)
    save('klakson', place(0.85, [(0, honk), (0.44, honk)]), 0.6)

    beat = np.sin(2 * np.pi * np.cumsum(np.linspace(74, 40, int(SR * 0.2))) / SR) * env(int(SR * 0.2), 0.008, 0.055)
    save('detak', place(0.55, [(0, beat), (0.2, beat * 0.7)]), 0.9)

    n = int(SR * 1.5)
    save('desis', band(noise(1.5), 3200, 9000) * np.clip(t(1.5) / 0.08, 0, 1) * np.exp(-t(1.5) / 0.9) * (0.75 + 0.25 * np.sin(t(1.5) * 2 * np.pi * 27)), 0.55)

    x = t(1.7)
    pitch = 58 + 16 * np.sin(np.pi * x / 1.7) + 3 * np.sin(2 * np.pi * 21 * x)
    ph = 2 * np.pi * np.cumsum(pitch) / SR
    growl = sum(np.sin(ph * k + k) / k ** 0.8 for k in range(1, 15)) * (0.55 + 0.45 * np.sin(2 * np.pi * 27 * x + 2 * np.sin(5 * x)))
    save('auman', (band(growl, 60, 900) + band(noise(1.7), 180, 1100) * 1.4) * np.sin(np.pi * np.clip(x / 1.7, 0, 1)) ** 0.7, 0.85)

    save('semak', band(noise(0.55), 1400, 7000) * np.abs(np.sin(t(0.55) * 34 + 2 * np.sin(t(0.55) * 19))) * env(int(SR * 0.55), 0.03, 0.17), 0.45)
    save('saklar', place(0.25, [(0, knock(1500, 0.1)), (0.06, knock(900, 0.15) * 0.8)]), 0.6)
    save('kunci', place(0.7, [(k, metal(f, 0.3, 1.5) * a) for k, f, a in ((0, 2350, 1), (0.07, 2890, 0.7), (0.17, 2540, 0.8), (0.29, 3120, 0.5))]), 0.4)

    # five bars of a saron (slendro steps) for good news, one large gong for the end of a run
    bars = [262, 301, 345, 396, 457, 524]
    save('cukup', place(1.7, [(0, metal(bars[2], 1.0)), (0.14, metal(bars[3], 1.0)), (0.28, metal(bars[5], 1.35))]), 0.7)
    save('lolos', place(2.9, [(k * 0.16, metal(bars[b], 1.3) * 0.9) for k, b in enumerate((0, 2, 3, 2, 4, 5))] + [(0.96, metal(131, 1.9, 0.6))]), 0.75)
    save('tujuan', place(0.9, [(0, metal(bars[3], 0.8)), (0.1, metal(bars[4], 0.8))]), 0.5)
    save('gong', metal(66, 2.8, 0.55) * (1 + 0.12 * np.sin(2 * np.pi * 3.1 * t(2.8))) + place(2.8, [(0, band(noise(0.2), 60, 500) * env(int(SR * 0.2), 0.002, 0.03))]), 0.9)
