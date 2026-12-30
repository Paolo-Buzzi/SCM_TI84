"""Tippt jede Uebungsaufgabe mit ihren echten Werten Taste fuer Taste ein und misst die Wartezeit.
python3 tempo_ez80.py PFAD/ez80 PFAD/scm.bin [zweites.bin zum Vergleich]
Zeiten in ms bei 48 MHz: Echo = Taste bis Zeichen sichtbar, Resultat = Taste bis alles nachgefuehrt ist."""
import subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from scm import *
from test_aufgaben import A
T = [a for a in A if isinstance(a[0], int)]
def one(x):
    b, t = x
    e = subprocess.run([sys.argv[1], b], input=raw(t[1]), capture_output=True, env={"TIMES": "1"}).stderr.decode()
    return [tuple(map(float, l.split()[2:])) for l in e.split("\n") if l.startswith("K ")]
def main():
    for b in sys.argv[2:]:
        with ThreadPoolExecutor(4) as ex: R = list(ex.map(one, [(b, t) for t in T]))
        print(b, "\nAufgabe Tasten  Echo Ø/max   Resultat Ø/max   Rechenzeit ganze Aufgabe")
        for t, r in zip(T, R):
            f = r[2:]                          # ohne die zwei Menuetasten
            print(f"{t[0]:7} {len(r):6} {sum(k[0] for k in f)/len(f):7.0f}/{max(k[0] for k in f):3.0f} {sum(k[1] for k in f)/len(f):9.0f}/{max(k[1] for k in f):3.0f} {sum(k[2] for k in r)/1000:14.1f} s")
        f = [k for r in R for k in r[2:]]; m = [k for r in R for k in r[:2]]
        print(f"alle: {len(f)} Tasten, Echo Ø {sum(k[0] for k in f)/len(f):.0f} max {max(k[0] for k in f):.0f}, Resultat Ø {sum(k[1] for k in f)/len(f):.0f} max {max(k[1] for k in f):.0f}, Menü Ø {sum(k[1] for k in m)/len(m):.0f} max {max(k[1] for k in m):.0f}")
if __name__ == "__main__": main()
