# SCM Rechner: dieses Programm starten
from gc import collect
from SCM0 import wahl,w
T=("Beschaffung","Prognose","Produktion",
"Absatz","Vorteile+CO2","Kennzahlen")

def lade(a):
  if a==1:
    import SCM1 as m
  elif a==2:
    import SCM2 as m
  elif a==3:
    import SCM3 as m
  elif a==4:
    import SCM4 as m
  elif a==5:
    import SCM5 as m
  else:
    import SCM6 as m
  return m

def weg(a):
  try:
    import sys
    del sys.modules["SCM"+str(a)]
  except Exception:
    pass

def start():
  while True:
    collect()
    a=wahl("SCM",T,"Ende")
    if a==0:
      print("Viel Erfolg!")
      return
    m=lade(a)
    b=wahl(T[a-1],m.N,"Zurueck")
    if b:
      print("--",m.N[b-1],"--")
      try:
        m.F[b-1]()
      except (ZeroDivisionError,IndexError,ValueError):
        print("Eingaben pruefen")
      w()
    m=None
    weg(a)

start()
