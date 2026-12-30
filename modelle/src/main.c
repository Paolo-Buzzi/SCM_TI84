/* SCM-Modelle als Bild auf dem TI-84 Plus CE. Neues Modell: unten in models[] ergaenzen. */
#include "ui.h"
#include <string.h>

/* Zeilen: "-" Aufzaehlung, ">" Folgerung mit Pfeil, getrennt durch \n */
typedef struct { const char *title, *text; uint8_t color; } Quad;
typedef struct {
  const char *name, *source, *yaxis, *xaxis, *band;   /* band: Text zur Diagonale oder NULL */
  Quad q[4];                                          /* oben links, oben rechts, unten links, unten rechts */
} Matrix;

static const Matrix models[] = {
  {"Beschaffungsportfolio", "van Weele & Essig, 2017", "Wirkung auf die Finanzergebnisse", "Versorgungsrisiko", "Marktgleichgewicht", {
    {"Hebel-Lieferanten", "-hohe Zahl von Konkurrenten\n-Massenprodukte\n>Nachfragedominanz", 1},
    {"strategische Lieferanten", "-Marktführer\n-spezielles Know-how\n>Machtverhältnis zwischen Nachfrager und Anbieter unbestimmt", 5},
    {"Routine-Lieferanten", "-grosses Angebot\n-hohe Zahl abhängiger Lieferanten\n>Zahl der Lieferanten verringern", 4},
    {"Engpass-Lieferanten", "-Technologieführer\n-allenfalls geringe Ausweichmöglichkeit\n>Anbieterdominanz", 2},
  }},
};
#define N (sizeof models / sizeof models[0])

/* obere Felder: 6 Textzeilen, untere: 5 */
enum { L = 9, TOP = 37, CW = 153, RH = 89, RH2 = 77, GAP = 2, W = 2 * CW + GAP, H = RH + RH2 + GAP, LINE = 12 };
#define BAND BGC(ST_RES)

/* eine Zeile Text mit Umbruch an Leerzeichen; gibt die naechste y-Position zurueck */
static int para(int x, int y, int maxw, const char *s, size_t n) {
  char b[64];
  while (n) {
    size_t use = 0;
    for (size_t i = 1; i <= n; i++) if (i == n || s[i] == ' ') {
      memcpy(b, s, i); b[i] = 0;
      if (use && textw(F_S, b) > maxw) break;
      use = i;
    }
    memcpy(b, s, use); b[use] = 0;
    text(F_S, ST_FIELD, x, y, b);
    y += LINE;
    if (use < n) use++;
    s += use; n -= use;
  }
  return y;
}
static void draw(const Matrix *m, uint8_t no) {
  rect(0, 0, SW, SH, BGC(ST_BG));
  rect(0, 0, SW, 22, BGC(ST_CAT0));
  text(F_L, ST_CAT0, 6, 2, m->name);
  if (m->band) {
    int w = textw(F_S, m->band);
    text(F_S, ST_CAT0, SW - 6 - w, 4, m->band);
    rect(SW - 6 - w - 16, 6, 12, 10, BAND);
  }
  /* Achsen */
  text(F_S, ST_BG, L + 3, 23, "hoch");
  text(F_S, ST_BG, (SW - textw(F_S, m->yaxis)) / 2, 23, m->yaxis);
  rect(4, 28, 1, TOP + H + 5 - 28, FGC(ST_BG));
  for (int i = 0; i < 4; i++) rect(4 - i, 25 + i, 2 * i + 1, 1, FGC(ST_BG));
  int by = TOP + H + 4;
  text(F_S, ST_BG, L + 3, by + 2, "gering");
  text(F_S, ST_BG, (SW - textw(F_S, m->xaxis)) / 2, by + 2, m->xaxis);
  text(F_S, ST_BG, SW - 12 - textw(F_S, "hoch"), by + 2, "hoch");
  rect(4, by, SW - 10, 1, FGC(ST_BG));
  for (int i = 0; i < 4; i++) rect(SW - 4 - i, by - i, 1, 2 * i + 1, FGC(ST_BG));
  /* Felder mit Diagonale */
  rect(L - 1, TOP - 1, W + 2, H + 2, FGC(ST_BG));
  for (uint8_t i = 0; i < 4; i++) {
    int x = L + (i & 1) * (CW + GAP), y = i < 2 ? TOP : TOP + RH + GAP, h = i < 2 ? RH : RH2;
    rect(x, y, CW, h, BGC(ST_FIELD));
    if (m->band) for (int r = 0; r < h; r++) {
      int c = L + (TOP + H - y - r) * W / H, a = c - 24, b = c + 24;
      if (a < x) a = x;
      if (b > x + CW) b = x + CW;
      rect(a, y + r, b - a, 1, BAND);
    }
    const Quad *q = &m->q[i];
    rect(x, y, CW, 15, BGC(q->color));
    text(F_M, q->color, x + (CW - textw(F_M, q->title)) / 2, y, q->title);
    y += 15;
    for (const char *s = q->text; *s;) {
      const char *e = strchr(s, '\n');
      size_t n = e ? (size_t)(e - s) : strlen(s);
      text(F_S, ST_FIELD, x + 3, y, *s == '>' ? "→" : "–");
      y = para(x + 16, y, CW - 18, s + 1, n - 1);
      s += n + (e != NULL);
    }
  }
  /* Fusszeile */
  rect(0, SH - 15, SW, 15, BGC(ST_KEY));
  text(F_S, ST_KEY, 6, SH - 14, m->source);
  text(F_S, ST_KEY, 256 + (64 - textw(F_S, "Ende")) / 2, SH - 14, "Ende");
  if (N > 1) { char b[] = {(char)('1' + no), '/', (char)('0' + N), 0}; text(F_S, ST_KEY, 200, SH - 14, b); }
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
    if (k == K_LEFT || k == K_UP) i = (uint8_t)((i + N - 1) % N);
  }
  plat_exit();
  return 0;
}
