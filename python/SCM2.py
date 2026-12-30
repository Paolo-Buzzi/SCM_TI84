# SCM Prognose
from SCM0 import q,p,qi
def mit():
  print("Nur die Werte, die zaehlen")
  n=qi("Anzahl Werte")
  s=0
  for i in range(n):
    s+=q("Wert "+str(i+1))
  p("Prognose",s/n,4)

def exp():
  a=q("Alpha")
  print("Prognose 1 unbekannt?")
  print("Dann Ist 1 eingeben")
  f=q("Prognose 1")
  for i in range(qi("Anzahl Ist-Werte")):
    y=q("Ist "+str(i+1))
    p("Fehler %",100*(y-f)/y)
    f=a*y+(1-a)*f
    p("Prognose "+str(i+2),f,4)

def feh():
  y=q("Ist")
  p("Fehler %",100*(y-q("Prognose"))/y)

N=("Mittelwert",
"Exp. Glaettung",
"Prognosefehler")
F=(mit,exp,feh)
