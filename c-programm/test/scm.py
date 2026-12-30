"""Bedient das Programm wie ein Mensch: Tastenfolgen, Resultate, Bilder."""
import os, subprocess, tempfile
H = os.path.dirname(os.path.abspath(__file__))
K = {c: v for c, v in zip("0123456789", (0x21, 0x22, 0x1A, 0x12, 0x23, 0x1B, 0x13, 0x24, 0x1C, 0x14))}
K |= {".": 0x19, "+": 10, "-": 11, "*": 12, "/": 13, "^": 14, "(": 0x1D, ")": 0x15, "D": 1, "L": 2, "R": 3, "U": 4, "E": 9,
      "C": 15, "Y": 0x35, "W": 0x34, "T": 0x32, "G": 0x31, "B": 0x38, "N": 0x11, "!": 0xFE, "?": 0xFD}
def build():
    exe = os.path.join(tempfile.mkdtemp(), "scm")
    src = [H + "/../src/" + f for f in os.listdir(H + "/../src") if f.endswith(".c")]
    subprocess.run(["gcc", "-DHOST", "-g", "-fsanitize=address,undefined", "-fno-sanitize-recover=all", "-Wall", "-Wextra",
                    "-o", exe, *src, H + "/plat_host.c", "-lm"], check=True)
    return exe
def raw(keys): return bytes(K[c] for c in keys)
def run(exe, keys):
    p = subprocess.run([exe], input=raw(keys), capture_output=True)
    assert p.returncode == 0, p.stderr.decode()[-1500:]
    n = 512 + 320 * 240
    imgs = [p.stdout[i:i + n] for i in range(0, len(p.stdout), n)]
    return [dict(l.split("=", 1) for l in b.strip().split("\n") if "=" in l) for b in p.stderr.decode().split("--\n")[:-1]], imgs
def png(img, path, scale=2):
    from PIL import Image
    pal = [int.from_bytes(img[i * 2:i * 2 + 2], "little") for i in range(256)]
    rgb = [((v >> 10 & 31) * 255 // 31, ((v >> 5 & 31) << 1 | v >> 15) * 255 // 63, (v & 31) * 255 // 31) for v in pal]
    im = Image.new("RGB", (320, 240)); im.putdata([rgb[b] for b in img[512:]])
    im.resize((320 * scale, 240 * scale), Image.NEAREST).save(path)
def fields(s):
    """'36000 225 _ 5' -> Tasten; _ laesst ein Feld leer"""
    return "".join(("" if v == "_" else v) + "E" for v in s.split())
