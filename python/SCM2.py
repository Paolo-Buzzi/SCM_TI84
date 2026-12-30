# SCM Prognose
from SCM0 import q,p,qi
def mit():
  print("Nur Werte, die zaehlen")
  n=qi("Anzahl Perioden")
  s=0
  for i in range(n):
    s+=q("Wert "+str(i+1))
  p("Prognose",s/n)

def exp():
  a=q("Alpha")
  f=q("Prognose 1 (0=Ist 1)",0)
  n=qi("Anzahl Ist-Werte")
  s=0
  for i in range(n):
    y=q("Ist "+str(i+1))
    s+=y
    if i==0:
      if f==0:
        f=y
      p("Prognose 1",f)
    f=a*y+(1-a)*f
    p("Prognose "+str(i+2),f)
  p("Einfacher Mittelwert",s/n)

def feh():
  y=q("Ist")
  p("Fehler %",100*(y-q("Prognose"))/y)

N=("Mittelwert",
"Exp. Glaettung",
"Prognosefehler")
F=(mit,exp,feh)
