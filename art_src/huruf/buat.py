"""Cut both typefaces and write them to Art/huruf.   python art_src/huruf/buat.py [output folder]"""
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tebal  # noqa: E402
import teks  # noqa: E402
import ttf  # noqa: E402

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'Art', 'huruf')
    os.makedirs(out, exist_ok=True)
    with ProcessPoolExecutor(4) as pool:
        a, b = tebal.all_glyphs(pool.map), teks.all_glyphs(pool.map)
    # the Blender kit letters signs and the truck with the same outlines
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'bentuk.json'), 'w') as f:
        json.dump({c: [w, [[[round(x), round(y)] for x, y in q] for q in cs]] for c, (w, cs) in a.items()}, f)
    n = ttf.write(os.path.join(out, 'CukilTebal.ttf'), 'Cukil Tebal', a, kern=tebal.KERN, weight=900, xh=700, ascent=860, descent=-190)
    print('CukilTebal', n, 'glyphs')
    n = ttf.write(os.path.join(out, 'CukilTeks.ttf'), 'Cukil Teks', b, kern=teks.KERN, weight=600, xh=teks.XH, cap=teks.CAP, ascent=880, descent=-250)
    print('CukilTeks', n, 'glyphs')
