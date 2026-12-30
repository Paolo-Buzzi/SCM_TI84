# SCM Kennzahlen
from SCM0 import q,p,bes
def roi():
  m=q("Umsatzrendite %")
  c=q("Senkung Bestaende %",0)
  b=q("Bestaende")
  v=b+q("Sonst. Umlaufvermoegen")
  v+=q("Anlagevermoegen")
  u=q("Umsatz")
  g=u*m/100
  p("Gewinn",g)
  p("Kapitalumschlag",u/v,3)
  x=100*g/v
  p("ROI %",x,3)
  if c:
    y=100*g/(v-b*c/100)
    p("ROI neu %",y,3)
    p("Verbesserung PP",y-x)

def tco():
  j=q("Einsatzdauer Jahre")
  print("Zeile fehlt: leer = 0")
  r=[]
  for a in "AB":
    print("Angebot",a)
    e=q("Anschaffung",0)
    k=q("Betrieb",0)
    k+=q("Energie/Treibstoffe",0)
    k+=q("Wartung",0)
    k+=q("Ausfaelle",0)
    k+=q("Weitere (jaehrlich)",0)
    e+=q("Diverse (einmalig)",0)
    e+=q("Entsorgungskosten",0)
    e-=q("Entsorgungserloese",0)
    r.append(e+j*k)
  bes(("Angebot A","Angebot B"),r)
  p("in Mio",min(r)/1000000)

def tlc():
  r=[]
  for a in ("China","USA"):
    print("ex",a)
    c=q("Rechnungspreis")
    g=q("Gewicht kg")
    z=c+g*q("Luftfracht CHF/kg")
    z+=g*q("Zoll CHF/kg")
    v=q("Einfuhrverzollung")
    z=z*(1+q("Einfuhrsteuer %")/100)
    z+=v+q("Zustellung")
    r.append(z+c*q("Schaeden %")/100)
  bes(("ex China","ex USA"),r)

def wc():
  a=q("Kasse")
  a+=q("Forderungen")
  a+=q("Bestaende")
  b=q("Verbindlichkeiten")
  b+=q("Kredite")
  p("Working Capital %",100*a/b)

def c2c():
  a=q("DOH")
  a+=q("DSO")
  p("Cash-to-Cash",a-q("DPO"))

N=("ROI",
"TCO",
"TLC",
"Working Capital",
"Cash-to-Cash")
F=(roi,tco,tlc,wc,c2c)
