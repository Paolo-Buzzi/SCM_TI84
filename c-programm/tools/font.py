"""Erzeugt src/font.c: Inter (SIL Open Font License) als 4-stufige Bitmap-Schrift."""
import glob, os, sys
from PIL import Image, ImageDraw, ImageFont
here = os.path.dirname(os.path.abspath(__file__))
# font.py [SCHRIFTORDNER [PROJEKTORDNER]]; ohne Projektordner fuer SCMPRO
proj = sys.argv[2] if len(sys.argv) > 2 else here + "/.."
src = "".join(open(f, encoding="utf-8").read() for f in glob.glob(proj + "/src/*.c") if not f.endswith("font.c"))
extra = sorted({c for c in src if ord(c) > 126})
chars = [chr(i) for i in range(32, 127)] + extra
D = sys.argv[1] if len(sys.argv) > 1 else "/usr/share/fonts/opentype/inter/"
out = ['/* erzeugt von tools/font.py aus der Schrift Inter (SIL Open Font License 1.1) */', '#include "ui.h"',
       "const uint16_t extra_cp[] = {%s};" % ",".join(str(ord(c)) for c in extra), "const uint8_t extra_n = %d;" % len(extra)]
S = 4
def used(*pat):                                  # nur Zeichen, die in dieser Schrift vorkommen
    import re
    t = "".join("".join(re.findall(p, src)) for p in pat)
    return set(t)
name = r'\{"([^"]*)", "[^"]*", '
main = open(proj + "/src/main.c", encoding="utf-8").read()
L = used(name, r'F_L[^;\n]*"([^"]*)"') | set("0123456789")
M = used(name, r'F_M[^;\n]*"([^"]*)"', r'"([^":;]*)"(?= :|\)|;)') | set("0123456789.'-–zugrossNr ")
sub = [None, M, L] if proj != (sys.argv[2:] or [0])[0] else [None] * 3
specs = [("Inter-Medium.otf", 11.5, 14, 11), ("Inter-Bold.otf", 12, 15, 12), ("Inter-Bold.otf", 15, 18, 14)]
for n, (fn, size, h, base) in enumerate(specs):
    f = ImageFont.truetype(D + fn, size)
    W, O, B = [], [], []
    for c in chars:
        w = max(2, round(f.getlength(c)))
        if sub[n] is not None and c not in sub[n]: W.append(w); O.append(0); continue
        im = Image.new("L", (w, h), 0)
        ImageDraw.Draw(im).text((0, base), c, font=f, fill=255, anchor="ls")
        px = im.load()
        W.append(w); O.append(len(B))
        for y in range(h):
            for x in range(0, w, 4):
                b = 0
                for k in range(4):
                    v = px[x + k, y] if x + k < w else 0
                    b = b << 2 | min(3, int((v / 255) ** 0.8 * 3 + 0.5))
                B.append(b)
    for nm, t, a in (("w", "uint8_t", W), ("o", "uint16_t", O), ("d", "uint8_t", B)):
        out.append("static const %s f%d%s[] = {%s};" % (t, n, nm, ",".join(map(str, a))))
out.append("const Font fonts[3] = {%s};" % ",".join("{%d,f%dw,f%do,f%dd}" % (s[2], i, i, i) for i, s in enumerate(specs)))
open(proj + "/src/font.c", "w", encoding="utf-8").write("\n".join(out) + "\n")
print('M:', ''.join(sorted(M)), '\nL:', ''.join(sorted(L)))
print(len(chars), "Zeichen, extra:", "".join(extra))
