"""Vergleicht jeden Bildschirm der PC-Fassung mit dem echten Rechnercode auf CEmus eZ80-Kern.

Vorbereitung: CEmu-Quelltext holen, dann im Ordner core:
  gcc -O2 -w -std=gnu11 -I. PFAD/test/ez80.c cpu.c registers.c -o ez80
  convbin -j elf -k bin -i bin/SCMPRO.obj -o scm.bin
Aufruf: python3 vergleich_ez80.py PFAD/ez80 PFAD/scm.bin
"""
import subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from scm import *
from test_aufgaben import A
exe = build()
def one(t):
    keys = "!" + t[1][0] + "!" + t[1][1:] + "!T!YYY!"
    out = []
    for env in ({}, {"RATE": "70"}):          # RATE: alle 70 ms eine Taste, auch waehrend des Zeichnens
        k = keys if not env else t[1] + "!"
        want = b"".join(run(exe, k)[1])
        got = subprocess.run(sys.argv[1:3], input=raw(k), capture_output=True, env=env).stdout
        N = 512 + 76800
        out.append(len(want) != len(got) or any(want[i + 512:i + N] != got[i + 512:i + N] for i in range(0, len(want), N)))
    return t[0], out
with ThreadPoolExecutor(4) as ex: R = list(ex.map(one, A))
bad = [r for r in R if any(r[1])]
print(len(R), "Faelle, abweichend:", len(bad), bad)
sys.exit(bool(bad))
