# SCM Absatz
from SCM0 import q,p,qi
def csa():
  n=qi("Anzahl Antworten")
  m=q("Maximaler Score")
  s=0
  for i in range(n):
    s+=q("Score "+str(i+1))
  p("CSAT %",100*s/(n*m))

def ces():
  s=t=0
  for i in range(qi("Hoechster Score")):
    x=q("Anzahl Score "+str(i+1))
    s+=(i+1)*x
    t+=x
  p("CES",s/t,4)

def nps():
  a=q("Anzahl 9-10")
  b=q("Anzahl 7-8")
  c=q("Anzahl 0-6")
  p("NPS %",100*(a-c)/(a+b+c))

N=("CSAT",
"CES",
"NPS")
F=(csa,ces,nps)
