# SCM: alle Rechenaufgaben mit Lösungen

Stand: 30.12.2026

Hier stehen 47 Rechenaufgaben, die Lösungen folgen am Schluss. 39 stammen aus Moodle und den Altprüfungen FS2022 und HS2022. Die 8 mit «(Claude)» markierten Aufgaben hat Claude ergänzt.

Rechne zuerst von Hand, prüfe dann mit dem TI-84 und vergleiche erst danach mit der Lösung.

## Formeln

Die Spalte TI-84 zeigt die Menüwahl im Programm SCM: «1, 1» heisst zuerst 1, dann nochmals 1.

| Rechnung                         | Formel                                                                       | TI-84 | Aufgaben          |
|----------------------------------|------------------------------------------------------------------------------|-------|-------------------|
| Optimale Bestellmenge            | √(2 × Jahresbedarf × Bestellkosten / (Preis × Lagersatz))                    | 1, 1  | 1, 4, 11, 12, 13  |
| Kraljic                          | Wirkung = Marge × Menge / Summe aller; Risiko = nicht-VRL / alle Lieferungen | 1, 2  | 6                 |
| ABC-Wertanteil                   | Menge × Preis / Summe aller × 100                                            | 1, 3  | 10                |
| Mittelwert, einfach und gleitend | Summe der betrachteten Werte / Anzahl                                        | 2, 1  | 5, 14, 15, 16, 17 |
| Exponentielle Glättung           | α × Ist + (1 − α) × alte Prognose                                            | 2, 2  | 2, 5, 18          |
| Prognosefehler in %              | (Ist − Prognose) / Ist × 100                                                 | 2, 3  | 19                |
| Lagerreichweite in Monaten       | (Bestellmenge / 2) / Jahresbedarf × 12                                       | 1, 1  | 20                |
| Nettobedarf                      | Brutto + Zusatz + Reservierungen − Lager − offene Bestellungen               | 3, 1  | 26                |
| OEE                              | Nutzung × Effizienz × Qualität                                               | 3, 2  | 21, 22            |
| Durchlaufzeit                    | Bestand / Leistung                                                           | 3, 3  | 24                |
| Gebundenes Kapital               | Stück pro Jahr / 52 × Durchlaufzeit in Wochen × Wert                         | 3, 4  | 8, 23             |
| Wartezeit                        | alle Schritte ab dem Entkopplungspunkt addieren                              | 3, 5  | 25                |
| Gozintograph                     | Direktbedarf + Menge × Bedarf der übergeordneten Teile                       | 3, 6  | 27                |
| CSAT                             | Summe der Scores / (Anzahl × Maximum) × 100                                  | 4, 1  | 28, 29            |
| CES                              | Σ (Score × Anzahl) / Σ Anzahl                                                | 4, 2  | 30                |
| NPS                              | % Promotoren (9, 10) − % Detraktoren (0 bis 6)                               | 4, 3  | 31                |
| Scope                            | (K1 + K2 − K gemeinsam) / (K1 + K2) × 100                                    | 5, 1  | 32, 33            |
| Scale                            | (Stückkosten A − Stückkosten B) / Stückkosten A × 100                        | 5, 2  | 34                |
| Density                          | Umsatz je Stopp × Stopps − Fahrzeugkosten, dann Stadt − Land                 | 5, 3  | 35                |
| CO2-Fussabdruck                  | Σ Menge × CO2e je Einheit                                                    | 5, 4  | 45, 46            |
| REI                              | 1, wenn TTS kleiner ist als die TTR des Vorgängers, sonst 0                  | 5, 5  | 47                |
| ROI                              | Gewinn / Vermögen × 100, mit Gewinn = Umsatzrendite × Umsatz                 | 6, 1  | 7, 39, 43         |
| TCO                              | Einmalkosten + Jahre × jährliche Kosten − Erlöse                             | 6, 2  | 3, 40             |
| Total Landed Cost                | (Preis + Fracht + Zoll) × (1 + Steuer) + Verzollung + Zustellung + Ausschuss | 6, 3  | 41, 42            |
| Working Capital in %             | Umlaufvermögen / kurzfristige Verbindlichkeiten × 100                        | 6, 4  | 36, 37            |
| Cash-to-Cash                     | DOH + DSO − DPO                                                              | 6, 5  | 38                |
| Operative Beschaffungskosten | Bestellauslösung + Bestellüberwachung + Abwicklung + Lieferantenevaluation | 1, 4 | 9 |

