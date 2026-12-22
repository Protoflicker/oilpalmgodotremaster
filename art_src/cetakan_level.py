"""Turns four in-game captures into the prints on the level-select screen (Art/cetakan/level_N.png)
and draws the chalk sketches for the blocks that are not carved yet (kapur_N.png).

usage: python cetakan_level.py <captures folder> <Art/cetakan folder>
Every print is reduced to a handful of flat inks, like a real multi-block print."""
import sys, os, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

SRC, OUT = sys.argv[1], sys.argv[2]
W, H = 1200, 700
# file, crop (x, y, width), brightness, contrast, spot inks that median-cut would drop
SHOTS = {1: ('c1_a.png', (150, 0, 1500), 1.03, 1.04, ['f2d9a0', 'c4391f']),
         2: ('c2_c.png', (60, 40, 1560), 1.22, 1.08, ['e6efe2', 'e89a3c', '7a4a2c']),
         3: ('c3_i.png', (250, 70, 1510), 1.32, 1.08, ['eef0c4', '9ccf5a', 'b8883c']),
         4: ('c4_0.png', (330, 235, 1180), 1.06, 1.06, ['f07a24', 'f6d3b0', '8a3f1c'])}

def inks(im, n, spots):
    q = im.quantize(n, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    pal = np.array(q.getpalette()[:n * 3], int).reshape(-1, 3)
    pal = np.vstack([pal, [[int(s[i:i + 2], 16) for i in (0, 2, 4)] for s in spots]])
    a = np.asarray(im).astype(int).reshape(-1, 1, 3)
    w = np.array([0.6, 1.0, 0.5])
    idx = np.concatenate([(((b - pal[None]) * w) ** 2).sum(2).argmin(1) for b in np.array_split(a, 24)])
    out = Image.fromarray(idx.reshape(im.height, im.width).astype('uint8'), 'P')
    out.putpalette(list(pal.flatten()))
    return out

for n, (f, (x, y, w), br, ct, spots) in SHOTS.items():
    im = Image.open(os.path.join(SRC, f)).convert('RGB')
    h = int(w * H / W)
    y = min(y, im.height - h)
    im = im.crop((x, y, x + w, y + h)).resize((W, H), Image.LANCZOS)
    im = ImageEnhance.Contrast(ImageEnhance.Brightness(im).enhance(br)).enhance(ct)
    p = os.path.join(OUT, 'level_%d.png' % n)
    inks(im, 10, spots).save(p, optimize=True)
    print('print', n, os.path.getsize(p) // 1024, 'KB')


class Chalk:
    """Loose chalk line: each stroke is drawn twice, slightly off, and broken up by the wood grain."""
    def __init__(self, seed):
        self.r = random.Random(seed)
        self.im = Image.new('L', (W, H), 0)
        self.d = ImageDraw.Draw(self.im)
        self.seed = seed

    def line(self, pts, closed=False, w=5, curve=True, reps=2):
        P = list(pts) + ([pts[0]] if closed else [])
        for _ in range(reps):
            Q = [(px + self.r.uniform(-3, 3), py + self.r.uniform(-3, 3)) for px, py in P]
            path = []
            for i in range(len(Q) - 1):
                p0, p1, p2, p3 = Q[max(i - 1, 0)], Q[i], Q[i + 1], Q[min(i + 2, len(Q) - 1)]
                for k in range(12):
                    t = k / 12
                    if curve:
                        path.append(tuple(0.5 * (2 * p1[a] + (p2[a] - p0[a]) * t + (2 * p0[a] - 5 * p1[a] + 4 * p2[a] - p3[a]) * t * t
                                                 + (3 * p1[a] - p0[a] - 3 * p2[a] + p3[a]) * t ** 3) for a in (0, 1)))
                    else:
                        path.append(tuple(p1[a] + (p2[a] - p1[a]) * t for a in (0, 1)))
            path.append(Q[-1])
            self.d.line(path, fill=255, width=w, joint='curve')

    def circle(self, c, r, **k):
        self.line([(c[0] + math.cos(a * math.tau / 14) * r, c[1] + math.sin(a * math.tau / 14) * r) for a in range(14)], True, **k)

    def rays(self, c, r0, r1, n, **k):
        for i in range(n):
            a = (i + self.r.uniform(-.2, .2)) * math.tau / n
            l = r1 * self.r.uniform(.7, 1)
            self.line([(c[0] + math.cos(a) * r0, c[1] + math.sin(a) * r0), (c[0] + math.cos(a) * l, c[1] + math.sin(a) * l)], reps=1, w=4)

    def palm(self, x, y, h, s=1.0):
        self.line([(x - 26 * s, y), (x - 17 * s, y - h * .5), (x - 20 * s, y - h)])
        self.line([(x + 26 * s, y), (x + 17 * s, y - h * .5), (x + 20 * s, y - h)])
        for a, l in ((-168, 210), (-150, 230), (-128, 215), (-100, 190), (-74, 195), (-48, 220), (-28, 230), (-10, 205)):
            a = math.radians(a)
            tip = (x + math.cos(a) * l * s, y - h + math.sin(a) * l * s * .8 + 60 * s)
            mid = (x + math.cos(a) * l * s * .55, y - h + math.sin(a) * l * s * .75 - 18 * s)
            self.line([(x, y - h), mid, tip], reps=1)

    def dweller(self, x, y, h, torch=-1):
        s = h / 100
        q = lambda *p: [(x + a * s, y - b * s) for a, b in p]
        self.line(q((-7, 97), (8, 97), (6, 82), (0, 74), (-6, 82)), True, w=5, curve=False)
        self.line(q((-5, 88), (-1.5, 86)), w=6, curve=False)
        self.line(q((5.5, 88), (2, 86)), w=6, curve=False)
        for a, b in ((-30, 92), (-24, 106), (-12, 112), (3, 114), (15, 111), (26, 104), (31, 91)):
            self.line(q((a * .2, 97), (a * .7, b + 3), (a, b)), reps=1)
        self.line(q((-6, 78), (-17, 66), (-20, 40), (-16, 18)))
        self.line(q((6, 78), (17, 66), (21, 40), (18, 16)))
        self.line(q((-16, 18), (-10, 24), (-6, 14), (0, 23), (6, 13), (11, 22), (18, 16)), curve=False)
        for a in (-9, -2, 5, 11):
            self.line(q((a * .6, 72), (a, 30)), reps=1, w=4)
        self.line(q((-6, 14), (-7, 0)), w=6)
        self.line(q((7, 13), (8, 0)), w=6)
        c = (x + torch * 27 * s, y - 50 * s)
        self.circle(c, 5 * s, w=5)
        self.rays(c, 8 * s, 19 * s, 12)

    def save(self, name):
        rng = np.random.default_rng(self.seed)
        g = np.asarray(Image.fromarray((rng.random((H // 2, W // 9)) * 255).astype('uint8')).resize((W, H), Image.BILINEAR)) / 255.0
        f = np.asarray(Image.fromarray((rng.random((H // 2, W // 2)) * 255).astype('uint8')).resize((W, H), Image.BILINEAR)) / 255.0
        a = np.asarray(self.im.filter(ImageFilter.GaussianBlur(0.8))).astype(float) * np.clip(g * 1.2 + f * 1.1 - 0.62, 0, 1)
        out = np.zeros((H, W, 4), 'uint8')
        out[..., :3] = 255
        out[..., 3] = np.clip(a, 0, 255).astype('uint8')
        p = os.path.join(OUT, name)
        Image.fromarray(out).save(p, optimize=True)
        print('chalk', name, os.path.getsize(p) // 1024, 'KB')


c = Chalk(2)                                                    # night: owl box, moon, dweller, hut
c.circle((300, 120), 92); c.rays((300, 120), 118, 200, 18)
c.line([(118, 640), (124, 250)]); c.line([(140, 640), (146, 250)])
c.line([(60, 150), (228, 176), (222, 262), (66, 240)], True, curve=False); c.line([(42, 160), (112, 96), (250, 180)], curve=False)
c.circle((186, 218), 14)
c.dweller(610, 640, 400)
c.line([(830, 610), (830, 500), (950, 430), (1078, 506), (1072, 612)], curve=False); c.line([(800, 512), (950, 424), (1108, 516)], curve=False)
c.line([(922, 612), (922, 534), (978, 534), (978, 612)], curve=False)
c.line([(0, 640), (300, 632), (520, 640)]); c.line([(700, 636), (1200, 622)]); c.line([(430, 700), (820, 622)], curve=False); c.line([(1010, 700), (900, 622)], curve=False)
c.save('kapur_2.png')

c = Chalk(3)                                                    # midnight: two dwellers on the log bridge
c.circle((610, 90), 42); c.rays((610, 90), 62, 150, 22)
c.dweller(400, 560, 300); c.dweller(806, 540, 210)
for x0, x1 in ((-60, 470), (170, 540), (420, 640), (640, 730), (880, 820), (1130, 905), (1330, 980)):
    c.line([(x0, 700), (x1, 520)], curve=False)
c.line([(0, 520), (330, 512)]); c.line([(470, 514), (760, 510)]); c.line([(850, 510), (1200, 516)])
c.line([(0, 470), (300, 464)]); c.line([(60, 540), (62, 440)], curve=False); c.line([(1060, 470), (1200, 478)]); c.line([(1080, 560), (1078, 448)], curve=False)
c.palm(1050, 440, 180, .72); c.palm(140, 440, 150, .6)
c.save('kapur_3.png')

c = Chalk(4)                                                    # before dawn: the tiger between the rows
c.palm(560, 420, 210, 1.15); c.palm(1030, 560, 330, 1.0)
c.line([(128, 392), (170, 446), (250, 462), (330, 440), (404, 398), (520, 378), (640, 384), (720, 378), (762, 366), (782, 334), (806, 362), (838, 340), (850, 384), (872, 430), (836, 462), (786, 470)])
c.line([(786, 470), (742, 520), (764, 590), (786, 618), (730, 622), (694, 560), (652, 500), (560, 506), (470, 494), (436, 540), (360, 590), (304, 606), (296, 580), (356, 536), (376, 470), (384, 420)])
c.line([(680, 512), (640, 566), (650, 616), (606, 612), (600, 540), (606, 506)])
c.circle((822, 400), 7, w=5); c.line([(842, 440), (812, 446)])
for a, b in (((470, 386), (484, 450)), ((520, 380), (530, 470)), ((570, 380), (586, 446)), ((624, 384), (632, 476)), ((676, 382), (690, 450)), ((430, 396), (424, 452)), ((198, 448), (190, 470)), ((258, 452), (256, 476)), ((740, 384), (752, 430))):
    c.line([a, ((a[0] + b[0]) / 2 + 12, (a[1] + b[1]) / 2), b], w=7, reps=2)
c.line([(0, 628), (320, 620), (700, 634), (1200, 616)])
for x in range(60, 1180, 86):
    c.line([(x, 640), (x + c.r.uniform(-16, 16), 590)], reps=1); c.line([(x + 12, 642), (x + 26, 602)], reps=1)
c.save('kapur_4.png')
