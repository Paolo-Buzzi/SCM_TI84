# SCM Absatz
from SCM0 import q,p,qi
def csa():
  n=qi("Anzahl Antworten")
  m=q("Skala 1 bis (leer=10)",10)
  s=0
  for i in range(n):
    s+=q("Score "+str(i+1))
  p("CSAT %",100*s/(n*m))

def ces():
  s=0
  t=0
  for i in range(qi("Skala 1 bis (leer=3)",3)):
    x=q("Anzahl Score "+str(i+1))
    s+=(i+1)*x
    t+=x
  p("CES",s/t)

def nps():
  a=q("Anzahl Score 10, 9")
  b=q("Anzahl Score 8, 7")
  c=q("Anzahl Score 6-0")
  p("NPS",100*(a-c)/(a+b+c))

N=("CSAT",
"CES",
"NPS")
F=(csa,ces,nps)