## Altprüfungen

Diese acht Aufgaben brachten 18 von 90 Punkten (FS2022) und 21 von 90 Punkten (HS2022).

### FS2022

**Aufgabe 1 (9 Punkte): Bestellmenge.** Die OltenMaschinen AG braucht pro Jahr 36 000 Komponenten, gleichmässig verteilt. Jede Lieferung kostet CHF 225 Fracht. Der Einkaufspreis beträgt CHF 900, die Lagerkosten 20 % davon pro Jahr. Heute bestellt sie zweimal im Monat 1 500 Stück.

1.  Ist die aktuelle Bestellhäufigkeit optimal?

2.  Wie viele Lieferungen pro Monat sollten es sein?

3.  Wie gross ist der durchschnittliche Lagerbestand heute?

4.  Wie gross ist er nach der Optimierung?

5.  Was bewirken deutlich höhere Frachtkosten bei der Bestellhäufigkeit?

**Aufgabe 2 (5 Punkte): Exponentielle Glättung.** Die Nachfrage in den Perioden 1 bis 4 betrug 500, 560, 540 und 580. α ist 0.5. Für Periode 1 gilt: Prognose = Ist. Berechne die Prognose für Periode 5 auf eine Dezimalstelle.

**Aufgabe 3 (4 Punkte): TCO.** Die Einsatzdauer beträgt 5 Jahre. Wie hoch sind die TCO des besseren Angebots?

| Kosten in CHF           | Anfall   | Angebot A | Angebot B |
|-------------------------|----------|-----------|-----------|
| Anschaffung             | einmalig | 25 000    | 50 000    |
| Betrieb                 | jährlich | 5 000     | 3 000     |
| Energie und Treibstoffe | jährlich | 10 000    | 6 000     |
| Wartung                 | jährlich | 3 000     | 2 000     |
| Ausfälle                | jährlich | 400       | 200       |
| Entsorgung              | einmalig | 3 000     | 2 000     |

### HS2022

**Aufgabe 4 (7 Punkte): Bestellmenge.** Die OltenMotor AG braucht pro Jahr 18 000 Komponenten. Jede Lieferung kostet CHF 400 Fracht. Der Einkaufspreis beträgt CHF 3 600, die Lagerkosten 10 % davon pro Jahr. Heute bestellt sie zweimal im Monat 750 Stück.

1.  Ist die aktuelle Bestellhäufigkeit optimal?

2.  Wie viele Lieferungen pro Jahr sollten es sein?

3.  Wie gross ist der durchschnittliche Lagerbestand heute?

4.  Wie gross ist er nach der Optimierung?

5.  Was bewirken deutlich höhere Frachtkosten bei der Bestellhäufigkeit?

**Aufgabe 5 (6 Punkte): Glättung und Mittelwert.** Die Nachfrage in den Perioden 1 bis 4 betrug 280, 320, 310 und 330. α ist 0.5. Für Periode 1 gilt: Prognose = Ist.

1.  Berechne die Prognosen für die Perioden 1 bis 5.

2.  Welche Prognose für Periode 5 ergibt der einfache Mittelwert?

**Aufgabe 6 (3 Punkte): Kraljic.** VRL steht für vollständige und rechtzeitige Lieferung.

| Artikel | Einkaufspreis | Verkaufspreis | VRL | nicht-VRL |
|---------|---------------|---------------|-----|-----------|
| a       | 80            | 165           | 220 | 70        |
| b       | 200           | 360           | 100 | 5         |
| c       | 150           | 170           | 900 | 100       |

1.  Welcher Artikel hat den grössten Einfluss auf das Finanzergebnis?

2.  Welcher Artikel hat das kleinste Versorgungsrisiko?

3.  Wie hoch ist das Versorgungsrisiko von Artikel c in %?

**Aufgabe 7 (3 Punkte): ROI bei tieferen Beständen.** Die Umsatzrendite beträgt 6.5 %, der Umsatz 640 000. Bestände 155 000, sonstiges Umlaufvermögen 17 000, Anlagevermögen 295 000. Um wie viele Prozentpunkte steigt der ROI, wenn die Bestände um 12.6 % sinken (zwei Dezimalstellen)?

