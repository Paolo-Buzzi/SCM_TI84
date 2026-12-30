/* SCM-Modelle als Bild auf dem TI-84 Plus CE. Neues Modell: unten in models[] ergaenzen. */
#include "ui.h"
#include <string.h>

/* Zeilen: "-" Aufzaehlung, ">" Folgerung mit Pfeil, "*" fett, " " normal, getrennt durch \n.
   Platz: 6 Zeilen je Feld, laengere Texte brechen um */
typedef struct { const char *title, *text; uint8_t color; } Quad;
typedef struct {
  const char *name, *sub, *source, *yaxis, *xaxis;
  const char *band, *note;                            /* Text zur Diagonale, sonst NULL und Hinweis */
  Quad q[4];                                          /* oben links, oben rechts, unten links, unten rechts */
} Matrix;

#define PORTFOLIO "Beschaffungsportfolio"
#define AXES "van Weele & Essig, 2017", "Wirkung auf die Finanzergebnisse", "Versorgungsrisiko"
static const Matrix models[] = {
  {PORTFOLIO, "Produkte", AXES, "Marktgleichgewicht", NULL, {
    {"Hebelprodukte", "-alternative Bezugsquellen vorhanden\n-Substitution möglich\n>Wettbewerb durch Ausschreibungen", 1},
    {"strategische Produkte", "-hoher Anteil an den Selbstkosten\n-Abhängigkeit vom Lieferanten\n>Performance-basierte Partnerschaft", 5},
    {"Routineprodukte", "-grosse Produktvielfalt\n-hohe logistische Komplexität\n-arbeitsintensiv\n>Systemkontrakte und E-Commerce-Lösungen", 4},
    {"Engpassprodukte", "-monolithische Marktverhältnisse\n-hohe Eintrittsbarrieren\n>Versorgung sichern und alternative Bezugsquellen suchen", 2},
  }},
  {PORTFOLIO, "Lieferanten", AXES, "Marktgleichgewicht", NULL, {
    {"Hebel-Lieferanten", "-hohe Zahl von Konkurrenten\n-Massenprodukte\n>Nachfragedominanz", 1},
    {"strategische Lieferanten", "-Marktführer\n-spezielles Know-how\n>Machtverhältnis zwischen Nachfrager und Anbieter unbestimmt", 5},
    {"Routine-Lieferanten", "-grosses Angebot\n-hohe Zahl abhängiger Lieferanten\n>Zahl der Lieferanten verringern", 4},
    {"Engpass-Lieferanten", "-Technologieführer\n-allenfalls geringe Ausweichmöglichkeit\n>Anbieterdominanz", 2},
  }},
  {PORTFOLIO, "Bsp. Drucker Océ", AXES, NULL, "Produkteentwicklung", {
    {"2. Hebelprodukte", "*Co-Design (Early Supplier Involvement)\n Beschichtungen, Rahmen, Motoren, Kupplungen", 1},
    {"1. strategische Produkte", "*Co-Entwicklung\n TL-Lampen, Linsen, Ausgabeeinheiten, Gehäuse, Bildbearbeitungsmodule", 5},
    {"4. Routineprodukte", "*Co-Making (Bau nach vorgegebenen Spezifikationen)\n einfache vorgeformte Teile, mechanische Bauteile", 4},
    {"3. Engpassprodukte", "*Co-Design (Early Supplier Involvement)\n Transportmaterialien aus Gummi, Reflektoren, spezielle Oberflächenveredelungen", 2},
  }},
};
#define N (sizeof models / sizeof models[0])

enum { L = 9, TOP = 35, CW = 153, RH = 87, GAP = 2, W = 2 * CW + GAP, H = 2 * RH + GAP, LINE = 12 };
#define BAND BGC(ST_RES)

