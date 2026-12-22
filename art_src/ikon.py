"""Ikon gim: topeng penghuni kebun dengan mahkota pelepah, dicukil di atas tinta hitam.
Pakai: python ikon.py <berkas.svg>"""
import math, random, sys

r = random.Random(11)
def P(pts): return ' '.join('%.1f,%.1f' % p for p in pts)
def gore(a, b, w, perut=.4):
    dx, dy = b[0]-a[0], b[1]-a[1]; l = math.hypot(dx, dy); nx, ny = -dy/l*w/2, dx/l*w/2
    f = lambda t, k: (a[0]+dx*t+nx*k, a[1]+dy*t+ny*k)
    return [a, f(perut*.55, .8), f(perut, 1), f(perut+(1-perut)*.5, .75), b,
            f(perut+(1-perut)*.5, -.75), f(perut, -1), f(perut*.55, -.8)]

TINTA, BULAN, SINAR = '#0b0d18', '#f3e7bd', '#4d5776'
HIJAU, HIJAU_TERANG = '#3f6a35', '#9cc24a'
KAYU, KAYU_GELAP, API = '#dcc48f', '#8f6f45', '#ff9a2e'
S = ['<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">']

# papan tinta bertepi kasar
e = []
for (x0, y0, x1, y1, nx, ny) in ((5,5,251,5,0,-1), (251,5,251,251,1,0), (251,251,5,251,0,1), (5,251,5,5,-1,0)):
    t = .02
    while t < .98:
        k = r.uniform(-2.5, 2.5); e.append((x0+(x1-x0)*t+nx*k, y0+(y1-y0)*t+ny*k)); t += r.uniform(.07, .16)
S.append('<polygon fill="%s" points="%s"/>' % (TINTA, P(e)))

# bulan dan sinarnya
c, R = (128, 128), 92
for i in range(26):
    a = i*math.tau/26 + r.uniform(-.05, .05); d = (math.cos(a), math.sin(a)); l = r.uniform(150, 172)
    q = (min(max(c[0]+d[0]*l, 15), 241), min(max(c[1]+d[1]*l, 15), 241))
    p = (c[0]+d[0]*(R+9), c[1]+d[1]*(R+9))
    if math.hypot(q[0]-p[0], q[1]-p[1]) > 10:
        S.append('<polygon fill="%s" points="%s"/>' % (SINAR, P(gore(p, q, 9))))
S.append('<circle cx="%d" cy="%d" r="%d" fill="%s"/>' % (c[0], c[1], R, BULAN))

# mahkota: sembilan pelepah tebal yang memotong lingkar bulan
akar = (128, 118)
for ang, l, w in ((-176, 106, 22), (-8, 104, 22), (-158, 116, 24), (-24, 114, 24), (-138, 118, 25),
                  (-44, 116, 25), (-116, 110, 25), (-66, 108, 25), (-91, 112, 26)):
    a = math.radians(ang); d = (math.cos(a), math.sin(a)*.92)
    b = (akar[0]+d[0]*22, akar[1]+d[1]*22); tip = (akar[0]+d[0]*l, akar[1]+d[1]*l + (10 if abs(ang+90) > 60 else 0))
    S.append('<polygon fill="%s" points="%s"/>' % (TINTA, P(gore(b, (tip[0]+d[0]*5, tip[1]+d[1]*5), w+9, .5))))
    S.append('<polygon fill="%s" points="%s"/>' % (HIJAU, P(gore(b, tip, w, .5))))
    m = lambda t: (b[0]+(tip[0]-b[0])*t, b[1]+(tip[1]-b[1])*t)
    S.append('<polygon fill="%s" points="%s"/>' % (HIJAU_TERANG, P(gore(m(.28), m(.93), w*.34, .4))))

# topeng: pangkal pelepah yang digergaji
k, o = 330.0, (128, 176)
muka = [(-.05,.2),(.05,.2),(.105,.06),(.15,-.1),(.175,-.2),(.06,-.235),(-.05,-.225),(-.18,-.21),(-.15,-.09),(-.1,.07)]
T = lambda L, g=1.0: [(o[0]+x*k*g, o[1]+y*k*g) for x, y in L]
S.append('<polygon fill="%s" points="%s"/>' % (TINTA, P(T(muka, 1.12))))
S.append('<polygon fill="%s" points="%s"/>' % (KAYU, P(T(muka))))
S.append('<polygon fill="%s" points="%s"/>' % (KAYU_GELAP, P(T([(.004,.05),(.05,.2),(.105,.06),(.15,-.1),(.175,-.2),(.06,-.235),(0,-.09)]))))
for s in (-1, 1):
    S.append('<polygon fill="%s" points="%s"/>' % (TINTA, P(T([(-.140*s,-.050),(-.020*s,-.008),(-.020*s,-.066),(-.118*s,-.122)]))))
    S.append('<polygon fill="%s" points="%s"/>' % (API, P(T([(-.112*s,-.070),(-.076*s,-.040),(-.038*s,-.044),(-.076*s,-.084)]))))
S.append('<polygon fill="%s" points="%s"/>' % (TINTA, P(gore((o[0]-20, o[1]+38), (o[0]+20, o[1]+35), 9, .5))))
S.append('</svg>')
open(sys.argv[1], 'w', encoding='utf-8', newline='\n').write('\n'.join(S) + '\n')