**Aufgabe 8 (2 Punkte): Gebundenes Kapital.** Ein Start-up produziert 35 000 E-Bikes pro Jahr (52 Wochen). Ein E-Bike hat einen Wert von CHF 2 500, die Durchlaufzeit beträgt 3 Wochen, der Personalkostenanteil 35 %. Wie viel Kapital ist in der Fertigung durchschnittlich gebunden?

## Übungsaufgaben nach Block

### Block 2: Beschaffung

**Aufgabe 9: Operative Beschaffungskosten.** Wie hoch sind die operativen Beschaffungskosten in TCHF?

| Aktivität              | Aufwand in TCHF |
|------------------------|-----------------|
| Bedarfsspezifikation   | 5               |
| Lieferantenauswahl     | 1               |
| Vertragsabschluss      | 1               |
| Bestellauslösung       | 12              |
| Bestellüberwachung     | 5               |
| Abwicklung             | 3               |
| Lieferantenevaluation  | 4               |
| Aus- und Weiterbildung | 6               |

**Aufgabe 10: ABC-Analyse.** Welchen Wertanteil in % hat der Artikel mit dem grössten Hebel?

| Artikel | Liefermenge | Stückpreis |
|---------|-------------|------------|
| 1       | 334         | 436        |
| 2       | 19          | 1 385      |
| 3       | 1 421       | 3          |

### Block 3: Planung und Prognose

**Aufgabe 11: Bestellmenge.** Die Schreiner GmbH braucht 10 000 Holzbretter pro Jahr. Ein Bestellvorgang kostet CHF 1 000, ein Brett CHF 50, der Lagersatz beträgt 10 %. Wie gross ist die optimale Bestellmenge?

**Aufgabe 12: Bestellmenge.** Jahresbedarf 500 Stück, Bestellkosten CHF 50, Lagersatz 15 %, Preis CHF 70, Mindestbestand 0. Wie gross ist die optimale Bestellmenge?

**Aufgabe 13: Bestellmenge.** Jahresbedarf 1 736 Stück, Bestellkosten CHF 103, Lagersatz 11 %, Preis CHF 56. Wie gross ist die optimale Bestellmenge?

**Aufgabe 14: Gleitender Mittelwert.** Ein Autohändler verkaufte in sechs Jahren 3 000, 7 000, 14 000, 8 000, 3 000 und 2 000 Autos. Welcher Absatz ist im siebten Jahr zu erwarten, wenn die letzten vier Jahre zählen?

**Aufgabe 15: Gleitender Mittelwert.** Berechne den Mittelwert der letzten fünf Jahre: 2020: 5.1, 2019: 9.7, 2018: 9.9, 2017: 2.6, 2016: 8.5, 2015: 4.7, 2014: 7.1, 2013: 8.3.

**Aufgabe 16: Gleitender Mittelwert.** Eine Plattform verkaufte in sieben Jahren 63, 76, 82, 97, 77, 88 und 91 Shampoos. Welcher Absatz ist im achten Jahr zu erwarten, wenn die letzten fünf Jahre zählen?

**Aufgabe 17: Gleitender Mittelwert.** Ein Flugzeugbauer verkaufte in vier Jahren 50, 25, 12 und 13 Flugzeuge. Welcher Absatz ist im fünften Jahr zu erwarten, wenn alle vier Jahre zählen?

**Aufgabe 18: Exponentielle Glättung.** α = 0.4, Prognose für Monat 1: 4 122, tatsächlicher Verkauf in Monat 1: 3 963. Wie hoch ist die Prognose für Monat 2?

**Aufgabe 19 (Claude): Prognosefehler.** Ist 80, Prognose 70. Wie gross ist der Prognosefehler in %?

**Aufgabe 20 (Claude): Lagerreichweite.** Bestellmenge 600 Stück, Jahresbedarf 4 800 Stück. Wie viele Monate liegt ein Stück im Mittel an Lager?

### Block 4: Produktion

**Aufgabe 21: OEE.** Nutzungsgrad 0.76, Effizienz 0.89, Qualität 0.29. Um wie viel steigt die OEE absolut, wenn sich der Qualitätsfaktor verdoppelt?