/* eine Zeile Text mit Umbruch an Leerzeichen; gibt die naechste y-Position zurueck */
static int para(uint8_t f, int x, int y, int maxw, const char *s, size_t n) {
  char b[96];
  while (n) {
    size_t use = 0;
    for (size_t i = 1; i <= n; i++) if (i == n || s[i] == ' ') {
      if (i >= sizeof b) break;                     /* nie ueber den Puffer hinaus */
      memcpy(b, s, i); b[i] = 0;
      if (use && textw(f, b) > maxw) break;
      use = i;
    }
    if (!use) return y;
    memcpy(b, s, use); b[use] = 0;
    text(f, ST_FIELD, x, y, b);
    y += LINE;
    if (use < n) use++;
    s += use; n -= use;
  }
  return y;
}
static void head(const char *a, const char *sub, uint8_t no, const char *source);
static void draw(const Matrix *m, uint8_t no) {
  head(m->name, m->sub, no, m->source);
  /* Achsen */
  text(F_S, ST_BG, L + 3, 20, "hoch");
  text(F_S, ST_BG, (SW - textw(F_S, m->yaxis)) / 2, 20, m->yaxis);
  rect(4, 25, 1, TOP + H + 2 - 25, FGC(ST_BG));
  for (int i = 0; i < 4; i++) rect(4 - i, 22 + i, 2 * i + 1, 1, FGC(ST_BG));
  int by = TOP + H + 1;
  text(F_S, ST_BG, L + 3, by - 1, "gering");
  text(F_S, ST_BG, (SW - textw(F_S, m->xaxis)) / 2, by - 1, m->xaxis);
  text(F_S, ST_BG, SW - 4 - textw(F_S, "hoch →"), by - 1, "hoch →");
  /* Felder mit Diagonale */
  rect(L - 1, TOP - 1, W + 2, H + 2, FGC(ST_BG));
  for (uint8_t i = 0; i < 4; i++) {
    int x = L + (i & 1) * (CW + GAP), y = TOP + (i >> 1) * (RH + GAP);
    rect(x, y, CW, RH, BGC(ST_FIELD));
    if (m->band) for (int r = 0; r < RH; r++) {
      int c = L + (TOP + H - y - r) * W / H, a = c - 24, b = c + 24;
      if (a < x) a = x;
      if (b > x + CW) b = x + CW;
      rect(a, y + r, b - a, 1, BAND);
    }
    const Quad *q = &m->q[i];
    rect(x, y, CW, 14, BGC(q->color));
    text(F_M, q->color, x + (CW - textw(F_M, q->title)) / 2, y - 1, q->title);
    y += 14;
    for (const char *s = q->text; *s;) {
      const char *e = strchr(s, '\n');
      size_t n = e ? (size_t)(e - s) : strlen(s);
      if (*s == '>' || *s == '-') {
        text(F_S, ST_FIELD, x + 3, y, *s == '>' ? "→" : "–");
        y = para(F_S, x + 16, y, CW - 17, s + 1, n - 1);
      } else y = para(*s == '*' ? F_M : F_S, x + 4, y, CW - 6, s + 1, n - 1);
      s += n + (e != NULL);
    }
  }
  if (m->band) rect(148, SH - 12, 12, 9, BAND);
  text(F_S, ST_KEY, 164, SH - 14, m->band ? m->band : m->note);
}
/* ---------- ABC- und XYZ-Analyse ---------- */
enum { GX = 84, GY = 60, GW = 232, GH = 160, GMID = 81 };
static const uint8_t curve[] = {                      /* Trennlinie: x je Zeile, oben I/II, ab GMID III/II */
  107,107,107,107,107,107,107,107,107,107,107,106,106,106,106,106,106,105,105,105,105,104,104,104,
  103,103,103,102,102,102,101,101,100,100,99,99,98,98,97,96,96,95,94,94,93,92,91,90,
  90,89,88,87,86,85,84,82,81,80,79,77,76,74,73,71,70,68,66,64,62,60,58,55,
  52,50,47,43,40,36,31,26,20,0,0,21,31,40,47,53,59,64,69,73,77,81,85,88,
  91,95,98,100,103,106,109,111,113,116,118,120,122,124,126,128,130,131,133,135,136,138,139,141,
  142,144,145,146,147,149,150,151,152,153,154,155,156,156,157,158,159,160,160,161,162,162,163,163,
  164,164,165,165,165,166,166,166,167,167,167,167,167,168,168,168,168,
};
static void harrow(int y, uint8_t st, const char *l, const char *m, const char *r) {
  uint8_t c = FGC(st);
  int x0 = GX + textw(F_S, l) + 4, x1 = SW - 8 - textw(F_S, r), w = textw(F_S, m), mx = GX + (GW - w) / 2;
  text(F_S, st, GX, y, l);
  text(F_S, st, SW - 4 - textw(F_S, r), y, r);
  rect(x0, y + 7, mx - 4 - x0, 1, c);
  rect(mx + w + 4, y + 7, x1 - mx - w - 4, 1, c);
  text(F_S, st, mx, y, m);
  for (int i = 0; i < 4; i++) { rect(x0 + i, y + 7 - i, 1, 2 * i + 1, c); rect(x1 - 1 - i, y + 7 - i, 1, 2 * i + 1, c); }
}
static void lines(uint8_t st, int x, int y, const char *roman, const char *a, const char *b, const char *c) {
  text(F_M, st, x, y, roman);
  text(F_S, st, x, y + 14, a);
  if (b) text(F_S, st, x, y + 27, b);
  if (c) text(F_S, st, x, y + 40, c);
}
static void abc_chart(uint8_t no) {
  head("ABC- und XYZ-Analyse", "Grafik", no, "Werner, 2017, ergänzt aus Grabner, 2017");
  harrow(20, ST_BLUE, "hoch", "Wert", "tief");
  harrow(33, ST_GREEN, "tief", "Menge", "hoch");
  static const char *const abc[] = {"A-Teile", "B-Teile", "C-Teile"}, *const xyz[] = {"X-Güter", "Y-Güter", "Z-Güter"};
  for (int i = 0; i < 3; i++) {
    text(F_M, ST_BG, GX + GW * (2 * i + 1) / 6 - textw(F_M, abc[i]) / 2, 45, abc[i]);
    textr(F_M, ST_BG, GX - 4, i == 0 ? GY + 16 : i == 1 ? GY + GMID - 7 : GY + GH - 34, xyz[i]);
  }
  /* Achse links */
  uint8_t red = FGC(ST_RED);
  rect(5, GY, 1, GH + 1, red);
  for (int i = 0; i < 4; i++) { rect(5 - i, GY + i, 2 * i + 1, 1, red); rect(5 - i, GY + GH - i, 2 * i + 1, 1, red); }
  text(F_S, ST_RED, 12, GY - 1, "gut");
  text(F_S, ST_RED, 12, GY + 38, "Vorhersage-");
  text(F_S, ST_RED, 12, GY + 51, "genauigkeit");
  text(F_S, ST_RED, 12, GY + GH - 13, "schlecht");
  /* Flaechen und Trennlinien */
  uint8_t ink = FGC(ST_BG);
  rect(GX - 1, GY - 1, GW + 3, GH + 3, ink);
  for (int r = 0; r <= GH; r++) {
    int c = curve[r], n = curve[r < GH ? r + 1 : r];
    rect(GX, GY + r, c, 1, BGC(r < GMID ? ST_T1 : ST_T3));
    rect(GX + c, GY + r, GW + 1 - c, 1, BGC(ST_T2));
    int a = c < n ? c : n, w = (c < n ? n - c : c - n) + 2;
    rect(GX + a, GY + r, w, 1, ink);
  }
  lines(ST_T1, GX + 5, GY + 2, "I", "Bedarfs-", "synchrone", "Beschaffung");
  lines(ST_T2, GX + 108, GY + 56, "II", "Vorratsbeschaffung", NULL, NULL);
  lines(ST_T3, GX + 8, GY + 98, "III", "Fallweise", "Beschaffung", NULL);
}
static void abc_rules(uint8_t no) {
  static const struct { const char *k, *t; uint8_t c; } row[] = {
    {"A-Teile", "kapitalintensiv, hohes Stillstandsrisiko bei Ausfall, hohe Lagerhaltungskosten", 0},
    {"B-Teile", "Normteile, klassische Standardmaschinenbaugruppen", 0},
    {"C-Teile", "Klein- und Verschleissteile, geringer Wert, grosse Menge", 0},
    {"X-Güter", "gute Vorhersagegenauigkeit, Kleinteile, fertigungssynchrone Steuerung", 3},
    {"Y-Güter", "durchschnittliche Vorhersagegenauigkeit, Vorratsbeschaffung", 3},
    {"Z-Güter", "schlechte Vorhersagegenauigkeit, Sicherheitsbestand erforderlich", 3},
  };
  head("ABC- und XYZ-Analyse", "Merkmale", no, "Bestandsmanagement");
  int y = 22;
  for (uint8_t i = 0; i < 6; i++) {
    rect(4, y, SW - 8, 25, BGC(ST_FIELD));
    rect(4, y, 56, 25, BGC(row[i].c));
    text(F_M, row[i].c, 8, y + 5, row[i].k);
    para(F_S, 64, y, SW - 70, row[i].t, strlen(row[i].t));
    y += 27;
  }
  static const char rule[] = "Teile in richtiger Qualität und Menge pünktlich am richtigen Ort. Fehlende Teile stoppen die Produktion (Stock-Outs). Lagerkosten dürfen nicht ausufern.";
  para(F_S, 6, y, SW - 10, rule, sizeof rule - 1);
}
#define PAGES (N + 2)
static void head(const char *a, const char *sub, uint8_t no, const char *source) {
  rect(0, 0, SW, SH, BGC(ST_BG));
  rect(0, 0, SW, 20, BGC(ST_CAT0));
  text(F_L, ST_CAT0, 6, 1, a);
  char b[] = {(char)('1' + no), '/', (char)('0' + PAGES), 0};
  textr(F_S, ST_CAT0, SW - 6, 3, b);
  textr(F_S, ST_CAT0, SW - 30, 3, sub);
  rect(0, SH - 15, SW, 15, BGC(ST_KEY));
  text(F_S, ST_KEY, 6, SH - 14, source);
  textr(F_S, ST_KEY, SW - 6, SH - 14, "Ende");
}
int main(void) {
  static const uint8_t digits[] = {K_1, K_2, K_3, K_4, K_5, K_6, K_7, K_8, K_9};
  uint8_t i = 0;
  ui_init();
  for (;;) {
    if (i < N) draw(&models[i], i);
    else if (i == N) abc_chart(i);
    else abc_rules(i);
    plat_flip();
    uint8_t k = plat_key();
    if (k == K_GRAPH || k == K_MODE || k == K_CLEAR || k == K_YEQU) break;
    if (k == K_RIGHT || k == K_DOWN || k == K_ENTER) i = (uint8_t)((i + 1) % PAGES);
    if (k == K_LEFT || k == K_UP) i = (uint8_t)((i + PAGES - 1) % PAGES);
    for (uint8_t d = 0; d < PAGES; d++) if (k == digits[d]) i = d;   /* Zifferntasten springen direkt */
  }
  plat_exit();
  return 0;
}
