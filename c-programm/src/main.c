/* SCM-Rechner fuer den TI-84 Plus CE: Menues, Formulare, Tastatur */
#include "calc.h"
#include "ui.h"
#include <string.h>

#ifdef HOST
typedef uint32_t uint24_t;
#endif

#define NCELL 520
static char pool[NCELL][CELL];                  /* Eingaben bleiben bis zum Beenden erhalten */
static uint24_t start[6][6];
static const Calc *C;
static char (*cell)[CELL];
static uint8_t cat, ncells, cur, top;
static bool fresh, sure, quit;

static void header(const char *a, const char *b) {
  rect(0, 0, SW, 22, BGC(cat));
  text(F_L, cat, 6, 2, a);
  if (b) textr(F_S, cat, SW - 6, 5, b);
}
static void key(uint8_t i, const char *s) {
  int x = i * 64 + (i > 0);
  rect(x, SH - 15, i * 64 + 64 - x, 15, BGC(ST_KEY));
  text(F_S, ST_KEY, i * 64 + (64 - textw(F_S, s)) / 2, SH - 14, s);
}
static void keys(const char *const k[5]) {
  rect(0, SH - 15, SW, 15, BGC(ST_KEY));
  for (uint8_t i = 0; i < 5; i++) {
    if (i) rect(i * 64, SH - 13, 1, 11, FGC(ST_MUTED));
    if (k[i]) key(i, k[i]);
  }
}
static uint8_t digit(uint8_t k) {
  static const uint8_t d[] = {K_0, K_1, K_2, K_3, K_4, K_5, K_6, K_7, K_8, K_9};
  for (uint8_t i = 0; i < 10; i++) if (d[i] == k) return i;
  return 255;
}
static bool back(uint8_t k) { return k == K_YEQU || k == K_MODE; }

/* ---------- Formular ---------- */
static uint8_t tr(uint8_t i) { return (uint8_t)((i - C->npar) / C->nin); }
static int bodytop(void) { return 25 + C->npar * 16; }
static uint8_t visible(void) {
  int h = SH - 15 - C->nres * 16 - 2 - bodytop() - 13;
  uint8_t v = (uint8_t)(h / 15);
  return v < C->nrow ? v : C->nrow;
}
/* val[i] = Wert von Feld i; nur das geaenderte Feld wird neu ausgewertet */
static num val[MAXR * MAXC + 10];
static void value(uint8_t i) { val[i] = cell[i][0] ? eval(cell[i]) : NONE; }
static void compute(void) {
  const num *v = val;
  for (uint8_t p = 0; p < 10; p++) P[p] = p < C->npar ? *v++ : NONE;
  for (uint8_t r = 0; r < MAXR; r++) for (uint8_t c = 0; c < MAXC; c++)
    T[r][c] = r < C->nrow && c < C->nin ? *v++ : NONE;
  run(C);
}
static bool plain(const char *s) { for (; *s; s++) if (!((*s >= '0' && *s <= '9') || *s == '.')) return false; return true; }

/* Jedes Element zeichnet sich samt Hintergrund in den unsichtbaren Puffer. Beim ersten Aufbau (full)
   wird danach der ganze Puffer gezeigt, sonst wird nur dieses Rechteck auf den Bildschirm kopiert. */
static bool full;
static int x0, cw;                              /* Tabelle: linker Rand und Spaltenbreite */
static num seenO[MAXR][4];                      /* was gerade auf dem Bildschirm steht */
static Res seen[12];
static char seent[12][24];
static uint8_t seen_n;

static void show(int x, int y, int w, int h) { if (!full) plat_show(x, y, w, h); }
static bool same(const num *a, const num *b) { return !memcmp(a, b, sizeof *a); }
static int rowy(uint8_t r) { return bodytop() + 13 + (r - top) * 15; }