**Aufgabe 22: OEE.** Nutzungsgrad 0.69, Effizienz 0.76, Qualität 0.27. Um wie viel steigt die OEE absolut, wenn sich der Qualitätsfaktor verdoppelt?

**Aufgabe 23: Gebundenes Kapital.** Tesla kann pro Jahr (52 Wochen) 671 668 Fahrzeuge der Typen Model 3 und Y herstellen. Die Durchlaufzeit beträgt 11 Wochen, ein unfertiges Fahrzeug ist im Schnitt USD 19 065 wert. Wie viele Millionen USD sind in der Produktion gebunden?

**Aufgabe 24 (Claude): Durchlaufzeit.** Mittlerer Bestand 40 Aufträge, mittlere Leistung 8 Aufträge pro Tag. Wie lang ist die mittlere Durchlaufzeit?

**Aufgabe 25 (Claude): Wartezeit.** Entwicklung 20 Tage, Teilefertigung 8, Montage 5, Lieferung 2. Wie lange wartet die Kundin bei Make-to-Stock, Assemble-to-Order, Make-to-Order und Engineer-to-Order?

### Block 5: Bedarfsplanung

**Aufgabe 26: Nettobedarf.** Bruttobedarf 21, Zusatzbedarf 4, Reservierungen 9, Lagerbestand 5, offene Mengen 3. Wie hoch ist der Nettobedarf?

**Aufgabe 27: Gozintograph.** Vom Endprodukt 1 braucht es 100 Stück, vom Endprodukt 2 braucht es 50. Wie hoch ist der Bedarf an den Rohmaterialien 4 und 5?

| Für 1 Stück  | braucht es                              |
|--------------|-----------------------------------------|
| Endprodukt 1 | 1 × Baugruppe 3 und 3 × Rohmaterial 4   |
| Endprodukt 2 | 1 × Baugruppe 3                         |
| Baugruppe 3  | 1 × Rohmaterial 4 und 2 × Rohmaterial 5 |

### Block 7: Kundenzufriedenheit

**Aufgabe 28: CSAT.** Fünf Antworten auf einer Skala von 1 bis 10: 9, 3, 5, 9, 9. Wie hoch ist der CSAT?

**Aufgabe 29: CSAT.** Fünf Antworten auf einer Skala von 1 bis 10: 1, 7, 2, 7, 9. Wie hoch ist der CSAT?

**Aufgabe 30: CES.** Score 1: 5 Antworten, Score 2: 2 Antworten, Score 3: 2 Antworten. Wie hoch ist der CES?

**Aufgabe 31: NPS.** Score 9 oder 10: 3 Antworten, Score 7 oder 8: 9 Antworten, Score 0 bis 6: 3 Antworten. Wie hoch ist der NPS?

### Block 9: Netzwerke

**Aufgabe 32: Verbundvorteile.** Produkt 1: 154 Stück zu 15 pro Stück. Produkt 2: 163 Stück zu 7 pro Stück. Gemeinsame Produktion: 1 192 insgesamt. Wie hoch sind die Verbundvorteile in %?

**Aufgabe 33: Verbundvorteile.** Produkt 1: 175 Stück zu 15 pro Stück. Produkt 2: 121 Stück zu 5 pro Stück. Gemeinsame Produktion: 1 041 insgesamt. Wie hoch sind die Verbundvorteile in %?

**Aufgabe 34: Skaleneffekt.** Welcher Stückkostenvorteil in % ergibt sich?

|                      | Menge 1 | Menge 2 |
|----------------------|---------|---------|
| Produktion           | 188     | 1 036   |
| Fixkosten            | 101     | 105     |
| Variable Stückkosten | 0.4     | 0.1     |

**Aufgabe 35: Dichtevorteil.** Jede Zustellung und jede Abholung bringt 5 Umsatz. Welcher Dichtevorteil ergibt sich in der Stadt gegenüber dem Land (absolut)?

|                | Land | Stadt |
|----------------|------|-------|
| Zustellungen   | 103  | 196   |
| Abholungen     | 98   | 196   |
| Fahrzeugkosten | 106  | 112   |

### Block 11: Controlling

**Aufgabe 36: Working Capital.** Kasse 9 713, Forderungen 1 987, Bestände 1 107, Verbindlichkeiten 3 578, Kredite 2 920. Wie hoch ist das Working Capital in %?

