# SCM Beschaffung
from SCM0 import q,p,qi,w
from math import sqrt
def eoq():
  b=q("Jahresbedarf")
  k=q("Kosten je Bestellung")
  c=q("Preis je Stueck")
  s=q("Lagersatz %")
  l=c*s/100
  x=sqrt(2*b*k/l)
  p("Bestellmenge",x)
  p("Bestellungen/Jahr",b/x)
  p("Bestellungen/Monat",b/x/12)
  p("Mittl. Bestand",x/2)
  p("Reichweite Monate",6*x/b)
  p("Reichweite Tage",180*x/b,1)
  p("Kosten/Jahr",b*k/x+x*l/2)
  y=q("Aktuelle Menge (0=nein)")
  if y:
    p("Bestand aktuell",y/2)
    p("Kosten aktuell",b*k/y+y*l/2)
    if x<y:
      print("Neu: oefter bestellen")
    elif x>y:
      print("Neu: seltener bestellen")

def kra():
  r=[]
  for i in range(qi("Anzahl Produkte")):
    print("Produkt",i+1)
    e=q("Einkaufspreis")
    v=q("Verkaufspreis")
    g=q("VRL")
    h=q("nicht VRL")
    r.append(((v-e)*(g+h),h/(g+h)))
  s=sum([a[0] for a in r])
  for i in range(len(r)):
    print("Produkt",i+1)
    p("Wirkung",r[i][0]/s,4)
    p("Risiko",r[i][1],4)
    p("Sicherheit",1-r[i][1],4)
    w()

def abc():
  r=[]
  for i in range(qi("Anzahl Artikel")):
    print("Artikel",i+1)
    m=q("Menge")
    r.append(m*q("Preis"))
  s=sum(r)
  for i in range(len(r)):
    print("Artikel",i+1)
    p("Wert",r[i])
    p("Anteil %",100*r[i]/s)
    w()

N=("Bestellmenge",
"Kraljic",
"ABC-Analyse")
F=(eoq,kra,abc)
