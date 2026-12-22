"""A board to cut letters on: draw and cut polygons, then trace what is left into outlines."""
import math
import random

import numpy as np
from PIL import Image, ImageDraw

K = 2                 # pixels per font unit
X0, Y0 = 160, 330     # margin left and below the baseline (font units)
W, H = 1240, 1280     # board size (font units)


class Papan:
    def __init__(self, seed=1, wob=0.0):
        self.im = Image.new('L', (W * K, H * K), 0)
        self.d = ImageDraw.Draw(self.im)
        self.r = random.Random(seed)
        self.wob = wob

    def _px(self, pts, wob=None):
        w = self.wob if wob is None else wob
        r = self.r
        return [((x + r.uniform(-w, w) + X0) * K, (H - Y0 - y - r.uniform(-w, w)) * K) for x, y in pts]

    def poly(self, pts, v=255, wob=None):
        self.d.polygon(self._px(pts, wob), fill=v)
        return self

    def cut(self, pts, wob=None):
        return self.poly(pts, 0, wob)

    def slit(self, x0, y0, x1, y1, w, v=0, bias=0.5):
        """One push of the gouge: a lens, widest at bias along its length."""
        dx, dy = x1 - x0, y1 - y0
        ln = math.hypot(dx, dy)
        nx, ny = -dy / ln * w / 2, dx / ln * w / 2
        pts = []
        prof = [(0, 0), (0.12, 0.55), (bias * 0.66, 0.93), (bias, 1), (1 - (1 - bias) * 0.66, 0.93), (0.88, 0.55), (1, 0)]
        for t, k in prof:
            pts.append((x0 + dx * t + nx * k, y0 + dy * t + ny * k))
        for t, k in reversed(prof[1:-1]):
            pts.append((x0 + dx * t - nx * k, y0 + dy * t - ny * k))
        return self.poly(pts, v)

    def stroke(self, x0, y0, x1, y1, w0, w1=None, mid=None, v=255):
        """A cut stroke with its own width at each end and in the middle (flared ends)."""
        w1 = w0 if w1 is None else w1
        mid = (w0 + w1) / 2 if mid is None else mid
        dx, dy = x1 - x0, y1 - y0
        ln = math.hypot(dx, dy) or 1
        nx, ny = -dy / ln / 2, dx / ln / 2
        xm, ym = (x0 + x1) / 2, (y0 + y1) / 2
        return self.poly([(x0 + nx * w0, y0 + ny * w0), (xm + nx * mid, ym + ny * mid), (x1 + nx * w1, y1 + ny * w1),
                          (x1 - nx * w1, y1 - ny * w1), (xm - nx * mid, ym - ny * mid), (x0 - nx * w0, y0 - ny * w0)], v)

    # -------------------------------------------------------------- tracing
    def trace(self, eps=1.6, drop=60):
        a = np.pad((np.asarray(self.im) > 127).astype(np.int8), 1)
        # directed pixel edges with the filled side on the right hand (clockwise outlines, y up)
        nxt = {}

        def add(p, q):
            nxt.setdefault(p, []).append(q)
        up = np.argwhere((a[1:, :] == 1) & (a[:-1, :] == 0))         # top edges: left -> right
        for y, x in up:
            add((x, y + 1), (x + 1, y + 1))
        dn = np.argwhere((a[:-1, :] == 1) & (a[1:, :] == 0))         # bottom edges: right -> left
        for y, x in dn:
            add((x + 1, y + 1), (x, y + 1))
        rt = np.argwhere((a[:, :-1] == 1) & (a[:, 1:] == 0))         # right edges: down
        for y, x in rt:
            add((x + 1, y), (x + 1, y + 1))
        lf = np.argwhere((a[:, 1:] == 1) & (a[:, :-1] == 0))         # left edges: up
        for y, x in lf:
            add((x + 1, y + 1), (x + 1, y))
        out = []
        while nxt:
            s = next(iter(nxt))
            loop, p, prev = [], s, None
            while True:
                qs = nxt[p]
                if len(qs) > 1 and prev is not None:
                    d = (p[0] - prev[0], p[1] - prev[1])             # at a touching corner turn right
                    qs.sort(key=lambda q: -(d[0] * (q[1] - p[1]) - d[1] * (q[0] - p[0])))
                q = qs.pop(0)
                if not qs:
                    del nxt[p]
                loop.append(p)
                prev, p = p, q
                if p == s:
                    break
            pts = [((x - 1) / K - X0, H - Y0 - (y - 1) / K) for x, y in loop]
            ar = abs(sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1] for i in range(len(pts)))) / 2
            if ar < drop:
                continue
            i0 = max(range(len(pts)), key=lambda i: (pts[i][0] - pts[0][0]) ** 2 + (pts[i][1] - pts[0][1]) ** 2)
            half = [_rdp(pts[:i0 + 1], eps), _rdp(pts[i0:] + pts[:1], eps)]
            out.append(half[0][:-1] + half[1][:-1])
        return out


def _rdp(p, eps):
    keep = {0, len(p) - 1}
    st = [(0, len(p) - 1)]
    P = np.array(p)
    while st:
        a, b = st.pop()
        if b - a < 2:
            continue
        d = P[b] - P[a]
        ln = math.hypot(*d) or 1e-9
        q = P[a + 1:b] - P[a]
        dist = np.abs(q[:, 0] * d[1] - q[:, 1] * d[0]) / ln
        i = int(dist.argmax())
        if dist[i] > eps:
            i += a + 1
            keep.add(i)
            st += [(a, i), (i, b)]
    return [p[i] for i in sorted(keep)]
