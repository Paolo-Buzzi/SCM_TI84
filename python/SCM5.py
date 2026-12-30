# SCM Vorteile+CO2
from SCM0 import q,p,qi
def sco():
  s=q("Produktion 1")*q("Stueckkosten 1")
  s+=q("Produktion 2")*q("Stueckkosten 2")
  g=q("Gesamtkosten 1+2")
  p("Kosten getrennt",s)
  p("Verbundvorteil %",100*(s-g)/s)

def sca():
  r=[]
  for a in "12":
    m=q("Produktion "+a)
    f=q("Fixkosten "+a)
    r.append(f/m+q("Var. Stueckkosten "+a))
  p("Stueckkosten 1",r[0],4)
  p("Stueckkosten 2",r[1],4)
  p("Skalenvorteil %",100*(r[0]-r[1])/r[0])

def den():
  u=q("Umsatz je Stopp")
  r=[]
  for a in ("Land","Stadt"):
    print(a)
    s=q("Zustellungen")
    s+=q("Abholungen")
    r.append(u*s-q("Fahrzeugkosten"))
  p("Profit Land",r[0])
  p("Profit Stadt",r[1])
  p("Dichtevorteil",r[1]-r[0])

def co2():
  s=q("Material Menge")*q("Material CO2e")
  s+=q("Energie Menge")*q("Energie CO2e")
  for i in range(qi("Weitere Elemente",0)):
    m=q("Menge")
    s+=m*q("CO2e je Einheit")
  p("kg CO2e",s)

def rei():
  r=q("TTR Element 1")
  p("REI",1 if q("TTS Element 2")<r else 0)

N=("Scope",
"Scale",
"Density",
"CO2",
"REI: TTR/TTS")
F=(sco,sca,den,co2,rei)
