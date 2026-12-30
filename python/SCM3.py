# SCM Produktion
from SCM0 import q,p,qi
def net():
  b=q("Bruttobedarf")
  b+=q("Zusatzbedarf")
  b+=q("Reservierungen")
  b-=q("Lagerbestand")
  b-=q("Offene Bestellungen")
  p("Nettobedarf",b)

def oee():
  print("Als Faktor, z.B. 0.76")
  a=q("Nutzung")*q("Effizienz")
  c=q("Qualitaet")
  p("OEE",a*c,4)
  n=q("Neue Qualitaet (0=nein)")
  if n:
    p("OEE neu",a*n,4)
    p("Differenz",a*(n-c),4)

def dlz():
  print("Gesuchtes = 0")
  b=q("Bestand")
  l=q("Leistung")
  t=q("Durchlaufzeit")
  if t==0:
    p("Durchlaufzeit",b/l,4)
  elif b==0:
    p("Bestand",l*t,4)
  else:
    p("Leistung",b/t,4)

def kap():
  b=q("Stueck/Jahr")*q("DLZ in Wochen")/52
  p("Bestand Stueck",b)
  b*=q("Wert je Stueck")
  p("Kapital",b,0)
  p("in Mio",b/1000000,3)

def war():
  e=q("Entwicklung")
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
    s=q("Direktbedarf")
    for j in range(qi("Anzahl Pfeile")):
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
