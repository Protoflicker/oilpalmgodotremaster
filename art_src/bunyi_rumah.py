"""Sounds of the foreman's house: doors, tools, floor boards, machines, and four pieces of music.

    python art_src/bunyi_rumah.py [output folder] [satuan|mesin|musik|kebun|cerita|tik|agustus ...]        (default: soundeffect/, everything)

Everything is computed, nothing is recorded. Loops are written as Ogg Vorbis and need ffmpeg."""
import os
import subprocess
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bunyi as B  # noqa: E402
from bunyi import SR, band, env, knock, metal, noise, place, save, t  # noqa: E402

rng = np.random.default_rng(217)
PI2 = 2 * np.pi


def sapu(f0, f1, sec, p=1.0):
    """A tone that slides from f0 to f1."""
    return np.sin(PI2 * np.cumsum(f0 + (f1 - f0) * np.linspace(0, 1, int(SR * sec)) ** p) / SR)


def gema(x, lama=0.35, banyak=0.25):
    """A small wooden room."""
    n = int(SR * lama)
    h = rng.normal(0, 1, n) * np.exp(-np.arange(n) / SR / (lama / 5))
    h = band(h, 150, 3200)
    h /= np.sqrt((h ** 2).sum())
    k = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, k) * np.fft.rfft(h, k), k)[:len(x)]
    return x + y * banyak


def derit(sec, f, tarikan, kasar=0.5):
    """Creak: dry wood sticks and slips. `tarikan` is how fast, `f` the note of the board."""
    n = int(SR * sec)
    u = np.linspace(0, 1, n)
    laju = tarikan * (0.6 + 0.9 * np.sin(np.pi * u) + 0.35 * np.sin(PI2 * 2.3 * u + 1)) * (1 + 0.1 * np.cumsum(rng.normal(0, 1, n)) / np.sqrt(n))
    fase = np.cumsum(np.maximum(laju, 4)) / SR
    klik = np.diff(np.floor(fase), prepend=0) > 0
    x = klik * rng.uniform(0.5, 1, n)
    ring = np.zeros(int(SR * 0.05))
    r = np.arange(len(ring)) / SR
    for k, a in ((1, 1), (1.71, 0.7), (2.63, 0.55), (4.2, 0.3 * kasar), (6.1, 0.25 * kasar)):
        ring += a * np.sin(PI2 * f * k * r) * np.exp(-r / (0.012 / k ** 0.4))
    k = n + len(ring)
    y = np.fft.irfft(np.fft.rfft(x, k) * np.fft.rfft(ring, k), k)[:n]
    return y * np.sin(np.pi * np.clip(u, 0, 1)) ** 0.5


def buk(low, sec=0.2, cepat=0.045, keras=0.7):
    """A thud: something heavy meets something wooden."""
    n = int(SR * sec)
    return sapu(low, low * 0.55, sec) * env(n, 0.003, cepat) + band(noise(sec), 180, 1600) * env(n, 0.001, cepat * 0.35) * keras


def palu(f=1900):
    n = int(SR * 0.28)
    return knock(330, 0.28) * 0.8 + metal(f, 0.28, 1.2) * 0.5 + band(noise(0.28), 1500, 7000) * env(n, 0.0006, 0.006)


def rantai(sec, n, seed=0):
    r = np.random.default_rng(seed)
    return place(sec, [(r.uniform(0, sec - 0.13) ** 1.0, metal(r.uniform(1700, 3900), 0.12, 1.4) * r.uniform(0.3, 1)) for _ in range(n)])


def kayu(low, bunyi, d=0.03):
    """A step on hollow floor boards."""
    n = int(SR * 0.3)
    x = t(0.3)
    papan = sum(a * np.sin(PI2 * low * k * x) * np.exp(-x / (d * m)) for k, a, m in ((1, 1, 1.6), (2.31, 0.6, 1), (3.77, 0.35, 0.7)))
    y = papan * np.clip(x / 0.002, 0, 1) + band(noise(0.3), 300, 2600) * env(n, 0.002, 0.012) * 0.7
    if bunyi:
        y += np.roll(np.pad(derit(0.18, 520 * bunyi, 60), (0, n - int(SR * 0.18))), int(SR * 0.05)) * 0.22
    return y


