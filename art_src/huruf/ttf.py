"""A very small TrueType writer: straight-line glyphs only, which is all a knife can cut.

write(path, family, glyphs, ...) where glyphs = {char: (advance, [contour, ...])}
A contour is a list of (x, y) font units. Outer contours run clockwise, holes the other way.
"""
import struct


def _pad(b):
    return b + b'\0' * (-len(b) % 4)


def _sum(b):
    b = _pad(b)
    return sum(struct.unpack('>%dI' % (len(b) // 4), b)) & 0xFFFFFFFF


def _glyf(contours):
    contours = [c for c in contours if len(c) >= 3]
    if not contours:
        return b'', (0, 0, 0, 0), 0, 0
    pts = [(int(round(x)), int(round(y))) for c in contours for x, y in c]
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    box = (min(xs), min(ys), max(xs), max(ys))
    out = struct.pack('>hhhhh', len(contours), *box)
    n = -1
    for c in contours:
        n += len(c)
        out += struct.pack('>H', n)
    out += struct.pack('>H', 0)
    flags, xb, yb, px, py = b'', b'', b'', 0, 0
    for x, y in pts:
        dx, dy, f = x - px, y - py, 1
        px, py = x, y
        if dx == 0:
            f |= 16
        elif -256 < dx < 256:
            f |= 2 | (16 if dx > 0 else 0)
            xb += bytes([abs(dx)])
        else:
            xb += struct.pack('>h', dx)
        if dy == 0:
            f |= 32
        elif -256 < dy < 256:
            f |= 4 | (32 if dy > 0 else 0)
            yb += bytes([abs(dy)])
        else:
            yb += struct.pack('>h', dy)
        flags += bytes([f])
    return _pad(out + flags + xb + yb), box, len(pts), len(contours)


def write(path, family, glyphs, upm=1000, ascent=900, descent=-260, gap=0, weight=400, kern=None, xh=480, cap=700, style='Regular'):
    chars = sorted(glyphs, key=ord)
    order = [None] + chars                       # glyph 0 is .notdef
    notdef = (500, [[(60, 0), (60, 700), (440, 700), (440, 0)], [(120, 60), (380, 60), (380, 640), (120, 640)]])
    data, loca, hmtx, boxes, mp, mc = b'', [0], b'', [], 0, 0
    for ch in order:
        adv, cs = notdef if ch is None else glyphs[ch]
        g, box, np_, nc = _glyf(cs)
        data += g
        loca.append(len(data))
        hmtx += struct.pack('>Hh', int(round(adv)), box[0])
        boxes.append((box, adv, bool(g)))
        mp, mc = max(mp, np_), max(mc, nc)
    real = [b for b in boxes if b[2]]
    x0, y0 = min(b[0][0] for b in real), min(b[0][1] for b in real)
    x1, y1 = max(b[0][2] for b in real), max(b[0][3] for b in real)
    n = len(order)
    # cmap format 4
    segs, codes = [], [(ord(c), i + 1) for i, c in enumerate(chars)]
    for c, i in codes:
        if segs and c == segs[-1][1] + 1 and i - c == segs[-1][2]:
            segs[-1][1] = c
        else:
            segs.append([c, c, i - c])
    segs.append([0xFFFF, 0xFFFF, 1])
    sc = len(segs)
    e = 0
    while 2 ** (e + 1) <= sc:
        e += 1
    sr = 2 * 2 ** e
    sub = struct.pack('>HHHH', sc * 2, sr, e, sc * 2 - sr) + b''.join(struct.pack('>H', s[1]) for s in segs) + b'\0\0' \
        + b''.join(struct.pack('>H', s[0]) for s in segs) + b''.join(struct.pack('>H', s[2] & 0xFFFF) for s in segs) + b'\0\0' * sc
    sub = struct.pack('>HHH', 4, len(sub) + 6, 0) + sub
    cmap = struct.pack('>HH', 0, 2) + struct.pack('>HHI', 0, 3, 20) + struct.pack('>HHI', 3, 1, 20) + sub
    ps = (family + '-' + style).replace(' ', '')
    names = {1: family, 2: style, 3: ps + ' 1.0', 4: family + ' ' + style, 5: 'Version 1.0', 6: ps}
    recs, store = b'', b''
    for pid, eid, lid in ((3, 1, 0x409),):
        for k in sorted(names):
            s = names[k].encode('utf-16-be')
            recs += struct.pack('>HHHHHH', pid, eid, lid, k, len(s), len(store))
            store += s
    name = struct.pack('>HHH', 0, len(names), 6 + len(recs)) + recs + store
    avg = int(sum(b[1] for b in boxes) / n)
    os2 = struct.pack('>HhHHHhhhhhhhhhhh', 4, avg, weight, 5, 0, 650, 600, 0, 75, 650, 600, 0, 350, 50, 300, 0) + bytes(10) \
        + struct.pack('>IIII', 3, 0, 0, 0) + b'PLNT' + struct.pack('>HHHhhhHHIIhhHHH', 0x40, min(map(ord, chars)), max(map(ord, chars)),
                                                                  ascent, descent, gap, max(ascent, y1), max(-descent, -y0), 1, 0, xh, cap, 0, 32, 2)
    T = {
        'OS/2': os2, 'cmap': cmap, 'glyf': data, 'hmtx': hmtx, 'name': name,
        'head': struct.pack('>IIIIHHQQhhhhHHhhh', 0x10000, 0x10000, 0, 0x5F0F3CF5, 0x0B, upm, 0, 0, x0, y0, x1, y1, 0, 8, 2, 1, 0),
        'hhea': struct.pack('>IhhhHhhhhhhhhhhhH', 0x10000, ascent, descent, gap, int(max(b[1] for b in boxes)), x0, 0, x1, 1, 0, 0, 0, 0, 0, 0, 0, n),
        'loca': struct.pack('>%dI' % len(loca), *loca),
        'maxp': struct.pack('>IHHHHHHHHHHHHHH', 0x10000, n, mp, mc, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0),
        'post': struct.pack('>IIhhIIIII', 0x30000, 0, -100, 50, 0, 0, 0, 0, 0),
    }
    if kern:
        ix = {c: i + 1 for i, c in enumerate(chars)}
        ps_ = sorted((ix[a], ix[b], v) for (a, b), v in kern.items() if a in ix and b in ix)
        k = 0
        while 2 ** (k + 1) <= len(ps_):
            k += 1
        body = struct.pack('>HHHH', len(ps_), 6 * 2 ** k, k, 6 * (len(ps_) - 2 ** k)) + b''.join(struct.pack('>HHh', *p) for p in ps_)
        T['kern'] = struct.pack('>HH', 0, 1) + struct.pack('>HHH', 0, len(body) + 6, 1) + body
    tags = sorted(T)
    k = 0
    while 2 ** (k + 1) <= len(tags):
        k += 1
    head = struct.pack('>IHHHH', 0x10000, len(tags), 16 * 2 ** k, k, 16 * (len(tags) - 2 ** k))
    off, dirs, body = 12 + 16 * len(tags), b'', b''
    for t in tags:
        dirs += t.encode() + struct.pack('>III', _sum(T[t]), off + len(body), len(T[t]))
        body += _pad(T[t])
    font = head + dirs + body
    adj = (0xB1B0AFBA - _sum(font)) & 0xFFFFFFFF
    p = off + sum(len(_pad(T[t])) for t in tags if t < 'head') + 8
    font = font[:p] + struct.pack('>I', adj) + font[p + 4:]
    open(path, 'wb').write(font)
    return n
