# Dauertest mit Zufallseingaben auf dem emulierten Prozessor, mit Schreibwaechter:
# python3 dauertest_ez80.py ENDE_BSS ANFANG_DATA VON BIS PFAD/ez80 PFAD/scm.bin  (Adressen aus z80-none-elf-nm: ___bss_high, ___data_low)
import sys,random,subprocess,time; 
from concurrent.futures import ThreadPoolExecutor
from scm import *
exe=build(); BSS=sys.argv[1]; cnt=[4,4,6,4,5,5]; t0=time.time()
def keys(seed):
    r=random.Random(seed); k=""
    for _ in range(r.randint(1,3)):
        c=r.randrange(6); k+=f"{c+1}{r.randint(1,cnt[c])}"
        if seed%2: k+="".join(("" if r.random()<.1 else str(round(10**r.uniform(-2,9),r.randint(0,2))))+"E" for _ in range(r.randint(3,20)))+"T!Y"
        else: k+="".join(r.choice("0123456789.+-*/^()DLRUEECBNTWE") for _ in range(r.randint(30,120)))
        k+="!YY"
    return k
def one(s):
    k=keys(s); h=run(exe,k)[1]
    p=subprocess.run(sys.argv[5:7],input=raw(k+"G"),capture_output=True,env={'BSS':BSS,'DATA':sys.argv[2]},timeout=60)
    N=77312; o=p.stdout; e=p.stderr.decode()
    same=len(o)==N*len(h) and all(h[i][512:]==o[i*N+512:(i+1)*N] for i in range(len(h)))
    return s,same,p.returncode,'ende=2' in e,int(e.split('stack=')[1].split()[0]),e
with ThreadPoolExecutor(4) as ex: R=list(ex.map(one,range(int(sys.argv[3]),int(sys.argv[4]))))
bad=[x for x in R if not x[1] or x[2] or not x[3]]
print(len(R),'Laeufe, Probleme:',len(bad),'max. Stapel',max(x[4] for x in R),'Byte',round(time.time()-t0),'s')
for b in bad[:4]: print(b, keys(b[0])[:80])