**Aufgabe 37: Working Capital.** Kasse 2 126, Forderungen 3 536, Bestände 3 581, Verbindlichkeiten 2 058, Kredite 7 173. Wie hoch ist das Working Capital in %?

**Aufgabe 38: Cash-to-Cash.** DOH 3, DSO 6, DPO 3. Wie lang ist der Cash-to-Cash-Cycle?

**Aufgabe 39: ROI bei tieferen Beständen.** Umsatzrendite 7.9 %, Umsatz 656 987, Bestände 187 878, sonstiges Umlaufvermögen 18 268, Anlagevermögen 205 277. Um wie viele Prozentpunkte steigt der ROI, wenn die Bestände um 15.5 % sinken?

**Aufgabe 40: TCO.** Die Einsatzdauer beträgt 2 Jahre. Wie hoch sind die TCO des besseren Angebots in Millionen?

| Kosten                    | Anfall   | Angebot A | Angebot B |
|---------------------------|----------|-----------|-----------|
| Anschaffung               | einmalig | 676 627   | 966 274   |
| Betrieb                   | jährlich | 1 098 917 | 1 458 741 |
| Energie und Treibstoffe   | jährlich | 239 348   | 166 707   |
| Wartung                   | jährlich | 11 832    | 12 916    |
| Ausfälle                  | jährlich | 194 377   | 125 378   |
| Weitere Lieferantenkosten | jährlich | 6 742     | 6 462     |
| Diverse                   | einmalig | 19 531    | 13 157    |
| Entsorgung                | einmalig | 351 630   | 287 657   |
| Entsorgungserlöse         | einmalig | 11 262    | 15 924    |

**Aufgabe 41: Total Landed Cost.** Wie hoch sind die TLC des besseren Angebots? Die Einfuhrsteuer wird auf Rechnungspreis, Fracht und Zoll berechnet.

| Daten                  | Bezug          | China | USA   |
|------------------------|----------------|-------|-------|
| Rechnungspreis         | CHF/Stück      | 1 079 | 1 120 |
| Gewicht                | kg             | 8     | 2.2   |
| Luftfracht bis Zürich  | CHF/kg         | 2.7   | 4.8   |
| Zoll                   | CHF/kg         | 9.1   | 8     |
| Einfuhrverzollung      | CHF/Stück      | 15    | 13    |
| Einfuhrsteuer          | Zollwert       | 7.7 % | 7.7 % |
| Zustellung Schweiz     | CHF/Stück      | 94    | 110   |
| Schäden und Nacharbeit | Rechnungspreis | 2 %   | 2 %   |

**Aufgabe 42: Total Landed Cost.** Gleiche Frage wie in Aufgabe 41 mit diesen Daten:

| Daten                  | Bezug          | China | USA   |
|------------------------|----------------|-------|-------|
| Rechnungspreis         | CHF/Stück      | 1 694 | 1 040 |
| Gewicht                | kg             | 6     | 9.6   |
| Luftfracht bis Zürich  | CHF/kg         | 2.1   | 1.3   |
| Zoll                   | CHF/kg         | 5.1   | 6     |
| Einfuhrverzollung      | CHF/Stück      | 16    | 18    |
| Einfuhrsteuer          | Zollwert       | 7.7 % | 7.7 % |
| Zustellung Schweiz     | CHF/Stück      | 91    | 119   |
| Schäden und Nacharbeit | Rechnungspreis | 4 %   | 4 %   |

**Aufgabe 43 (Claude): ROI nach Du Pont.** Umsatz 600 000, Gewinn 48 000, Vermögen 400 000. Berechne Umsatzrendite, Kapitalumschlag und ROI.

**Aufgabe 44 (Claude): Perfekte Bestellung.** Auftragserfassung 98 %, Verfügbarkeit 80 %, Lager 90 %, Transport 98 %, Annahme 95 %, Rechnung 98 %. Wie hoch ist die Wahrscheinlichkeit einer perfekten Bestellung in %?

### Block 12: Nachhaltigkeit

**Aufgabe 45: CO2-Fussabdruck.** Material 9 kg zu 9 kg CO2e je kg, Energie 2.9 kWh zu 9.4 kg CO2e je kWh. Wie gross ist der Fussabdruck?

