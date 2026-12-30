# SCM Produktion
from SCM0 import q,p,qi
def net():
  b=q("Bruttobedarf")
  b+=q("Zusatzbedarfe",0)
  b+=q("Reservierungen",0)
  b-=q("Lagerbestaende",0)
  b-=q("Offene Mengen",0)
  p("Nettobedarf",b)

def oee():
  print("Faktoren, z.B. 0.76")
  a=q("Nutzungsgrad")*q("Effizienz")
  c=q("Qualitaet")
  n=q("Qualitaet mal (2=doppelt)",1)
  p("OEE",a*c,4)
  if n!=1:
    p("OEE neu",a*c*n,4)
    p("Anstieg absolut",a*c*(n-1),4)

def dlz():
  print("Gesuchtes = 0")
  b=q("Bestand",0)
  l=q("Leistung",0)
  t=q("Durchlaufzeit",0)
  if t==0:
    p("Durchlaufzeit",b/l,4)
  elif b==0:
    p("Bestand",l*t,4)
  else:
    p("Leistung",b/t,4)

def kap():
  b=q("Stueck pro Jahr")
  b=b*q("Durchlaufzeit Wochen")/52
  c=b*q("Wert je Stueck")
  p("Stueck in Arbeit",b)
  p("Kapital",c,0)
  p("Kapital in Mio",c/1000000)

def war():
  e=q("Entwicklung",0)
  t=q("Teilefertigung")
  m=q("Montage")
  l=q("Lieferung")
  p("Make-to-Stock",l)
  p("Assemble-to-Order",l+m)
  p("Make-to-Order",l+m+t)
  p("Engineer-to-Order",l+m+t+e)

def goz():
  print("Zuerst Endprodukte, dann")
  print("Baugruppen, dann Teile")
  r=[]
  for i in range(qi("Anzahl Knoten")):
    print("Knoten",i+1)
    s=q("Direktbedarf",0)
    for j in range(qi("Anzahl Pfeile",0)):
      k=qi("geht in Knoten")
      s+=q("Menge")*r[k-1]
    r.append(s)
    p("Gesamtbedarf "+str(i+1),s)

N=("Nettobedarf",
"OEE",
"Durchlaufzeit",
"Geb. Kapital",
"Wartezeit",
"Gozintograph")
F=(net,oee,dlz,kap,war,goz)
