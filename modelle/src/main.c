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
  char b[64];
  while (n) {
    size_t use = 0;
    for (size_t i = 1; i <= n; i++) if (i == n || s[i] == ' ') {
      memcpy(b, s, i); b[i] = 0;
      if (use && textw(f, b) > maxw) break;
      use = i;
    }
    memcpy(b, s, use); b[use] = 0;
    text(f, ST_FIELD, x, y, b);
    y += LINE;
    if (use < n) use++;
    s += use; n -= use;
  }
  return y;
}
static void draw(const Matrix *m, uint8_t no) {
  rect(0, 0, SW, SH, BGC(ST_BG));
  rect(0, 0, SW, 20, BGC(ST_CAT0));
  text(F_L, ST_CAT0, 6, 1, m->name);
  char no_[] = {(char)('1' + no), '/', (char)('0' + N), 0};
  textr(F_S, ST_CAT0, SW - 6, 3, no_);
  textr(F_S, ST_CAT0, SW - 30, 3, m->sub);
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
  /* Fusszeile */
  rect(0, SH - 15, SW, 15, BGC(ST_KEY));
  text(F_S, ST_KEY, 6, SH - 14, m->source);
  if (m->band) rect(148, SH - 12, 12, 9, BAND);
  text(F_S, ST_KEY, 164, SH - 14, m->band ? m->band : m->note);
  textr(F_S, ST_KEY, SW - 6, SH - 14, "Ende");
  plat_flip();
}
int main(void) {
  uint8_t i = 0;
  ui_init();
  for (;;) {
    draw(&models[i], i);
    uint8_t k = plat_key();
    if (k == K_GRAPH || k == K_MODE || k == K_CLEAR || k == K_YEQU) break;
    if (k == K_RIGHT || k == K_DOWN || k == K_ENTER) i = (uint8_t)((i + 1) % N);
    if (k == K_1) i = 0;                          /* Zifferntasten springen direkt */
    if (k == K_2 && N > 1) i = 1;
    if (k == K_3 && N > 2) i = 2;
    if (k == K_LEFT || k == K_UP) i = (uint8_t)((i + N - 1) % N);
  }
  plat_exit();
  return 0;
}