**Aufgabe 46 (Claude): CO2-Fussabdruck.** Material 3.4 kg zu 4.5 kg CO2e je kg, Energie 6.8 kWh zu 3.2 kg CO2e je kWh. Wie gross ist der Fussabdruck?

**Aufgabe 47 (Claude): REI.** In einer zweistufigen Lieferkette hat Element 1 eine TTR von 7 und Element 2 eine TTS von 9. Ist der REI 1 oder 0?

## Lösungen

Die Resultate der Moodle- und Prüfungsaufgaben entsprechen den offiziellen Lösungen. Die Rechenwege hat Claude ergänzt und nachgerechnet.

### Altprüfungen

| Nr. | Rechenweg                                                                                                                                      | Resultat                                                                              |
|-----|------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------|
| 1   | √(2 × 36 000 × 225 / (900 × 0.2)) = 300 Stück; 36 000 / 300 / 12; Bestand heute 1 500 / 2, optimiert 300 / 2                                   | Nein; 10 Lieferungen pro Monat; 750 Stück; 150 Stück; es wird weniger häufig bestellt |
| 2   | P2 = 500; P3 = 0.5 × 560 + 0.5 × 500 = 530; P4 = 0.5 × 540 + 0.5 × 530 = 535; P5 = 0.5 × 580 + 0.5 × 535                                       | 557.5                                                                                 |
| 3   | A: 28 000 + 5 × 18 400 = 120 000; B: 52 000 + 5 × 11 200 = 108 000                                                                             | CHF 108 000 (Angebot B)                                                               |
| 4   | √(2 × 18 000 × 400 / (3 600 × 0.1)) = 200 Stück; 18 000 / 200; Bestand heute 750 / 2, optimiert 200 / 2                                        | Nein; 90 Lieferungen pro Jahr; 375 Stück; 100 Stück; es wird weniger häufig bestellt  |
| 5   | P1 = 280; P2 = 280; P3 = 0.5 × 320 + 0.5 × 280; P4 = 0.5 × 310 + 0.5 × 300; P5 = 0.5 × 330 + 0.5 × 305; Mittelwert: 1 240 / 4                  | 280; 280; 300; 305; 317.5; Mittelwert 310                                             |
| 6   | Marge × Menge: a 85 × 290 = 24 650, b 160 × 105 = 16 800, c 20 × 1 000 = 20 000; Risiko: a 70 / 290 = 24.1 %, b 5 / 105 = 4.8 %, c 100 / 1 000 | a; b; 10 %                                                                            |
| 7   | Gewinn 41 600; ROI alt 41 600 / 467 000 = 8.908 %; Vermögen neu 467 000 − 19 530 = 447 470; ROI neu 9.297 %                                    | 0.39 Prozentpunkte                                                                    |
| 8   | 35 000 / 52 × 3 = 2 019.23 Stück; × 2 500. Der Personalkostenanteil wird nicht gebraucht                                                       | CHF 5 048 077                                                                         |

### Blöcke 2 bis 5