def ulang(name, x, peak=0.6):
    """A loop: the end already runs into the beginning."""
    x = x / abs(x).max() * peak
    raw = (x * 32767).astype('<i2').tobytes()
    out = os.path.join(B.OUT, name + '.ogg')
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', out], input=raw, check=True)
    print('%-16s %.2f s loop, %d kB' % (name, len(x) / SR, os.path.getsize(out) // 1024))


def lingkar(total, parts):
    """place(), but whatever rings past the end comes back at the start."""
    n = int(SR * total)
    out = np.zeros(n)
    for at, x in parts:
        i = int(SR * at) % n
        while len(x):
            k = min(len(x), n - i)
            out[i:i + k] += x[:k]
            x, i = x[k:], 0
    return out


# ================================================================ single sounds
def satuan():
    save('pintu_buka', gema(place(1.05, [(0, knock(700, 0.1) * 0.35), (0.05, derit(0.9, 410, 52))])), 0.6)
    save('pintu_tutup', gema(place(0.8, [(0, derit(0.32, 380, 48) * 0.5), (0.34, buk(105)), (0.4, knock(1100, 0.12) * 0.5)])), 0.7)
    save('pintu_kunci', gema(place(0.6, [(k, buk(150, 0.12, 0.02) * a + metal(1500, 0.12) * 0.25) for k, a in ((0, 1), (0.09, 0.7), (0.24, 0.9), (0.31, 0.6))])), 0.6)
    save('jendela', gema(place(0.75, [(0, knock(900, 0.1) * 0.5), (0.06, derit(0.5, 620, 80, 0.8)), (0.56, buk(170, 0.15, 0.02) * 0.7)])), 0.6)
    pecahan = [(abs(rng.normal(0, 0.2)), metal(rng.uniform(2600, 6800), 0.22, 1.3) * rng.uniform(0.15, 0.7)) for _ in range(34)]
    n = int(SR * 0.3)
    save('kaca', place(1.2, [(0, band(noise(0.3), 2200, 10000) * env(n, 0.0008, 0.03) * 2.2), (0, knock(1300, 0.15))] + pecahan), 0.75)
    paku = sapu(1250, 2100, 0.42, 1.6) * (0.5 + 0.5 * np.sign(np.sin(PI2 * 74 * t(0.42)))) * np.sin(np.pi * np.linspace(0, 1, int(SR * 0.42))) ** 0.6
    save('cungkil', gema(place(0.95, [(0, derit(0.4, 300, 40)), (0.05, band(paku, 900, 6000) * 0.55), (0.45, knock(520, 0.3) * 1.1), (0.45, buk(130)), (0.6, buk(180, 0.15, 0.02) * 0.5)])), 0.75)
    save('paku', gema(place(1.35, [(0, palu(1900)), (0.43, palu(1980)), (0.86, palu(2080) * 1.1)])), 0.75)
    save('rantai_putus', place(1.3, [(0, derit(0.18, 900, 90) * 0.4), (0.18, metal(720, 0.5, 1.6) * 1.2), (0.18, palu(2600)), (0.3, rantai(0.9, 26, 3)), (0.62, buk(120) * 0.6)]), 0.75)
    save('engkol', place(1.75, [(0.13 * k, knock(1250 + 30 * (k % 3), 0.09) * 0.8 + metal(2100, 0.09) * 0.35) for k in range(12)] + [(0.0, derit(1.6, 210, 28) * 0.35)]), 0.65)
    berat = derit(1.9, 140, 34, 1.2) + 0.5 * derit(1.9, 233, 26, 1.0)
    save('pintu_besi', gema(place(2.5, [(0, metal(210, 0.8, 1.2) * 0.7), (0.0, buk(70, 0.4, 0.09)), (0.18, berat), (2.05, buk(62, 0.4, 0.1)), (2.05, metal(150, 0.45) * 0.5)]), 0.7, 0.6), 0.85)
    n = int(SR * 0.42)
    save('kertas', band(noise(0.42), 1800, 9000) * np.abs(np.sin(t(0.42) * 47 + 3 * np.sin(t(0.42) * 21))) ** 1.5 * np.sin(np.pi * np.arange(n) / n) ** 0.7, 0.4)
    save('ambil', place(0.28, [(0, band(noise(0.1), 700, 4200) * env(int(SR * 0.1), 0.004, 0.018)), (0.06, knock(760, 0.18) * 0.7)]), 0.5)
    save('taruh', gema(place(0.4, [(0, buk(135, 0.25, 0.035)), (0.045, buk(190, 0.15, 0.015) * 0.5)])), 0.65)
    save('kaleng', place(1.0, [(abs(rng.normal(0.1, 0.22)), metal(rng.uniform(820, 1900), 0.2, 1.7) * rng.uniform(0.3, 1)) for _ in range(19)]), 0.75)
    n = int(SR * 0.25)
    save('jerat', place(0.6, [(0, band(noise(0.25), 500, 3500) * np.linspace(0.1, 1, n) ** 3), (0.2, sapu(420, 180, 0.2) * env(int(SR * 0.2), 0.001, 0.04)), (0.2, knock(480, 0.3))]), 0.7)
    save('lonceng', place(1.3, [(k, metal(1420 + 10 * i, 0.9, 1.1) * a) for i, (k, a) in enumerate(((0, 1), (0.17, 0.7), (0.36, 0.85), (0.6, 0.45)))]), 0.6)
    save('kunci_gemerincing', rantai(0.8, 13, 9), 0.4)
    save('sandal', place(0.25, [(0, band(noise(0.12), 350, 3800) * env(int(SR * 0.12), 0.001, 0.016)), (0, buk(210, 0.15, 0.018) * 0.7)]), 0.7)
    ayam = []
    for k, (at, f, s) in enumerate(((0, 620, 0.09), (0.13, 640, 0.08), (0.25, 660, 0.09), (0.38, 980, 0.34), (0.8, 640, 0.1), (0.95, 900, 0.26))):
        x = t(s)
        ph = PI2 * np.cumsum(f * (1 + 0.28 * np.sin(np.pi * x / s))) / SR
        ayam.append((at, sum(np.sin(ph * h) / h ** 0.7 for h in range(1, 9)) * np.sin(np.pi * x / s) ** 0.6 * (1 + 0.4 * np.sin(PI2 * 60 * x))))
    save('ayam', band(place(1.3, ayam), 500, 5500), 0.55)
    save('siram', place(1.1, [(0, B.splash(0.4) * 0.9), (0.12, B.splash(0.4)), (0.05, band(noise(0.9), 900, 6500) * env(int(SR * 0.9), 0.06, 0.22) * 0.6)]), 0.55)
    x = t(2.4)
    tarik = np.clip(np.sin(np.pi * x / 1.15), 0, 1) * (x < 1.15)
    hembus = np.clip(np.sin(np.pi * (x - 1.4) / 1.0), 0, 1) * (x > 1.4)
    geletar = (0.5 + 0.5 * np.sin(PI2 * 24 * x)) ** 3
    save('dengkur', band(noise(2.4), 140, 900) * tarik * (0.25 + geletar) * 1.4 + band(noise(2.4), 500, 2400) * hembus * 0.3, 0.45)
    save('tali', gema(place(1.6, [(0, derit(1.1, 560, 44, 0.8) * 0.7), (0.05, band(noise(1.05), 400, 2600) * 0.16), (1.12, buk(120)), (1.2, knock(410, 0.3) * 0.7), (1.33, knock(380, 0.25) * 0.3)])), 0.65)
    save('tanam', gema(place(0.6, [(0, band(noise(0.35), 500, 3400) * np.sin(np.pi * np.linspace(0, 1, int(SR * 0.35))) * 0.45), (0.3, buk(115, 0.25, 0.04))])), 0.55)
    x = t(0.5)
    ph = PI2 * np.cumsum(104 + 34 * np.clip(x / 0.4, 0, 1) ** 2) / SR
    suara = sum(np.sin(ph * k) * a for k, a in ((1, 1), (2, 0.55), (3, 0.24), (4, 0.12), (8, 0.05)))
    save('bisik', suara * np.sin(np.pi * np.clip(x / 0.5, 0, 1)) ** 0.8, 0.5)
    for i, (f, d) in enumerate(((96, 0), (88, 0.9), (104, 0), (92, 1.2))):
        save('langkah_kayu_%d' % (i + 1), gema(kayu(f, d), 0.2, 0.15), 0.6)
    for i, f in enumerate((410, 455, 385)):
        save('langkah_besi_%d' % (i + 1), metal(f, 0.45, 1.0) * 0.5 + np.pad(buk(130, 0.2, 0.03), (0, int(SR * 0.45) - int(SR * 0.2))), 0.55)


# ================================================================ loops
def mesin():
    kt = [(0, 0)]
    at, parts = 0.15, []
    while at < 5.0:
        parts.append((at, (knock(1700, 0.07) + metal(2400, 0.07) * 0.3 + buk(260, 0.07, 0.01)) * rng.uniform(0.6, 1)))
        at += rng.uniform(0.11, 0.24) if rng.random() < 0.85 else rng.uniform(0.35, 0.7)
    parts += [(5.05, metal(2093, 0.7, 0.7) * 0.55), (5.35, derit(0.4, 900, 95) * 0.7), (5.74, buk(200, 0.2, 0.02))]
    ulang('ketik', lingkar(6.0, parts), 0.5)
    ulang('jam_dinding', lingkar(2.0, [(0, knock(620, 0.2)), (0.004, metal(1800, 0.2) * 0.12), (1.0, knock(505, 0.2) * 0.85)]), 0.35)
    parts = []
    for k in range(12):
        parts += [(k / 6, buk(74, 0.16, 0.035, 1.1) * (1 + 0.12 * (k % 2))), (k / 6 + 0.03, band(noise(0.1), 200, 1400) * env(int(SR * 0.1), 0.004, 0.025) * 0.5), (k / 6 + 0.085, metal(640, 0.08) * 0.13)]
    ulang('genset', lingkar(2.0, parts), 0.6)
    detak = sapu(68, 38, 0.2) * env(int(SR * 0.2), 0.008, 0.055)
    ulang('jantung', lingkar(1.6, [(0.05, detak), (0.3, detak * 0.7)]), 0.7)


def petik(f, sec, terang=0.5):
    """A plucked string (Karplus-Strong), tuned by reading between two samples."""
    n = int(SR * sec)
    p = SR / f
    k = int(p)
    buf = band(rng.uniform(-1, 1, k + 1), 60, 900 + 5000 * terang) if k > 30 else rng.uniform(-1, 1, k + 1)
    y = np.zeros(n + k + 2)
    y[:k + 1] = buf
    r, d = p - k, 0.996 if f < 300 else 0.993
    a, b = (1 - r) * 0.5 + 0.25, 0
    for i in range(k + 1, n, k):                    # one period at a time, vectorised
        m = min(k, n - i)
        j = np.arange(i, i + m)
        y[j] = d * ((1 - r) * (0.5 * y[j - k] + 0.5 * y[j - k - 1]) + r * y[j - k - 1])
    return y[:n] * np.exp(-t(sec) / (sec * 0.45))[:n]


def suling(f, sec, keras=1.0):
    x = t(sec)
    getar = 1 + 0.006 * np.sin(PI2 * 5.2 * x) * np.clip((x - 0.25) / 0.3, 0, 1)
    ph = PI2 * np.cumsum(f * getar) / SR
    e = np.clip(x / 0.07, 0, 1) * np.clip((sec - x) / 0.09, 0, 1)
    return (np.sin(ph) + 0.22 * np.sin(2 * ph) + 0.08 * np.sin(3 * ph) + band(noise(sec), f * 0.9, f * 2.4)[:len(x)] * 0.05) * e * keras


def nada(n):
    """Semitones from A3 = 220."""
    return 220 * 2 ** (n / 12)


# The estate's own tune: 16 bars of 4, in A minor leaning to C, slow. (beat, length, semitone from A3)
LAGU = [(0, 3, 12), (3, 1, 15), (4, 2, 14), (6, 2, 12), (8, 3, 10), (11, 1, 8), (12, 4, 7), (16, 3, 8), (19, 1, 10), (20, 2, 12), (22, 2, 8), (24, 6, 7),
        (32, 3, 15), (35, 1, 17), (36, 2, 19), (38, 2, 17), (40, 3, 15), (43, 1, 14), (44, 4, 12), (48, 2, 10), (50, 2, 12), (52, 2, 8), (54, 2, 7), (56, 7, 0 + 12)]
KUNCI = [(0, 3, 7), (-2, 2, 5), (3, 7, 10), (-5, -1, 2), (-4, 0, 3), (5, 8, 12), (-5, -1, 2), (0, 3, 7), (3, 7, 10), (3, 7, 10), (5, 8, 12), (0, 3, 7), (-4, 0, 3), (5, 8, 12), (-5, -1, 2), (0, 3, 7)]


def musik():
    # an old transistor radio: guitar strums off the beat, a flute, crackle
    b = 0.72
    parts = []
    for bar, ch in enumerate(KUNCI):
        o = bar * 4 * b
        parts.append((o, petik(nada(ch[0] - 12), 1.6, 0.2) * 1.2))
        parts.append((o + 2 * b, petik(nada(ch[2] - 12), 1.4, 0.2)))
        for q in (0.5, 1, 1.5, 2.5, 3, 3.5):
            for i, c in enumerate(ch):
                parts.append((o + q * b + i * 0.012, petik(nada(c), 0.35, 0.6) * (0.42 if q % 1 else 0.28)))
    for at, l, n in LAGU:
        parts.append((at * b + 0.02, suling(nada(n), l * b * 0.96) * 0.85))
    x = lingkar(64 * b, parts)
    x = band(np.tanh(x * 0.9), 330, 3300)
    kresek = band(rng.uniform(-1, 1, len(x)), 1500, 5000) * 0.02 + (rng.random(len(x)) < 0.0005) * rng.uniform(-0.6, 0.6, len(x))
    ulang('radio', x / abs(x).max() + band(kresek, 400, 5000), 0.55)

    # the end: the same tune, one string, close by
    b = 0.86
    parts = []
    for bar, ch in enumerate(KUNCI):
        for q, c in ((0, ch[0] - 12), (1, ch[1]), (2, ch[2]), (3, ch[1])):
            parts.append((((bar * 4) + q) * b, petik(nada(c), 2.6, 0.25) * (0.7 if q == 0 else 0.4)))
    for at, l, n in LAGU:
        parts.append((at * b, petik(nada(n), min(3.4, l * b + 1.6), 0.7) * 1.25))
    ulang('penutup', gema(lingkar(64 * b, parts), 1.6, 0.35), 0.6)

    # walking through the house: long pauses, a slendro of five bars, a drone that beats against itself
    L = 64.0
    x = np.arange(int(SR * L)) / SR
    alas = sum(a * np.sin(PI2 * round(f * L) / L * x + p) for f, a, p in ((55, 1, 0), (55.42, 0.9, 1), (82.6, 0.42, 2), (110.3, 0.2, 0.5))) * (0.62 + 0.38 * np.sin(PI2 * 2 / L * x - 1))
    tangga = [131, 150, 172, 198, 229, 262, 301, 345, 396]
    parts = [(0, metal(65.5, 6, 0.35) * 1.5), (31.5, metal(65.5, 6, 0.3) * 1.1), (47, metal(49, 6, 0.3) * 1.2)]
    for at, n in ((4, 6), (5.1, 5), (6.6, 3), (12.5, 7), (14, 5), (14.5, 6), (20.5, 4), (22, 2), (27, 8), (28.4, 7), (30, 5), (37, 6), (38.1, 4), (39.6, 3), (44, 1), (51.5, 7), (52, 8), (53.6, 6), (58, 3), (59.5, 2)):
        parts.append((at, metal(tangga[n], 3.2, 0.35) * rng.uniform(0.3, 0.5)))
    ulang('suasana_rumah', gema(alas * 0.32 + lingkar(L, parts), 1.8, 0.5), 0.5)

    # the chase: slit drums in twelve, eight bars, 16 s
    parts, b = [], 16.0 / (8 * 12)
    pola = [1, 0, 0.5, 1, 0, 0.5, 0.8, 0.4, 0, 1, 0, 0.6]
    lawan = [0, 0.7, 0, 0, 0.7, 0, 0, 0.7, 0.5, 0, 0.7, 0]
    for bar in range(8):
        for i in range(12):
            at = (bar * 12 + i) * b
            isi = bar in (3, 7) and i >= 6
            if pola[i] or isi:
                parts.append((at, knock(330 if i % 3 else 290, 0.22) * (pola[i] or 0.6)))
            if lawan[i]:
                parts.append((at, knock(505 + 60 * (bar % 2), 0.16) * lawan[i] * 0.6))
            if i in (0, 6) or (isi and i % 2 == 0):
                parts.append((at, buk(66, 0.4, 0.09, 0.3) * 1.9))
        parts.append((bar * 12 * b, metal((98, 98, 110, 92)[bar % 4], 1.9, 0.5) * 0.45))
    ulang('suasana_kejar', gema(lingkar(16.0, parts), 0.4, 0.3), 0.7)


# ================================================================ the estate: drum, telephone, lorry, mill
def kebun():
    n = int(SR * 0.34)
    save('tiup', band(noise(0.34), 350, 2600) * np.sin(np.pi * np.arange(n) / n) ** 0.7 * np.linspace(1, 0.25, n), 0.35)
    n = int(SR * 0.6)
    gores = band(noise(0.6), 2200, 9000) * env(n, 0.01, 0.05)
    api = band(noise(0.6), 500, 3800) * env(n, 0.09, 0.16) * 0.7
    save('korek', place(0.75, [(0, gores), (0.09, api)]), 0.45)
    n = int(SR * 2.2)
    kulit = sapu(88, 61, 2.2, 0.35) * env(n, 0.002, 0.5) + 0.35 * sapu(170, 122, 2.2, 0.35) * env(n, 0.002, 0.16)
    save('bedug', gema(place(2.4, [(0, kulit * 1.2), (0, knock(240, 0.2) * 0.6), (0, band(noise(0.2), 90, 700) * env(int(SR * 0.2), 0.001, 0.03))]), 1.0, 0.4), 0.9)
    pukul = []
    for ulangan in (0.0, 1.5):
        for k in range(22):
            pukul.append((ulangan + k * 0.045, metal(1180 if k % 2 else 1390, 0.35, 0.9) * 0.5))
    save('telepon', gema(place(3.0, pukul), 0.4, 0.2), 0.6)
    save('putar_telepon', place(1.3, [(k * 0.055, knock(980 + 40 * (k % 2), 0.05) * 0.5 + metal(1500, 0.05) * 0.2) for k in range(20)] + [(0, band(noise(1.15), 260, 900) * 0.35)]), 0.5)
    x = t(0.09)
    bip = lambda f: np.tanh(3 * np.sin(PI2 * f * x)) * np.clip(x / 0.004, 0, 1) * np.clip((0.09 - x) / 0.008, 0, 1)
    save('sms', band(place(0.75, [(0, bip(1568)), (0.12, bip(1568)), (0.36, bip(2093)), (0.48, bip(2093))]), 600, 7000), 0.3)
    glo = lambda sec, f, a: sum(np.sin(PI2 * f * k * t(sec)) / k for k in range(1, 7)) * env(int(SR * sec), 0.004, 0.05) * a
    save('batuk', gema(place(1.5, [(0, band(noise(0.22), 420, 2300) * env(int(SR * 0.22), 0.003, 0.045) * 1.3), (0.01, glo(0.2, 118, 0.35)),
                                   (0.34, band(noise(0.22), 380, 2100) * env(int(SR * 0.22), 0.003, 0.05) * 1.1), (0.35, glo(0.2, 108, 0.32)),
                                   (0.78, band(noise(0.3), 350, 1900) * env(int(SR * 0.3), 0.004, 0.07)), (0.79, glo(0.25, 98, 0.3))])), 0.5)
    pecah = [(abs(rng.normal(0.25, 0.3)), metal(rng.uniform(260, 1500), 0.6, 1.5) * rng.uniform(0.2, 0.8)) for _ in range(26)]
    save('tabrak', gema(place(2.6, [(0, buk(58, 0.7, 0.16) * 1.5), (0, metal(160, 1.6, 1.4) * 1.3), (0.02, band(noise(0.7), 150, 2600) * env(int(SR * 0.7), 0.001, 0.12) * 1.4), (0.75, buk(80, 0.4, 0.08)), (1.1, metal(230, 0.9, 1.2) * 0.5)] + pecah), 0.9, 0.5), 0.95)
    n = int(SR * 3.4)
    save('ledakan', gema(place(3.6, [(0, sapu(74, 27, 3.4, 0.4) * env(n, 0.003, 0.8) * 1.6), (0, band(noise(3.4), 40, 900) * env(n, 0.002, 0.55) * 1.7), (0.05, band(noise(3.4), 900, 5000) * env(n, 0.02, 0.3) * 0.5)] + [(0.5 + a * 2, b * 0.5) for a, b in pecah]), 1.6, 0.6), 0.98)
    x = t(2.6)
    tiupan = np.clip(x / 0.18, 0, 1) * np.clip((2.6 - x) / 0.4, 0, 1)
    save('peluit', gema((sum(np.sin(PI2 * f * x + 0.02 * np.sin(PI2 * 5 * x)) * a for f, a in ((392, 1), (494, 0.8), (588, 0.6), (1176, 0.15))) + band(noise(2.6), 500, 3500) * 0.35) * tiupan, 1.4, 0.4), 0.6)
    save('pintu_bus', place(1.1, [(0, band(noise(0.7), 900, 8000) * env(int(SR * 0.7), 0.01, 0.2)), (0.32, derit(0.4, 330, 46) * 0.5), (0.7, buk(120, 0.25, 0.03)), (0.72, metal(620, 0.3) * 0.3)]), 0.55)
    save('bola', place(0.45, [(0, sapu(190, 120, 0.3) * env(int(SR * 0.3), 0.002, 0.05)), (0, band(noise(0.1), 300, 2200) * env(int(SR * 0.1), 0.001, 0.012) * 0.6)]), 0.6)
    save('bungkus', place(1.1, [(0, band(noise(0.45), 1500, 9500) * np.abs(np.sin(t(0.45) * 61)) * env(int(SR * 0.45), 0.02, 0.2)), (0.5, band(noise(0.5), 1800, 9500) * np.abs(np.sin(t(0.5) * 43 + 1)) ** 2 * env(int(SR * 0.5), 0.02, 0.16))]), 0.45)

    # loops
    bagian = []
    for k in range(4):
        bagian += [(k * 0.5, metal(410, 0.3, 1.1) * 0.5), (k * 0.5 + 0.09, metal(385, 0.3, 1.1) * 0.4), (k * 0.5, buk(92, 0.2, 0.04) * 0.6)]
    ulang('lori', lingkar(2.0, bagian + [(0, band(noise(2.0), 60, 500) * 0.8), (0, band(noise(2.0), 1400, 3200) * 0.07)]), 0.6)
    dasar = np.arange(int(SR * 4.0)) / SR
    dengung = sum(np.sin(PI2 * f * dasar + p) * a for f, a, p in ((48, 1, 0), (48.5, 0.7, 1), (96, 0.5, 2), (144.25, 0.22, 0.4)))
    putaran = [(k * 0.4, buk(70, 0.3, 0.06, 1.0) * 0.9) for k in range(10)] + [(k * 0.4 + 0.2, metal(300, 0.25) * 0.25) for k in range(10)]
    ulang('pabrik', lingkar(4.0, putaran + [(0, dengung * 0.35), (0, band(noise(4.0), 200, 1500) * 0.25)]), 0.6)
    ulang('uap', lingkar(3.0, [(0, band(noise(3.0), 1500, 9000) * (0.75 + 0.25 * np.sin(PI2 * dasar[:int(SR * 3.0)] / 1.5))), (0, sum(np.sin(PI2 * f * dasar[:int(SR * 3.0)]) for f in (1210, 1816)) * 0.05)]), 0.4)

    # the evening of 17 August: a hired electone band heard over tin loudspeakers
    b = 0.5
    parts = []
    pokok = [(0, 3, 7), (0, 3, 7), (-2, 2, 5), (-2, 2, 5), (-4, 0, 3), (-4, 0, 3), (-5, -1, 2), (-5, -1, 2)] * 2
    for bar, ch in enumerate(pokok):
        o = bar * 4 * b
        parts += [(o, petik(nada(ch[0] - 24), 0.8, 0.1) * 1.6), (o + 1.5 * b, petik(nada(ch[2] - 24), 0.5, 0.1) * 1.1), (o + 3 * b, petik(nada(ch[0] - 24), 0.7, 0.1) * 1.4)]
        for q, a in ((0, 0.5), (1, 0.7), (2, 0.5), (3, 0.8), (3.5, 0.6)):
            parts.append((o + q * b, sapu(210, 95, 0.2, 0.5) * env(int(SR * 0.2), 0.002, 0.05) * a * 1.5))
        for q in (0.5, 1.5, 2, 2.5, 3.25, 3.75):
            parts.append((o + q * b, knock(620, 0.09) * 0.45))
        for q in np.arange(0, 4, 0.5):
            parts.append((o + q * b, band(noise(0.05), 5000, 11000) * env(int(SR * 0.05), 0.001, 0.012) * 0.3))
        for q in (0.5, 1.5, 2.5, 3.5):
            for c in ch:
                parts.append((o + q * b, sum(np.sin(PI2 * nada(c) * h * t(0.16)) / h for h in (1, 2, 4)) * env(int(SR * 0.16), 0.005, 0.07) * 0.22))
    lagu = [(0, 1.5, 7), (1.5, 0.5, 10), (2, 2, 12), (4, 1, 15), (5, 1, 14), (6, 2, 12), (8, 1.5, 10), (9.5, 0.5, 12), (10, 2, 14), (12, 1, 17), (13, 1, 14), (14, 2, 10),
            (16, 1.5, 12), (17.5, 0.5, 15), (18, 2, 20), (20, 1, 19), (21, 1, 15), (22, 2, 12), (24, 1.5, 14), (25.5, 0.5, 11), (26, 2, 14), (28, 1, 17), (29, 1, 14), (30, 2, 11)]
    for kali in (0, 32):
        for at, l, nn in lagu:
            parts.append(((at + kali) * b, suling(nada(nn), l * b * 0.95, 1.1)))
    x = lingkar(64 * b, parts)
    ulang('pesta', gema(band(np.tanh(x * 0.8), 180, 5200), 0.8, 0.35), 0.6)


# ================================================================ the story: voices, the hold tune, memories, the last night
def cerita():
    # murmured syllables under the dialogue: a buzz through two vowel resonances
    for k, (f1, f2, naik) in enumerate(((640, 1080, -6), (430, 820, 5), (380, 1900, 3), (560, 1500, -4))):
        sec = 0.11
        x = t(sec)
        f = 128 + naik * x / sec
        ph = PI2 * np.cumsum(f * np.ones(len(x))) / SR
        buzz = sum(np.sin(ph * h) / h ** 0.7 for h in range(1, 26))
        y = band(buzz, f1 * 0.8, f1 * 1.25) + 0.45 * band(buzz, f2 * 0.88, f2 * 1.14) + 0.25 * band(buzz, 90, 300)
        save('gumam_%d' % (k + 1), y * np.clip(x / 0.02, 0, 1) * np.clip((sec - x) / 0.045, 0, 1), 0.5)
    # a pencil making a short note
    save('catat', place(0.6, [(0, band(noise(0.16), 2600, 8000) * env(int(SR * 0.16), 0.02, 0.06)), (0.17, band(noise(0.1), 2900, 8000) * env(int(SR * 0.1), 0.01, 0.04)), (0.29, band(noise(0.2), 2300, 7600) * env(int(SR * 0.2), 0.02, 0.07))]), 0.35)
    # sixteen men cheering in a field
    orang = []
    for k in range(34):
        at, sec, f = abs(rng.normal(0.18, 0.2)), rng.uniform(0.7, 1.5), rng.uniform(170, 330)
        x = t(sec)
        ph = PI2 * np.cumsum(f * (1 + 0.16 * np.sin(np.pi * np.clip(x / sec, 0, 1)))) / SR
        v = band(sum(np.sin(ph * h) / h for h in range(1, 12)), 420, 2600)
        orang.append((at, v / (abs(v).max() + 1e-6) * np.clip(x / 0.12, 0, 1) * np.clip((sec - x) / 0.4, 0, 1) * rng.uniform(0.2, 0.6)))
    for k in range(60):
        orang.append((rng.uniform(0.5, 2.4), knock(rng.uniform(900, 1700), 0.05) * rng.uniform(0.1, 0.4)))
    save('sorak', gema(place(2.9, orang), 0.7, 0.35), 0.6)

    # the estate's tune, whistled by somebody who is busy with something else
    b = 0.5
    parts = [(at * b, suling(nada(n + 12), l * b * 0.93, 0.8)) for at, l, n in LAGU[:12]]
    x = place(32 * b, parts)
    save('siul', gema(band(x, 700, 5000), 0.8, 0.25), 0.4)

    # what the head office plays while you wait: a toy organ in three, much too cheerful
    b = 0.36
    kawan = [(3, 7, 10), (3, 7, 10), (-2, 5, 8), (3, 7, 10), (0, 3, 8), (0, 3, 8), (-2, 2, 5), (-2, 2, 5)] * 2
    parts = []
    organ = lambda f, sec, a: (np.sign(np.sin(PI2 * f * t(sec))) * 0.35 + np.sin(PI2 * f * t(sec))) * np.clip(t(sec) / 0.01, 0, 1) * np.clip((sec - t(sec)) / 0.03, 0, 1) * a
    for bar, ch in enumerate(kawan):
        o = bar * 3 * b
        parts += [(o, organ(nada(ch[0]), b * 0.8, 0.5)), (o + b, organ(nada(ch[1]), b * 0.5, 0.25)), (o + b, organ(nada(ch[2]), b * 0.5, 0.25)), (o + 2 * b, organ(nada(ch[1]), b * 0.5, 0.25)), (o + 2 * b, organ(nada(ch[2]), b * 0.5, 0.25))]
    for at, l, n in ((0, 2, 22), (2, 1, 19), (3, 2, 15), (5, 1, 17), (6, 1, 19), (7, 1, 20), (8, 1, 17), (9, 3, 19), (12, 2, 24), (14, 1, 20), (15, 2, 15), (17, 1, 17), (18, 1, 17), (19, 1, 19), (20, 1, 17), (21, 3, 14),
                     (24, 2, 22), (26, 1, 19), (27, 2, 15), (29, 1, 17), (30, 1, 19), (31, 1, 20), (32, 1, 17), (33, 3, 15), (36, 1, 20), (37, 1, 24), (38, 1, 20), (39, 1, 19), (40, 1, 15), (41, 1, 12), (42, 1, 14), (43, 1, 17), (44, 1, 14), (45, 3, 15)):
        parts.append((at * b, organ(nada(n), l * b * 0.92, 0.6)))
    x = band(lingkar(48 * b, parts), 420, 2900)
    ulang('lagu_tunggu', np.tanh(x * 1.2) + band(noise(48 * b), 400, 3000)[:len(x)] * 0.02, 0.5)

    # memories: the same tune, quick and warm, two strings and a flute, a hand on a wooden box
    b = 0.46
    parts = []
    for bar, ch in enumerate(KUNCI):
        o = bar * 4 * b
        parts.append((o, petik(nada(ch[0] - 24), 1.7, 0.15) * 1.2))
        parts.append((o + 2.5 * b, petik(nada(ch[2] - 24), 1.0, 0.15) * 0.8))
        for k, c in enumerate((ch[0], ch[1], ch[2], ch[1] + 12, ch[2], ch[1], ch[0] + 12, ch[2])):
            parts.append((o + k * 0.5 * b, petik(nada(c), 0.9, 0.45) * (0.42 if k % 2 == 0 else 0.3)))
        for q, a in ((0, 0.5), (1.5, 0.3), (2, 0.42), (3.5, 0.25)):
            parts.append((o + q * b, buk(110, 0.16, 0.03, 0.4) * a))
        for q in (1, 3):
            parts.append((o + q * b, knock(520, 0.07) * 0.2))
    for at, l, n in LAGU:
        parts.append((at * b, suling(nada(n), l * b * 0.95, 0.75)))
    ulang('kenangan', gema(lingkar(64 * b, parts), 0.9, 0.28), 0.55)

    # the last night: a slow heart, low strings, pieces of the tune far away
    L = 48.0
    x = np.arange(int(SR * L)) / SR
    alas = sum(a * np.sin(PI2 * round(f * L) / L * x + p) for f, a, p in ((55, 1, 0), (82.4, 0.5, 1), (110.2, 0.3, 2), (55.3, 0.8, 0.5))) * (0.6 + 0.4 * np.sin(PI2 * 3 / L * x))
    parts = []
    for k in range(24):
        parts += [(k * 2.0, buk(52, 0.7, 0.16, 0.2) * 1.5), (k * 2.0 + 0.42, buk(48, 0.6, 0.14, 0.1) * 0.8)]
    for k in range(48):
        parts.append((k * 1.0 + 0.5, knock(260 if k % 4 else 330, 0.12) * (0.18 if k % 2 else 0.3)))
    for at, n in ((0, -12), (6, -14), (12, -9), (18, -17), (24, -16), (30, -7), (36, -17), (42, -12)):
        parts += [(at, petik(nada(n), 5.0, 0.1) * 1.3), (at + 3, petik(nada(n + 7), 3.5, 0.1) * 0.7)]
    for at, l, n in ((8, 3, 12), (11, 1, 15), (12, 2, 14), (14, 3, 12), (32, 3, 10), (35, 1, 8), (36, 5, 7)):
        parts.append((at, suling(nada(n - 12), l * 0.98, 0.5)))
    ulang('malam_akhir', gema(alas * 0.3 + lingkar(L, parts), 1.6, 0.4), 0.55)

    # a drum full of burning paper, and a cart that needs oil
    letup = [(rng.uniform(0, 4.8), knock(rng.uniform(700, 2600), 0.05) * rng.uniform(0.1, 0.7)) for _ in range(70)]
    ulang('api', lingkar(5.0, letup + [(0, band(noise(5.0), 90, 700) * (0.6 + 0.25 * np.sin(PI2 * np.arange(int(SR * 5.0)) / SR / 2.5))), (0, band(noise(5.0), 1800, 6000) * 0.12)]), 0.45)
    ulang('gerobak', lingkar(1.6, [(0, band(noise(1.6), 70, 420) * 0.9), (0.1, derit(0.32, 760, 60) * 0.35), (0.9, derit(0.26, 690, 64) * 0.28), (0.3, buk(95, 0.2, 0.03) * 0.5), (1.12, buk(88, 0.2, 0.03) * 0.4)]), 0.5)


# ================================================================ one key at a time, for the letter the player types
def tik():
    for i, f in enumerate((1700, 1610, 1830)):
        save('tik_%d' % (i + 1), gema(place(0.16, [(0, knock(f, 0.07) + metal(2400 + 90 * i, 0.07) * 0.3 + buk(260, 0.07, 0.01)), (0.062, knock(900, 0.05) * 0.22)]), 0.12, 0.12), 0.6)
    gigi = [(0.02 + 0.021 * k, knock(1250 + 40 * (k % 3), 0.04) * 0.35) for k in range(13)]
    save('tik_geser', gema(place(0.62, [(0, metal(2093, 0.6, 0.7) * 0.5)] + [(0.1 + a, x) for a, x in gigi] + [(0.42, buk(200, 0.18, 0.02))])), 0.55)


# ================================================================ 17 August 2009: Hotman's lullaby, Tumino's dove
def agustus():
    # guitar in three; the second time round somebody hums along
    b = 0.66
    C, G, Am, Em, F, Dm = (-9, 3, 7, 10), (-14, -2, 2, 5), (-12, 0, 3, 7), (-17, -5, -2, 2), (-16, -4, 0, 3), (-7, -7, -4, 0)
    kunci = [C, G, Am, Em, F, C, Dm, G, C, G, Am, Em, F, G, C, C]
    lagu = [(0, 2, 7), (2, 1, 10), (3, 2, 5), (5, 1, 2), (6, 2, 3), (8, 1, 7), (9, 3, 2), (12, 2, 0), (14, 1, 3), (15, 2, 7), (17, 1, 5), (18, 2, 5), (20, 1, 8), (21, 3, 5),
            (24, 2, 7), (26, 1, 10), (27, 2, 10), (29, 1, 5), (30, 2, 12), (32, 1, 10), (33, 3, 7), (36, 1, 8), (37, 1, 7), (38, 1, 3), (39, 2, 5), (41, 1, 2), (42, 6, 3)]

    def gumam(f, sec):
        """A closed mouth: a soft buzz without the top, with a little waver once the note stands."""
        x = t(sec)
        ph = PI2 * np.cumsum(f * (1 + 0.006 * np.sin(PI2 * 5.1 * x) * np.clip((x - 0.25) / 0.5, 0, 1))) / SR
        v = band(sum(np.sin(ph * h) / h ** 1.5 for h in range(1, 9)), 90, 1100)
        return v * np.clip(x / 0.09, 0, 1) * np.clip((sec - x) / 0.14, 0, 1)

    parts = []
    for kali in (0, 48):
        for bar, ch in enumerate(kunci):
            o = (bar * 3 + kali) * b
            parts.append((o, petik(nada(ch[0]), 2.0, 0.15) * 0.95))
            for q, c, a in ((1, ch[1], 0.36), (1.5, ch[2], 0.3), (2, ch[3], 0.36), (2.5, ch[2], 0.26)):
                parts.append((o + q * b, petik(nada(c), 1.4, 0.35) * a))
        for at, l, n in lagu:
            parts.append(((at + kali) * b + 0.02, petik(nada(n), max(l * b, 1.1), 0.5) * 0.75))
            if kali:
                parts.append(((at + kali) * b + 0.03, gumam(nada(n - 12), l * b * 0.97) * 0.42))
    ulang('nina_bobo', gema(lingkar(96 * b, parts), 0.7, 0.2), 0.5)
    # one chord across the strings
    save('petikan', gema(place(1.6, [(0.035 * i, petik(nada(n), 1.4, 0.5) * 0.6) for i, n in enumerate((-21, -14, -9, -5, -2, 3))]), 0.5, 0.2), 0.5)
    # a zebra dove: one long note that rolls, then a run of short ones, each a little lower
    guling = t(0.42)
    panjang = np.sin(PI2 * np.cumsum(900 + 26 * np.sin(PI2 * 27 * guling)) / SR) * np.clip(guling / 0.05, 0, 1) * np.clip((0.42 - guling) / 0.08, 0, 1)
    parts = [(0.0, panjang * 0.8)]
    for i in range(7):
        parts.append((0.5 + 0.125 * i, sapu(905 - 13 * i, 850 - 13 * i, 0.09) * env(int(SR * 0.09), 0.012, 0.035) * (1 - 0.07 * i)))
    save('perkutut', gema(place(1.6, parts), 0.4, 0.15), 0.4)


if __name__ == '__main__':
    pilih = sys.argv[2:] if len(sys.argv) > 2 else ['satuan', 'mesin', 'musik', 'kebun', 'cerita', 'tik', 'agustus']
    for nama in pilih:
        globals()[nama]()
