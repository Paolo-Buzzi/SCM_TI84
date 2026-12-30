# SCM Vorteile+CO2
from SCM0 import q,p,qi
def sco():
  s=q("Menge 1")*q("Stueckkosten 1")
  s+=q("Menge 2")*q("Stueckkosten 2")
  p("Getrennt",s)
  p("Vorteil %",100*(s-q("Gemeinsam total"))/s)

def sca():
  r=[]
  for a in "AB":
    m=q("Menge "+a)
    f=q("Fixkosten "+a)
    r.append(f/m+q("Variabel/Stk "+a))
  p("Stueckkosten A",r[0],4)
  p("Stueckkosten B",r[1],4)
  p("Vorteil %",100*(r[0]-r[1])/r[0])

def den():
  print("Stopps = Zustellungen")
  print("+ Abholungen")
  u=q("Umsatz je Stopp")
  l=u*q("Stopps Land")
  l-=q("Fahrzeugkosten Land")
  s=u*q("Stopps Stadt")
  s-=q("Fahrzeugkosten Stadt")
  p("Profit Land",l)
  p("Profit Stadt",s)
  p("Vorteil Stadt",s-l)

def co2():
  s=0
  for i in range(qi("Anzahl Elemente")):
    m=q("Menge "+str(i+1))
    s+=m*q("CO2e je Einheit")
  p("kg CO2e",s,4)

def rei():
  r=q("TTR Vorgaenger")
  p("REI",1 if q("TTS Element")<r else 0)

N=("Scope",
"Scale",
"Density",
"CO2",
"REI: TTR/TTS")
F=(sco,sca,den,co2,rei)
