# SCM Beschaffung
from SCM0 import q,p,qi,w
from math import sqrt
def eoq():
  b=q("Jahresbedarf")
  k=q("Bestell-/Frachtkosten")
  s=q("Lagersatz %")
  c=q("Preis je Stueck")
  y=q("Aktuelle Menge (0=keine)",0)
  l=c*s/100
  x=sqrt(2*b*k/l)
  p("Opt. Bestellmenge",x)
  p("Lieferungen/Monat",b/x/12)
  p("Lieferungen/Jahr",b/x)
  if y:
    if abs(x-y)<0.5:
      print("Aktuell optimal: Ja")
    else:
      print("Aktuell optimal: Nein")
    p("Bestand aktuell",y/2)
  p("Bestand optimal",x/2)
  print("Fracht hoeher: seltener")
  w()
  p("Reichweite Monate",6*x/b)
  p("Reichweite Tage",180*x/b,1)
  p("Kosten/Jahr optimal",b*k/x+x*l/2)
  if y:
    p("Kosten/Jahr aktuell",b*k/y+y*l/2)

def kra():
  n=qi("Anzahl Artikel")
  r=[]
  s=0
  for i in range(n):
    print("Artikel",chr(97+i))
    e=q("Einkaufspreis")
    v=q("Verkaufspreis")
    g=q("VRL")
    h=q("nicht-VRL")
    r.append([(v-e)*(g+h),h/(g+h)])
    s+=(v-e)*(g+h)
  a=0
  b=0
  for i in range(n):
    print("Artikel",chr(97+i))
    p("Wirkung",r[i][0]/s,4)
    p("Risiko",r[i][1],4)
    p("Risiko %",100*r[i][1])
    p("Sicherheit",1-r[i][1],4)
    w()
    if r[i][0]>r[a][0]:
      a=i
    if r[i][1]<r[b][1]:
      b=i
  print("Groesste Wirkung:",chr(97+a))
  print("Kleinstes Risiko:",chr(97+b))

def abc():
  n=qi("Anzahl Artikel")
  r=[]
  s=0
  for i in range(n):
    m=q("Liefermenge "+str(i+1))
    m=m*q("Stueckpreis "+str(i+1))
    r.append(m)
    s+=m
  a=0
  for i in range(n):
    p("Anteil % Artikel "+str(i+1),100*r[i]/s)
    if r[i]>r[a]:
      a=i
  print("Groesster Hebel: Artikel",a+1)
  p("Wertanteil %",100*r[a]/s)

def ope():
  print("Kosten je Aktivitaet")
  o=0
  s=q("Bedarfsspezifikation")
  s+=q("Lieferantenauswahl")
  s+=q("Vertragsabschluss")
  o+=q("Bestellausloesung")
  o+=q("Bestellueberwachung")
  o+=q("Abwicklung")
  o+=q("Lieferantenevaluation")
  s+=q("Aus-/Weiterbildung")
  p("Operativ",o)
  p("Uebrige",s)

N=("Bestellmenge",
"Kraljic",
"ABC-Analyse",
"Operative Kosten")
F=(eoq,kra,abc,ope)
