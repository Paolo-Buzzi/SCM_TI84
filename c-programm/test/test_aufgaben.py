"""Rechnet die Aufgaben aus aufgaben/SCM_Rechenaufgaben.md mit echten Tastenfolgen nach."""
import sys
from scm import *
F = fields
A = [  # Aufgabe, Tasten, erwartete Werte
 (1, "11" + F("36000 225 900 20 1500"), {"Höhere Fracht": "seltener", "Opt. Menge": "300", "Heute optimal": "Nein", "Liefer./Monat": "10", "Ø Best. heute": "750", "Ø Best. optimal": "150", "Neu": "öfter bestellen"}),
 (2, "22" + F("0.5 _ 500 560 540 580"), {"Nächste Prognose": "557.5", "für Periode": "5"}),
 (3, "62" + F("5 25000 50000 5000 3000 10000 6000 3000 2000 400 200 _ _ _ _ 3000 2000"), {"Angebot A": "120'000", "Angebot B": "108'000", "Besser": "Angebot B"}),
 (4, "11" + F("18000 400 3600 10 750"), {"Höhere Fracht": "seltener", "Opt. Menge": "200", "Heute optimal": "Nein", "Liefer./Jahr": "90", "Ø Best. heute": "375", "Ø Best. optimal": "100"}),
 (5, "22" + F("0.5 _ 280 320 310 330"), {"O1.1": "280", "O2.1": "280", "O3.1": "300", "O4.1": "305", "O5.1": "317.5", "Mittelwert Ist": "310"}),
 (6, "12" + F("80 165 220 70 200 360 100 5 150 170 900 100"), {"Grösster Einfluss": "a", "Kleinstes Risiko": "b", "O3.2": "0.1", "Sicherheit c": "0.9"}),
 (7, "61" + F("6.5 640000 155000 17000 295000 12.6"), {"Steigt um Pkt.": "0.3888", "ROI %": "8.908", "ROI neu %": "9.297"}),
 (8, "34" + F("35000 2500 3"), {"Kapital": "5'048'077", "Stück in Arbeit": "2'019.23"}),
 (9, "14" + F("5 1 1 12 5 3 4 6"), {"Operativ": "24"}),
 (10, "13" + F("334 436 19 1385 1421 3"), {"Anteil %": "82.646", "Summe": "176'202", "Grösster Hebel": "Nr. 1"}),
 (11, "11" + F("10000 1000 50 10"), {"Opt. Menge": "2'000", "Kosten heute": "–", "Neu": "–", "Heute optimal": "–"}),
 (12, "11" + F("500 50 70 15 _ 0"), {"Opt. Menge": "69.007"}),
 (13, "11" + F("1736 103 56 11"), {"Opt. Menge": "240.95"}),
 (14, "21" + F("4 _ 3000 7000 14000 8000 3000 2000"), {"Prognose": "6'750"}),
 (15, "21" + F("5 1 5.1 9.7 9.9 2.6 8.5 4.7 7.1 8.3"), {"Prognose": "7.16"}),
 (16, "21" + F("5 _ 63 76 82 97 77 88 91"), {"Prognose": "87"}),
 (17, "21" + F("4 _ 50 25 12 13"), {"Prognose": "25"}),
 (18, "22" + F("0.4 4122 3963"), {"Nächste Prognose": "4'058.4"}),
 (19, "23" + F("80 70"), {"O1.2": "12.5"}),
 (20, "24" + F("600 4800"), {"Monate": "0.75"}),
 (21, "32" + F("0.76 _ 0.89 _ 0.29 2"), {"Steigt um": "0.1962"}),
 (22, "32" + F("69 _ 76 _ 27 2"), {"Steigt um": "0.1416"}),
 (23, "34" + F("671668 11 19065"), {"in Mio.": "2'708.82"}),
 (24, "33" + F("40 8"), {"Durchlaufzeit": "5"}),
 (25, "35" + F("20 8 5 2"), {"Make-to-Stock": "2", "Assemble-to-O.": "7", "Make-to-Order": "15", "Engineer-to-O.": "35"}),
 (26, "31" + F("21 4 9 5 3"), {"Nettobedarf": "26"}),
 (27, "36" + F("100 _ _ _ _ _ _ 50 _ _ _ _ _ _ _ 1 1 2 1 _ _ _ 1 3 3 1 _ _ _ 3 2"), {"O3.1": "150", "O4.1": "450", "O5.1": "300"}),
 (28, "41" + F("10 9 3 5 9 9"), {"CSAT %": "70"}),
 (29, "41" + F("_ 1 7 2 7 9"), {"CSAT %": "52", "Antworten": "5"}),
 (30, "42" + F("5 2 2"), {"CES": "1.667"}),
 (31, "43" + F("3 9 3"), {"NPS": "0"}),
 (32, "51" + F("154 15 163 7 1192"), {"Verbundvorteil %": "65.459"}),
 (33, "51" + F("175 15 121 5 1041"), {"Verbundvorteil %": "67.771"}),
 (34, "52" + F("188 1036 101 105 .4 .1"), {"Kostenvorteil %": "78.516"}),
 (35, "53" + F("5 103 196 98 196 106 112"), {"Gewinn Land": "899", "Gewinn Stadt": "1'848", "Dichtevorteil": "949"}),
 (36, "64" + F("9713 1987 1107 3578 2920"), {"Working Cap. %": "197.09"}),
 (37, "64" + F("2126 3536 3581 2058 7173"), {"Working Cap. %": "100.13"}),
 (38, "65" + F("3 6 3"), {"Cash-to-Cash": "6"}),
 (39, "61" + F("7.9 656987 187878 18268 205277 15.5"), {"Steigt um Pkt.": "0.9609"}),
 (40, "62" + F("2 676627 966274 1098917 1458741 239348 166707 11832 12916 194377 125378 6742 6462 19531 13157 351630 287657 11262 15924"), {"Angebot A": "4'138'958", "Angebot B": "4'791'572", "in Mio.": "4.139", "Besser": "Angebot A"}),
 (41, "63" + F("1079 1120 8 2.2 2.7 4.8 9.1 8 15 13 7.7 7.7 94 110 2 2"), {"ex China": "1'394.33", "ex USA": "1'381.97", "Besser": "USA"}),
 (42, "63" + F("1694 1040 6 9.6 2.1 1.3 5.1 6 16 18 7.7 7.7 91 119 4 4"), {"ex China": "2'045.72", "ex USA": "1'374.16"}),
 (43, "61" + F("_ 600000 _ _ 400000 _ 48000"), {"ROI %": "12", "Umsatzrend. %": "8", "Kapitalumschlag": "1.5", "ROI neu %": "–"}),
 (44, "44" + F("98 80 90 98 95 98"), {"Perfekt %": "64.378"}),
 (45, "54" + F("9 9 2.9 9.4"), {"Total kg CO2e": "108.26"}),
 (46, "54" + F("3.4 4.5 6.8 3.2"), {"Total kg CO2e": "37.06"}),
 (47, "55" + F("7 9"), {"REI": "0", "Element": "nicht kritisch"}),
 # Moodle-Frage Kraljic (Wahr/Falsch): Risiko c 0.12, Sicherheit d 0.54, Wirkung a 0.01, Wirkung b 0.07
 ("Kraljic Moodle", "12" + F("150 161 101 103 67 253 95 8 48 245 867 122 87 279 204 175"), {"O1.1": "0.0078", "O2.1": "0.0663", "O3.2": "0.1234", "Sicherheit d": "0.5383", "Grösster Einfluss": "c"}),
 # Sonderfaelle
 ("Grosse Zahl", "34" + F("123456789 98765 52"), {"Kapital": "12'193'209'765'585"}),
 ("Working Capital ohne Schulden", "64" + F("100 20"), {"Working Cap. %": "–", "Kurzfr. Verb.": "–"}),
 ("Bestellmenge leer", "11", {"Höhere Fracht": "–"}),
 ("leer", "33", {"Durchlaufzeit": "–"}),
 ("Durch 0", "33" + F("5 0"), {"Durchlaufzeit": "–"}),
 ("Rückwärts", "33" + F("_ 8 5"), {"Bestand": "40"}),
 ("Klammern", "31" + F("(2+3)*4^2/8-N1"), {"Nettobedarf": "11"}),
 ("Unfertig", "31" + "20+", {"Nettobedarf": "–"}),
 ("Löschen", "31" + "205B" + "E", {"Nettobedarf": "20"}),
 ("Ersetzen", "31" + "205EU" + "7E", {"Nettobedarf": "7"}),
 ("Leeren", "31" + "205E" + "WW", {"Nettobedarf": "–"}),
 ("Leeren abgebrochen", "31" + "205E" + "WDW", {"Nettobedarf": "205"}),
 ("Merken", "31" + "205EY2YY31", {"Nettobedarf": "205"}),
 ("Zyklus", "36" + F("1 2 1 _ _ _ _ 1 1 1"), {"Bedarf": "Zyklus, bitte Teile prüfen"}),
 ("Falscher Knoten", "36" + F("1 99 1"), {}),
]
if __name__ == "__main__":
    exe = build(); bad = 0
    for n, k, want in A:
        got = run(exe, k + "?" + "T")[0][0]
        for a, b in want.items():
            if got.get(a) != b: bad += 1; print("FEHLER", n, a, "erwartet", b, "erhalten", got.get(a))
    print(len(A), "Faelle,", bad, "Abweichungen")
    # Zufallstasten: darf nie abstuerzen (Speicherpruefung ist eingeschaltet)
    import random
    for seed in range(300):
        r = random.Random(seed)
        keys = str(r.randint(1, 6)) + str(r.randint(1, 6)) + "".join(r.choice("0123456789.+-*/^()DLRUEECBNTWY") for _ in range(400))
        run(exe, keys + "!")
    print("300 Zufallslaeufe ohne Absturz")
    sys.exit(bad > 0)
