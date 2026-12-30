# SCM-Rechner für den TI-84 Plus CE-T Python Edition

Rechenprogramm für das FHNW-Modul Supply Chain Management. Es fragt die Werte ab und gibt das Ergebnis aus. Es gibt zwei Versionen mit denselben Rechnungen:

- `python/`: Python-Version (empfohlen), 8 Dateien
- `ti-basic/`: TI-Basic-Version, eine Datei (`SCM.8xp`), dazu der Quelltext zum Lesen oder Abtippen (`SCM.txt`)

Dazu gibt es in `aufgaben/` 47 Rechenaufgaben mit Lösungen und einer Formeltabelle mit der Menüwahl: [online lesen](aufgaben/SCM_Rechenaufgaben.md) oder als [Word-Datei](aufgaben/SCM_Rechenaufgaben.docx).

## App-Version mit Eingabemasken

`ti-basic/SCMAPP.8xp` zeigt pro Rechnung eine Maske mit allen Feldern, bedient wie eine App. Auf den Rechner ziehen, dann `prgm`, TI-Basic, `SCMAPP`. Braucht OS 5.2 oder neuer, keinen Jailbreak.

| Taste | Wirkung |
|---|---|
| Pfeil hoch / runter | Feld wechseln |
| `enter` | Wert übernehmen und weiter, im letzten Feld lösen |
| `graph` | LOESEN, im Ergebnis ZURUECK zu den Eingaben |
| `window` | LEER: alle Felder auf 0 |
| `y=` | MENU |

Das Programm überschreibt die Listen L1 bis L5 und die Strings Str0 bis Str6.

## Installieren

1. Rechner per USB verbinden und [TI Connect CE](https://education.ti.com/de/products/computer-software/ti-connect-ce-sw) öffnen.
2. **Python:** alle 8 Dateien aus `python/` auf den Rechner ziehen. Sie gehören zusammen, es darf keine fehlen.
   **TI-Basic:** nur `ti-basic/SCM.8xp` auf den Rechner ziehen.
3. **Python starten:** Taste `prgm`, Python App, `SCM` auswählen und ausführen.
   **TI-Basic starten:** Taste `prgm`, TI-Basic, `SCM`.

Beide Versionen laufen ohne Jailbreak (arTIfiCE). Wer RAM löscht, verliert nicht archivierte Programme: danach neu übertragen.

## Rechnungen

| Menü | Inhalt |
|---|---|
| Beschaffung | Optimale Bestellmenge (EOQ, mit Reichweite und Kosten), Kraljic, ABC-Analyse, operative Beschaffungskosten |
| Prognose | Mittelwert (einfach und gleitend), exponentielle Glättung, Prognosefehler |
| Produktion | Nettobedarf, OEE, Durchlaufzeit, gebundenes Kapital, Wartezeit, Gozintograph |
| Absatz | CSAT, CES, NPS |
| Vorteile und CO2 | Scope, Scale, Density, CO2-Fussabdruck, REI |
| Kennzahlen | ROI, TCO, Total Landed Cost, Working Capital, Cash-to-Cash |

## Eingabe

- Die Fragen kommen in der gleichen Reihenfolge und mit den gleichen Begriffen wie in den Übungsaufgaben.
- Fehlt eine Zeile in der Aufgabe (zum Beispiel bei TCO): in Python nur `enter` drücken, in TI-Basic `0` eingeben.
- Prozentwerte als Zahl eingeben: 11 % ist `11`. Ausnahme: OEE-Faktoren als `0.76`.
- In Python sind Rechnungen als Eingabe möglich, zum Beispiel `20+30+5`.

## Stand

Am Computer mit Aufgaben aus dem Kurs getestet, nicht auf einem echten Rechner. Vor der Prüfung jede Rechnung einmal auf dem eigenen Gerät ausprobieren und klären, ob gespeicherte Programme erlaubt sind.