| Nr. | Rechenweg                                                                           | Resultat                                     |
|-----|-------------------------------------------------------------------------------------|----------------------------------------------|
| 9   | Bestellauslösung 12 + Bestellüberwachung 5 + Abwicklung 3 + Lieferantenevaluation 4 | 24 TCHF                                      |
| 10  | Artikel 1: 334 × 436 = 145 624; Summe aller 176 202                                 | 82.65 %                                      |
| 11  | √(2 × 10 000 × 1 000 / (50 × 0.1))                                                  | 2 000 Stück                                  |
| 12  | √(2 × 500 × 50 / (70 × 0.15))                                                       | 69 Stück                                     |
| 13  | √(2 × 1 736 × 103 / (56 × 0.11)) = 240.95                                           | 241 Stück                                    |
| 14  | (14 000 + 8 000 + 3 000 + 2 000) / 4                                                | 6 750 Autos                                  |
| 15  | (5.1 + 9.7 + 9.9 + 2.6 + 8.5) / 5 = 7.16                                            | 7.2                                          |
| 16  | (82 + 97 + 77 + 88 + 91) / 5                                                        | 87 Shampoos                                  |
| 17  | (50 + 25 + 12 + 13) / 4                                                             | 25 Flugzeuge                                 |
| 18  | 0.4 × 3 963 + 0.6 × 4 122 = 4 058.4                                                 | 4 058                                        |
| 19  | (80 − 70) / 80 × 100                                                                | 12.5 %                                       |
| 20  | (600 / 2) / 4 800 × 12                                                              | 0.75 Monate                                  |
| 21  | Vorher 0.76 × 0.89 × 0.29 = 0.196; verdoppelt 0.392                                 | 0.2                                          |
| 22  | Vorher 0.69 × 0.76 × 0.27 = 0.142; verdoppelt 0.283                                 | 0.14                                         |
| 23  | 671 668 / 52 × 11 = 142 083.6 Fahrzeuge; × 19 065                                   | 2 709 Mio. USD                               |
| 24  | 40 / 8                                                                              | 5 Tage                                       |
| 25  | 2; 2 + 5; 2 + 5 + 8; 2 + 5 + 8 + 20                                                 | 2, 7, 15 und 35 Tage                         |
| 26  | 21 + 4 + 9 − 5 − 3                                                                  | 26                                           |
| 27  | Baugruppe 3: 100 + 50 = 150; Material 4: 3 × 100 + 1 × 150; Material 5: 2 × 150     | Material 4: 450 Stück; Material 5: 300 Stück |

### Blöcke 7 bis 12

| Nr. | Rechenweg                                                                                           | Resultat              |
|-----|-----------------------------------------------------------------------------------------------------|-----------------------|
| 28  | 35 / (5 × 10) × 100                                                                                 | 70 %                  |
| 29  | 26 / (5 × 10) × 100                                                                                 | 52 %                  |
| 30  | (1 × 5 + 2 × 2 + 3 × 2) / 9                                                                         | 1.67                  |
| 31  | (3 − 3) / 15 × 100                                                                                  | 0                     |
| 32  | Getrennt 154 × 15 + 163 × 7 = 3 451; (3 451 − 1 192) / 3 451 × 100                                  | 65.46 %               |
| 33  | Getrennt 175 × 15 + 121 × 5 = 3 230; (3 230 − 1 041) / 3 230 × 100                                  | 67.77 %               |
| 34  | Menge 1: 101 / 188 + 0.4 = 0.937; Menge 2: 105 / 1 036 + 0.1 = 0.201; Differenz / 0.937 × 100       | 78.52 %               |
| 35  | Land: 5 × 201 − 106 = 899; Stadt: 5 × 392 − 112 = 1 848                                             | 949                   |
| 36  | 12 807 / 6 498 × 100                                                                                | 197.09 %              |
| 37  | 9 243 / 9 231 × 100                                                                                 | 100.13 %              |
| 38  | 3 + 6 − 3                                                                                           | 6 Tage                |
| 39  | Gewinn 51 901.97; ROI alt 51 901.97 / 411 423 = 12.615 %; ROI neu 51 901.97 / 382 301.91 = 13.576 % | 0.96 Prozentpunkte    |
| 40  | A: 1 036 526 + 2 × 1 551 216 = 4 138 958; B: 1 251 164 + 2 × 1 770 204 = 4 791 572                  | 4.14 Mio. (Angebot A) |
| 41  | China: 1 173.40 × 1.077 + 15 + 94 + 21.58 = 1 394.33; USA: 1 148.16 × 1.077 + 13 + 110 + 22.40      | CHF 1 381.97 (USA)    |
| 42  | China: 1 737.20 × 1.077 + 16 + 91 + 67.76 = 2 045.72; USA: 1 110.08 × 1.077 + 18 + 119 + 41.60      | CHF 1 374.16 (USA)    |
| 43  | 48 000 / 600 000 = 8 %; 600 000 / 400 000 = 1.5; 8 % × 1.5                                          | ROI 12 %              |
| 44  | 0.98 × 0.80 × 0.90 × 0.98 × 0.95 × 0.98 = 0.644                                                     | 64 %                  |
| 45  | 9 × 9 + 2.9 × 9.4                                                                                   | 108.26 kg CO2e        |
| 46  | 3.4 × 4.5 + 6.8 × 3.2                                                                               | 37.06 kg CO2e         |
| 47  | TTS 9 ist grösser als TTR 7                                                                         | 0 (nicht kritisch)    |
