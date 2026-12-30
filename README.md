# SCM-Rechner für den TI-84 Plus CE-T Python Edition

Rechenprogramm für das FHNW-Modul Supply Chain Management. Es fragt die Werte ab und gibt das Ergebnis aus. Es gibt vier Versionen:

- `c-programm/`: **SCMPRO (empfohlen)**, eine Datei (`SCMPRO.8xp`), grafisch, mit Sofort-Resultat und Lösungsweg. Braucht den Jailbreak arTIfiCE.
- `python/`: Python-Version, 8 Dateien, läuft ohne Jailbreak
- `ti-basic/SCMAPP.8xp`: TI-Basic mit Eingabemasken, läuft ohne Jailbreak
- `ti-basic/`: einfache TI-Basic-Version, eine Datei (`SCM.8xp`), dazu der Quelltext zum Lesen oder Abtippen (`SCM.txt`)

Dazu gibt es in `aufgaben/` 47 Rechenaufgaben mit Lösungen und einer Formeltabelle mit der Menüwahl: [online lesen](aufgaben/SCM_Rechenaufgaben.md) oder als [Word-Datei](aufgaben/SCM_Rechenaufgaben.docx).

## SCMPRO

![Bildschirme](c-programm/bilder/uebersicht.png)

**Installieren** (Vorgehen wie bei [CalcPlex](https://calcplex.com/ti84plusce-jailbreak-tutorial/))

1. OS-Version nachsehen: `2nd` `mem` `1`. Kein OS-Update annehmen, es kann den Jailbreak unbrauchbar machen.
2. [`SCMPRO.8xp`](c-programm/SCMPRO.8xp) mit TI Connect CE auf den Rechner ziehen. Zusatzbibliotheken braucht es nicht.
3. Starten, je nach OS-Version. Fragt `prgm` nach Python oder TI-Basic, immer TI-Basic wählen.

| OS | Start |
|---|---|
| 5.5 bis 5.8.4 (arTIfiCE v2.1) | `prgm`, `A`, zweimal `enter`, in der Liste `SCMPRO` wählen |
| 5.8.5 (arTIfiCE v3) | `prgm`, `SCMPRO`, zweimal `enter`. Nach einem RAM-Reset zuerst AsmHook2 unter `apps` starten |

**Wenn es nicht startet**

| Meldung | Lösung |
|---|---|
| ERROR: INVALID | Der Jailbreak ist nicht aktiv. SCMPRO über `A` starten oder zuerst AsmHook2 öffnen. |
| ERROR: MEMORY | Es braucht rund 65 KB freies RAM. Unter `2nd` `mem` `2` muss SCMPRO einen Stern haben (archiviert). Andere grosse Programme ebenfalls mit `enter` archivieren. |
| Programm `A` fehlt | Nach einem RAM-Reset ist es gelöscht: arTIfiCE neu übertragen. SCMPRO bleibt, wenn es archiviert ist. |

**Bedienen**

| Taste | Wirkung |
|---|---|
| Zahl | Menüpunkt öffnen: `1` `1` ist die Bestellmenge |
| `enter`, Pfeile | nächstes Feld, Feld wechseln |
| `+` `−` `×` `÷` `^` `( )` | im Feld rechnen, zum Beispiel `20+30+5` |
| `del`, `clear` | Zeichen löschen, Feld leeren |
| `y=` oder `mode` | zurück (Eingaben bleiben erhalten) |
| `window` zweimal | ganzes Formular leeren |
| `trace` | Formel und Lösungsweg mit deinen Zahlen |
| `graph` | Programm beenden (Eingaben gehen verloren) |

Die Felder heissen wie in den Übungsaufgaben und stehen in derselben Reihenfolge wie die Angaben dort, bei abweichenden Aufgaben wie in den Altprüfungen. Das Resultat erscheint unten, sobald genug Felder ausgefüllt sind. Felder mit «(opt.)» darf man leer lassen. Die Menünummern stimmen mit der Formeltabelle in `aufgaben/` überein. Neu gegenüber Python und TI-Basic sind Lagerreichweite (2, 4) und Perfekte Bestellung (4, 4).

Solange SCMPRO läuft, schaltet der Rechner nicht von selbst aus. Nach Gebrauch mit `graph` beenden.

**Geprüft:** alle 47 Aufgaben mit echten Tastenfolgen gegen die Lösungen. Der fertige Rechnercode läuft auf CEmus eZ80-Kern: gleiche Bildschirme wie am PC, 400 Durchläufe mit Zufallseingaben ohne Absturz und ohne Schreibzugriff ausserhalb des eigenen Speichers, sauberes Beenden. Die Funktionen des TI-Betriebssystems sind dabei nachgebildet. Auf dem echten Rechner läuft SCMPRO, gestartet über Cesium (30.12.2026).

**Tempo:** Alle 47 Aufgaben mit ihren Werten Taste für Taste (`test/tempo_ez80.py`, emulierter Prozessor mit 48 MHz): Eine Ziffer erscheint nach 1 bis 3 ms, die Resultate sind im Mittel nach 15 ms und höchstens nach 65 ms nachgeführt. Vorher waren es im Mittel 159 ms und höchstens 327 ms. Die Kommarechnung (`src/float.S`, `src/shift.S`) prüft `test/rechentest_ez80.c` gegen exakte Resultate.

**Prüfungsmodus:** Im Prüfungsmodus (Press-to-Test) oder nach einem Reset sind Jailbreak und SCMPRO nicht verfügbar.

**Selbst bauen:** [CE C Toolchain](https://github.com/CE-Programming/toolchain) installieren, dann `make` in `c-programm/`. Tests: `python3 test/test_aufgaben.py`. Schrift: Inter (SIL Open Font License, siehe `c-programm/SCHRIFT-LIZENZ.txt`).

## SCMBILD: Modelle als Bild

![Die fünf Seiten von SCMBILD](modelle/bilder/modelle.png)

Eigenes kleines Programm ([`SCMBILD.8xp`](modelle/SCMBILD.8xp), 21 KB), Start wie SCMPRO. Zeigt das Beschaffungsportfolio für 1 Produkte, 2 Lieferanten und 3 das Beispiel Océ (Druckerhersteller), dazu die ABC- und XYZ-Analyse als 4 Grafik und 5 Merkmale. Blättern mit den Pfeilen oder direkt mit `1` bis `5`, beenden mit `graph`, `mode` oder `clear`. Weitere 2×2-Modelle kommen in `modelle/src/main.c` in die Liste `models[]`, andere Bilder als eigene Funktion wie `abc_chart`. Bauen: `python3 c-programm/tools/font.py SCHRIFTORDNER modelle`, dann `make` in `modelle/`.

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

## Python und TI-Basic

### Installieren

1. Rechner per USB verbinden und [TI Connect CE](https://education.ti.com/de/products/computer-software/ti-connect-ce-sw) öffnen.
2. **Python:** alle 8 Dateien aus `python/` auf den Rechner ziehen. Sie gehören zusammen, es darf keine fehlen.
   **TI-Basic:** nur `ti-basic/SCM.8xp` auf den Rechner ziehen.
3. **Python starten:** Taste `prgm`, Python App, `SCM` auswählen und ausführen.
   **TI-Basic starten:** Taste `prgm`, TI-Basic, `SCM`.

Die Python- und die TI-Basic-Version laufen ohne Jailbreak (arTIfiCE). Wer RAM löscht, verliert nicht archivierte Programme: danach neu übertragen.

### Rechnungen

| Menü | Inhalt |
|---|---|
| Beschaffung | Optimale Bestellmenge (EOQ, mit Kosten und Wirkung höherer Fracht), Kraljic, ABC-Analyse, operative Beschaffungskosten |
| Prognose | Mittelwert (einfach und gleitend), exponentielle Glättung, Prognosefehler |
| Produktion | Nettobedarf, OEE, Durchlaufzeit, gebundenes Kapital, Wartezeit, Gozintograph |
| Absatz | CSAT, CES, NPS |
| Vorteile und CO2 | Scope, Scale, Density, CO2-Fussabdruck, REI |
| Kennzahlen | ROI, TCO, Total Landed Cost, Working Capital, Cash-to-Cash |

### Eingabe

- Die Fragen kommen in der gleichen Reihenfolge und mit den gleichen Begriffen wie in den Übungsaufgaben.
- Fehlt eine Zeile in der Aufgabe (zum Beispiel bei TCO): in Python nur `enter` drücken, in TI-Basic `0` eingeben.
- Prozentwerte als Zahl eingeben: 11 % ist `11`. Ausnahme: OEE-Faktoren als `0.76`.
- In Python sind Rechnungen als Eingabe möglich, zum Beispiel `20+30+5`.

### Stand

Am Computer mit Aufgaben aus dem Kurs getestet, nicht auf einem echten Rechner. Vor der Prüfung jede Rechnung einmal auf dem eigenen Gerät ausprobieren und klären, ob gespeicherte Programme erlaubt sind.