static void field(uint8_t i) {
  const char *s = cell[i];
  char b[32];
  bool act = i == cur;
  uint8_t st = act ? ST_ACTIVE : ST_FIELD;
  int x = 204, y = 25 + i * 16, w = 110;
  if (i >= C->npar) { x = x0 + (i - C->npar) % C->nin * cw; y = rowy(tr(i)); w = cw - 1; }
  rect(x, y, w, 14, act ? BGC(cat) : FGC(ST_LINE));
  rect(x + 1, y + 1, w - 2, 12, BGC(st));
  if (!act && *s) {
    if (!ok(val[i])) st = ST_ERR;
    else if (!plain(s)) { fmt(val[i], b); s = b; }
  }
  int tw = textw(F_S, s);
  while (*s && tw > w - 6) { char c[2] = {*s++, 0}; tw -= textw(F_S, c); }
  text(F_S, st, x + w - 4 - tw, y, s);
  if (act) rect(x + w - 3, y + 2, 1, 10, FGC(cat));
  show(x, y, w, 14);
}
/* Beschriftung des Einzelfelds oder der Tabellenzeile, zu der Feld i gehoert */
static void label(uint8_t i, bool on) {
  uint8_t st = on ? ST_BG : ST_MUTED;
  int y, w = 204;
  if (i < C->npar) {
    y = 25 + i * 16;
    rect(0, y, w, 14, BGC(ST_BG));
    text(F_S, st, 8, y, C->par[i]);
  } else {
    uint8_t r = tr(i);
    y = rowy(r); w = x0;
    rect(0, y, w, 14, BGC(ST_BG));
    if (C->row) text(F_S, st, 8, y, C->row[r]);
    else {
      char b[3] = {(char)('0' + (r + 1) / 10), (char)('0' + (r + 1) % 10), 0};
      textr(F_S, st, x0 - 4, y, r < 9 ? b + 1 : b);
    }
  }
  show(0, y, w, 14);
}
/* Zahl fuer w Pixel: wenn noetig Nachkommastellen, dann Trennzeichen weglassen */
static bool fit(num v, char *b, int w) {
  fmt(v, b);
  while (textw(F_S, b) > w && strchr(b, '.')) { size_t l = strlen(b); b[l - 1] = 0; if (b[l - 2] == '.') b[l - 2] = 0; }
  if (textw(F_S, b) > w) { char *o = b; for (char *a = b; *a; a++) if (*a != '\'') *o++ = *a; *o = 0; }
  return textw(F_S, b) <= w;
}
static void outcell(uint8_t r, uint8_t c) {
  char b[40];
  int x = x0 + (C->nin + c) * cw, y = rowy(r);
  seenO[r][c] = O[r][c];
  rect(x - 1, y, cw, 14, BGC(ST_BG));
  if (ok(O[r][c])) {
    const char *h = C->col[C->nin + c];
    if (h[0] == 'K' && h[1] == 'l') { b[0] = (char)('A' + (int)O[r][c]); b[1] = 0; }
    else if (!fit(O[r][c], b, cw - 3)) {        /* passt nicht: in Millionen, nie Ziffern abschneiden */
      if (fit(O[r][c] / 1000000, b, cw - 14)) strcat(b, "M"); else strcpy(b, "gross");
    }
    textr(F_S, ST_BG, x + cw - 4, y, b);
  }
  show(x - 1, y, cw, 14);
}
static void result(uint8_t r) {
  char b[40];
  bool one = nres == 1;
  int x = r & 1 ? 160 : 0, y = SH - 15 - C->nres * 16 + (r >> 1) * 16, w = one ? SW : 160;
  rect(x, y, w, 16, BGC(ST_RES));
  if (r < nres) {
    const char *l = res[r].label;
    int lx = r & 1 ? x + 9 : x + 6;
    text(F_S, ST_RESM, lx, y + 1, l);
    if (res[r].txt) strcpy(b, res[r].txt); else fmt(res[r].v, b);
    int xr = one ? SW - 8 : lx + 145, xl = lx + 4 + textw(F_S, l);
    uint8_t f = xr - textw(F_M, b) < xl ? F_S : F_M;    /* lange Zahl: kleinere Schrift */
    int tw = textw(f, b);
    if (xr - tw < xl) rect(xr - tw - 3, y, tw + 3, 15, BGC(ST_RES));   /* Zahl hat Vorrang vor dem Text */
    textr(f, ST_RES, xr, f == F_S ? y + 1 : y, b);
  }
  show(x, y, w, 16);
}
/* Resultate nachfuehren: nur zeichnen, was anders ist als auf dem Bildschirm */
static void results(void) {
  compute();
  if (C->nin) for (uint8_t v = visible(), j = 0; j < v; j++)
    for (uint8_t c = 0; c < C->nout; c++) if (!same(&seenO[top + j][c], &O[top + j][c])) outcell(top + j, c);
  bool all = full || nres != seen_n;
  for (uint8_t r = 0; r < C->nres * 2; r++) {
    if (!all) {
      if (r >= nres) break;
      const Res *a = &seen[r], *b = &res[r];
      if (same(&a->v, &b->v) && !strcmp(a->label, b->label) &&
          (a->txt ? b->txt && !strcmp(seent[r], b->txt) : !b->txt)) continue;
    } else if (nres == 1 && r) continue;
    result(r);
    if (r < nres) { seen[r] = res[r]; if (res[r].txt) strcpy(seent[r], res[r].txt); }
  }
  seen_n = nres;
}
static void row(uint8_t r) {
  uint8_t i = (uint8_t)(C->npar + r * C->nin);
  label(i, cur >= C->npar && tr(cur) == r);
  for (uint8_t c = 0; c < C->nin; c++) field(i + c);
  for (uint8_t c = 0; c < C->nout; c++) outcell(r, c);
}
static void scrollbar(void) {
  uint8_t n = visible();
  if (n == C->nrow) return;
  int h = n * 15, y = bodytop() + 13;
  rect(SW - 5, y, 3, h, FGC(ST_LINE));
  rect(SW - 5, y + h * top / C->nrow, 3, h * n / C->nrow, BGC(cat));
  show(SW - 5, y, 3, h);
}
static void clear_key(void) {
  key(1, sure ? "Sicher?" : "Leeren");
  show(65, SH - 15, 63, 15);
}
static void draw_form(void) {
  full = true;
  for (uint8_t i = 0; i < ncells; i++) value(i);
  compute();
  rect(0, 22, SW, SH - 22, BGC(ST_BG));
  header(C->name, cats[cat].name);
  if (C->nin) {
    uint8_t n = visible(), k = C->nin + C->nout;
    int lw = C->row ? 0 : 18;
    if (C->row) for (uint8_t r = 0; r < C->nrow; r++) { int w = textw(F_S, C->row[r]) + 8; if (w > lw) lw = w; }
    int right = n < C->nrow ? SW - 8 : SW - 4;
    cw = (right - 6 - lw) / k;
    if (cw > 110) cw = 110;
    x0 = right - cw * k;
    for (uint8_t c = 0; c < k; c++) textr(F_S, ST_MUTED, x0 + (c + 1) * cw - 4, bodytop() - 1, C->col[c]);
    for (uint8_t j = 0; j < n; j++) row(top + j);
    scrollbar();
  }
  for (uint8_t i = 0; i < C->npar; i++) { label(i, i == cur); field(i); }
  rect(0, SH - 17 - C->nres * 16, SW, 2, BGC(cat));
  results();
  keys((const char *const[]){"Zurück", 0, "", "Lösung", "Ende"});
  clear_key();
  plat_flip();
  full = false;
}
/* Tabelle nach dem Blaettern: um eine Zeile verschieben statt alles neu zeichnen */
static void scroll(uint8_t old) {
  uint8_t n = visible();
  int d = top - old, y = bodytop() + 13;
  if (d == 1 || d == -1) {
    plat_scroll(y, (n - 1) * 15, d * 15);
    row(d > 0 ? top + n - 1 : top);
  } else for (uint8_t j = 0; j < n; j++) row(top + j);
  scrollbar();
}
static void solution(void) {
  want_steps = true;
  compute();
  want_steps = false;
  rect(0, 22, SW, SH - 22, BGC(ST_BG));
  header(C->name, "Lösungsweg");
  int y = wrap(F_M, ST_BG, 8, 27, SW - 16, "Formel");
  y = wrap(F_S, ST_BG, 8, y, SW - 16, C->formula) + 5;
  rect(8, y - 3, SW - 16, 1, FGC(ST_LINE));
  y = wrap(F_M, ST_BG, 8, y, SW - 16, "Mit deinen Zahlen");
  if (!nsteps) wrap(F_S, ST_MUTED, 8, y, SW - 16, "Noch keine vollständigen Eingaben.");
  for (uint8_t i = 0; i < nsteps; i++) y = wrap(F_S, ST_BG, 8, y, SW - 16, steps[i]);
  keys((const char *const[]){"Zurück", 0, 0, 0, "Ende"});
  plat_flip();
  if (plat_key() == K_GRAPH) quit = true;
  else draw_form();
}
static void go(int i) {
  if (i < 0 || i >= ncells) return;
  cur = (uint8_t)i;
  fresh = true;
  if (cur >= C->npar) {
    uint8_t r = tr(cur), v = visible();
    if (r < top) top = r;
    else if (r >= top + v) top = (uint8_t)(r - v + 1);
  } else top = 0;
}
static void put(char ch) {
  char *s = cell[cur];
  bool op = !((ch >= '0' && ch <= '9') || ch == '.' || ch == '(');
  if (fresh && !op) *s = 0;                     /* Zahl tippen ersetzt, Rechenzeichen haengt an */
  fresh = false;
  size_t l = strlen(s);
  if (l < CELL - 1) { s[l] = ch; s[l + 1] = 0; }
}
static void form(void) {
  cur = top = 0;
  fresh = true;
  sure = false;
  bool dirty = false;                           /* Resultate passen noch nicht zur Eingabe */
  draw_form();
  while (!quit) {
    /* beim schnellen Tippen zuerst die Tasten zeigen, dann rechnen */
    if (dirty && !plat_pending()) { results(); dirty = false; }
    uint8_t k = plat_key(), d = digit(k), old = cur, oldtop = top;
    bool was = sure;
    sure = false;
    bool tab = cur >= C->npar;
    uint8_t w = tab ? C->nin : 1;
    char *s = cell[cur];
    size_t l = strlen(s);
    char before[CELL];
    strcpy(before, s);
    if (d < 10) put((char)('0' + d));
    else switch (k) {
      case K_YEQU: case K_MODE: return;
      case K_GRAPH: quit = true; break;
      case K_TRACE: solution(); dirty = false; continue;
      case K_WINDOW:
        if (was) { memset(cell, 0, (size_t)ncells * CELL); go(0); draw_form(); continue; }
        sure = true;
        break;
      case K_UP: go(tab && cur - C->npar < w ? C->npar - 1 : cur - w); break;
      case K_DOWN: go(cur + w); break;
      case K_LEFT: go(cur - 1); break;
      case K_RIGHT: case K_ENTER: go(cur + 1); break;
      case K_CLEAR: *s = 0; break;
      case K_DEL: if (l) s[l - 1] = 0; fresh = false; break;
      case K_DOT: put('.'); break;
      case K_ADD: put('+'); break;
      case K_SUB: put('-'); break;
      case K_CHS: if (fresh) *s = 0; put('-'); break;
      case K_MUL: put('*'); break;
      case K_DIV: put('/'); break;
      case K_POW: put('^'); break;
      case K_SQ: put('^'); put('2'); break;
      case K_LP: put('('); break;
      case K_RP: put(')'); break;
      default: break;
    }
    if (strcmp(before, s)) {
      if (cur == old) field(old);               /* Eingabe sofort zeigen */
      value(old);
      dirty = true;
    }
    if (cur != old) {
      uint8_t a = old < C->npar ? old : (uint8_t)(C->npar + tr(old)), b = cur < C->npar ? cur : (uint8_t)(C->npar + tr(cur));
      if (top != oldtop) scroll(oldtop);
      if (old < C->npar || (tr(old) >= top && tr(old) < top + visible())) { field(old); if (a != b) label(old, false); }
      field(cur);
      if (a != b) label(cur, true);
    }
    if (sure != was) clear_key();
  }
}
/* ---------- Menues ---------- */
static void entry(uint8_t i, bool on) {
  const Cat *m = &cats[cat];
  int y = 27 + i * 33;
  card(6, y, SW - 12, 30, on ? BGC(cat) : BGC(ST_FIELD), BGC(ST_BG));
  char b[2] = {(char)('1' + i), 0};
  if (!on) card(10, y + 4, 22, 22, BGC(cat), BGC(ST_FIELD));
  text(F_L, cat, 21 - textw(F_L, b) / 2, y + 6, b);
  text(F_M, on ? cat : ST_FIELD, 40, y + 1, m->c[i].name);
  text(F_S, on ? cat : ST_MUTEDW, 40, y + 15, m->c[i].desc);
  show(6, y, SW - 12, 30);
}
static void submenu(void) {
  const Cat *m = &cats[cat];
  uint8_t sel = 0;
  bool all = true;
  while (!quit) {
    if (all) {
      full = true;
      rect(0, 22, SW, SH - 22, BGC(ST_BG));
      header(m->name, "Zahl wählen oder enter");
      for (uint8_t i = 0; i < m->n; i++) entry(i, i == sel);
      keys((const char *const[]){"Zurück", 0, 0, 0, "Ende"});
      plat_flip();
      full = all = false;
    }
    uint8_t k = plat_key(), d = digit(k), old = sel;
    bool open = k == K_ENTER || k == K_RIGHT;
    if (d >= 1 && d <= m->n) { sel = d - 1; open = true; }
    if (back(k) || k == K_LEFT || k == K_CLEAR) return;
    if (k == K_GRAPH) quit = true;
    if (k == K_DOWN) sel = (uint8_t)((sel + 1) % m->n);
    if (k == K_UP) sel = (uint8_t)((sel + m->n - 1) % m->n);
    if (open) {
      C = &m->c[sel];
      cell = &pool[start[cat][sel]];
      ncells = (uint8_t)(C->npar + C->nin * C->nrow);
      form();
      all = true;
    } else if (sel != old) { entry(old, false); entry(sel, true); }
  }
}
static void tile(uint8_t i, bool on) {
  int x = i & 1 ? 163 : 7, y = 34 + (i >> 1) * 63;
  uint8_t o = on ? FGC(ST_BG) : BGC(ST_BG);
  card(x - 3, y - 3, 156, 62, o, BGC(ST_BG));
  card(x, y, 150, 56, BGC(i), o);
  char b[2] = {(char)('1' + i), 0};
  text(F_L, i, x + 8, y + 7, b);
  text(F_L, i, x + 24, y + 7, cats[i].name);
  text(F_S, i, x + 24, y + 29, cats[i].desc);
  show(x - 3, y - 3, 156, 62);
}
int main(void) {
  uint24_t n = 0;
  for (uint8_t a = 0; a < 6; a++) for (uint8_t b = 0; b < cats[a].n; b++) {
    start[a][b] = n;
    n += cats[a].c[b].npar + cats[a].c[b].nin * cats[a].c[b].nrow;
  }
  if (n > NCELL) return 1;
  ui_init();
  uint8_t sel = 0;
  bool all = true;
  while (!quit) {
    cat = sel;
    if (all) {
      full = true;
      rect(0, 0, SW, SH, BGC(ST_BG));
      rect(0, 0, SW, 26, BGC(ST_KEY));
      text(F_L, ST_KEY, 8, 4, "SCM-Rechner");
      textr(F_S, ST_KEY, SW - 8, 7, "Zahl wählen oder enter");
      for (uint8_t i = 0; i < 6; i++) tile(i, i == sel);
      keys((const char *const[]){0, 0, 0, 0, "Ende"});
      plat_flip();
      full = all = false;
    }
    uint8_t k = plat_key(), d = digit(k), old = sel;
    if (k == K_GRAPH || back(k) || k == K_CLEAR) break;
    if (k == K_DOWN) sel = (uint8_t)((sel + 2) % 6);
    if (k == K_UP) sel = (uint8_t)((sel + 4) % 6);
    if (k == K_LEFT || k == K_RIGHT) sel ^= 1;
    if (d >= 1 && d <= 6) { sel = d - 1; cat = sel; submenu(); all = true; }
    else if (k == K_ENTER) { submenu(); all = true; }
    else if (sel != old) { tile(old, false); tile(sel, true); }
  }
  plat_exit();
  return 0;
}
