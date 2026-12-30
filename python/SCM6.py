# SCM Kennzahlen
from SCM0 import q,p
def roi():
  u=q("Umsatz")
  g=u*q("Umsatzrendite %")/100
  b=q("Bestaende")
  v=b+q("Sonst. Umlaufverm.")
  v+=q("Anlagevermoegen")
  c=q("Senkung Best. % (0=nein)")
  p("Gewinn",g)
  p("Kapitalumschlag",u/v,3)
  x=100*g/v
  p("ROI %",x,3)
  if c:
    y=100*g/(v-b*c/100)
    p("ROI neu %",y,3)
    p("Differenz PP",y-x,3)

def bes(r):
  p("Angebot 1",r[0])
  p("Angebot 2",r[1])
  p("Besser",min(r))

def tco():
  print("Summen gehen: 20+30+5")
  j=q("Jahre")
  r=[]
  for i in "12":
    print("Angebot",i)
    e=q("Einmalig")+j*q("Jaehrlich")
    r.append(e-q("Erloese"))
  bes(r)

def tlc():
  r=[]
  for i in "12":
    print("Angebot",i)
    c=q("Preis")
    g=q("Gewicht kg")
    z=c+g*q("Fracht/kg")
    z+=g*q("Zoll/kg")
    v=q("Verzollung")
    z*=1+q("Steuer %")/100
    z+=v+q("Zustellung")
    r.append(z+c*q("Schaeden %")/100)
  bes(r)

def wc():
  a=q("Kasse")
  a+=q("Forderungen")
  a+=q("Bestaende")
  b=q("Verbindlichkeiten")
  b+=q("Kurzfr. Kredite")
  p("Working Capital %",100*a/b)

def c2c():
  a=q("DOH Lager")
  a+=q("DSO Debitoren")
  p("Cash-to-Cash",a-q("DPO Kreditoren"))

N=("ROI",
"TCO",
"TLC",
"Working Capital",
"Cash-to-Cash")
F=(roi,tco,tlc,wc,c2c)
