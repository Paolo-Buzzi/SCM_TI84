# Hilfsfunktionen
def q(t,z=None):
  while True:
    s=input(t+": ")
    if s=="" and z!=None:
      return z
    try:
      return float(eval(s))
    except Exception:
      print("Zahl eingeben")

def qi(t,z=None):
  return int(q(t,z))

def p(t,x,n=2):
  s="%.*f"%(n,x)
  if "." in s:
    s=s.rstrip("0").rstrip(".")
  if s=="-0":
    s="0"
  print(t,"=",s)

def w():
  input("[enter]")

def bes(n,r):
  p(n[0],r[0])
  p(n[1],r[1])
  i=0
  if r[1]<r[0]:
    i=1
  print("Besser:",n[i])
  p("Antwort",r[i])

def wahl(t,n,z):
  print("--",t,"--")
  for i in range(len(n)):
    print(i+1,n[i])
  print(0,z)
  while True:
    s=input("Wahl: ")
    if len(s)==1 and s in "0123456789" and int(s)<=len(n):
      return int(s)
