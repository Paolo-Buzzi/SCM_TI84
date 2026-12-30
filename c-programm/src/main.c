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
static void keys(const char *const k[5]) {
  rect(0, SH - 15, SW, 15, BGC(ST_KEY));
  for (uint8_t i = 0; i < 5; i++) {
    if (i) rect(i * 64, SH - 13, 1, 11, FGC(ST_MUTED));
    if (k[i]) text(F_S, ST_KEY, i * 64 + (64 - textw(F_S, k[i])) / 2, SH - 14, k[i]);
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
static void compute(void) {
  uint8_t i = 0;
  for (uint8_t p = 0; p < 10; p++) P[p] = NONE;
  for (uint8_t p = 0; p < C->npar; p++, i++) if (cell[i][0]) P[p] = eval(cell[i]);
  for (uint8_t r = 0; r < MAXR; r++) for (uint8_t c = 0; c < MAXC; c++)
    T[r][c] = r < C->nrow && c < C->nin && cell[i + r * C->nin + c][0] ? eval(cell[i + r * C->nin + c]) : NONE;
  run(C);
}
static bool plain(const char *s) { for (; *s; s++) if (!((*s >= '0' && *s <= '9') || *s == '.')) return false; return true; }

static void field(uint8_t i, int x, int y, int w, num v) {
  const char *s = cell[i];
  char b[32];
  bool act = i == cur;
  uint8_t st = act ? ST_ACTIVE : ST_FIELD;
  rect(x, y, w, 14, act ? BGC(cat) : FGC(ST_LINE));
  rect(x + 1, y + 1, w - 2, 12, BGC(st));
  if (!act && *s) {
    if (!ok(v)) st = ST_ERR;
    else if (!plain(s)) { fmt(v, b); s = b; }
  }
  while (*s && textw(F_S, s) > w - 6) s++;
  textr(F_S, st, x + w - 4, y, s);
  if (act) rect(x + w - 3, y + 2, 1, 10, FGC(cat));
}
static void draw_form(void) {
  if (plat_pending()) return;                   /* beim schnellen Tippen zuerst alle Tasten */
  char b[40];
  compute();
  rect(0, 22, SW, SH - 22, BGC(ST_BG));
  header(C->name, cats[cat].name);
  int y = 25;
  uint8_t i = 0;
  for (; i < C->npar; i++, y += 16) {
    text(F_S, i == cur ? ST_BG : ST_MUTED, 8, y, C->par[i]);
    field(i, 204, y, 110, P[i]);
  }
  if (C->nin) {
    uint8_t n = visible(), k = C->nin + C->nout;
    int lw = C->row ? 0 : 18;
    if (C->row) for (uint8_t r = 0; r < C->nrow; r++) { int w = textw(F_S, C->row[r]) + 8; if (w > lw) lw = w; }
    int right = n < C->nrow ? SW - 8 : SW - 4, cw = (right - 6 - lw) / k;
    if (cw > 110) cw = 110;
    int x0 = right - cw * k;
    for (uint8_t c = 0; c < k; c++) textr(F_S, ST_MUTED, x0 + (c + 1) * cw - 4, y - 1, C->col[c]);
    y += 13;
    for (uint8_t j = 0; j < n; j++, y += 15) {
      uint8_t r = top + j;
      bool here = cur >= C->npar && tr(cur) == r;
      uint8_t st = here ? ST_BG : ST_MUTED;
      if (C->row) text(F_S, st, 8, y, C->row[r]);
      else { fmt(r + 1, b); textr(F_S, st, x0 - 4, y, b); }
      for (uint8_t c = 0; c < C->nin; c++) field((uint8_t)(C->npar + r * C->nin + c), x0 + c * cw, y, cw - 1, T[r][c]);
      for (uint8_t c = 0; c < C->nout; c++) if (ok(O[r][c])) {
        const char *h = C->col[C->nin + c];
        if (h[0] == 'K' && h[1] == 'l') { b[0] = (char)('A' + (int)O[r][c]); b[1] = 0; }
        else fmt(O[r][c], b);
        /* zu breit: Nachkommastellen weglassen */
        while (textw(F_S, b) > cw - 2 && strchr(b, '.')) { size_t l = strlen(b); b[l - 1] = 0; if (b[l - 2] == '.') b[l - 2] = 0; }
        if (textw(F_S, b) > cw - 2) { char *o = b; for (char *a = b; *a; a++) if (*a != '\'') *o++ = *a; *o = 0; }
        textr(F_S, ST_BG, x0 + (C->nin + c + 1) * cw - 4, y, b);
      }
    }
    if (n < C->nrow) {
      int h = n * 15, y0 = y - h;
      rect(SW - 5, y0, 3, h, FGC(ST_LINE));
      rect(SW - 5, y0 + h * top / C->nrow, 3, h * n / C->nrow, BGC(cat));
    }
  }
  y = SH - 15 - C->nres * 16 - 2;
  rect(0, y, SW, C->nres * 16 + 2, BGC(ST_RES));
  rect(0, y, SW, 2, BGC(cat));
  y += 2;
  for (uint8_t r = 0; r < nres; r++) {
    int x = r & 1 ? 163 : 0, yy = y + (r >> 1) * 16;
    text(F_S, ST_RESM, x + 6, yy + 1, res[r].label);
    if (res[r].txt) strcpy(b, res[r].txt); else fmt(res[r].v, b);
    bool one = nres == 1;
    int xr = one ? SW - 8 : x + 151, xl = x + 10 + textw(F_S, res[r].label);
    uint8_t f = xr - textw(F_M, b) < xl ? F_S : F_M;      /* lange Zahl: kleinere Schrift */
    int w = textw(f, b);
    if (xr - w < xl) rect(xr - w - 3, yy, w + 3, 15, BGC(ST_RES));   /* Zahl hat Vorrang vor dem Text */
    textr(f, ST_RES, xr, f == F_S ? yy + 1 : yy, b);
  }
  keys((const char *const[]){"Zurück", sure ? "Sicher?" : "Leeren", "", "Lösung", "Ende"});
  plat_flip();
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
  uint8_t k = plat_key();
  if (k == K_GRAPH) quit = true;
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
  while (!quit) {
    draw_form();
    uint8_t k = plat_key(), d = digit(k);
    bool was = sure;
    sure = false;
    bool tab = cur >= C->npar;
    uint8_t w = tab ? C->nin : 1;
    char *s = cell[cur];
    size_t l = strlen(s);
    if (d < 10) put((char)('0' + d));
    else switch (k) {
      case K_YEQU: case K_MODE: return;
      case K_GRAPH: quit = true; break;
      case K_TRACE: solution(); break;
      case K_WINDOW:
        if (was) { memset(cell, 0, (size_t)ncells * CELL); go(0); } else sure = true;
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
  }
}
/* ---------- Menues ---------- */
static void submenu(void) {
  const Cat *m = &cats[cat];
  uint8_t sel = 0;
  while (!quit) {
    rect(0, 22, SW, SH - 22, BGC(ST_BG));
    header(m->name, "Zahl wählen oder enter");
    for (uint8_t i = 0; i < m->n; i++) {
      int y = 27 + i * 33;
      bool on = i == sel;
      card(6, y, SW - 12, 30, on ? BGC(cat) : BGC(ST_FIELD), BGC(ST_BG));
      char b[2] = {(char)('1' + i), 0};
      if (!on) card(10, y + 4, 22, 22, BGC(cat), BGC(ST_FIELD));
      text(F_L, cat, 21 - textw(F_L, b) / 2, y + 6, b);
      text(F_M, on ? cat : ST_FIELD, 40, y + 1, m->c[i].name);
      text(F_S, on ? cat : ST_MUTEDW, 40, y + 15, m->c[i].desc);
    }
    keys((const char *const[]){"Zurück", 0, 0, 0, "Ende"});
    plat_flip();
    uint8_t k = plat_key(), d = digit(k);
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
    }
  }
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
  while (!quit) {
    cat = sel;
    rect(0, 0, SW, SH, BGC(ST_BG));
    rect(0, 0, SW, 26, BGC(ST_KEY));
    text(F_L, ST_KEY, 8, 4, "SCM-Rechner");
    textr(F_S, ST_KEY, SW - 8, 7, "Zahl wählen oder enter");
    for (uint8_t i = 0; i < 6; i++) {
      int x = i & 1 ? 163 : 7, y = 34 + (i >> 1) * 63;
      if (i == sel) card(x - 3, y - 3, 156, 62, FGC(ST_BG), BGC(ST_BG));
      card(x, y, 150, 56, BGC(i), i == sel ? FGC(ST_BG) : BGC(ST_BG));
      char b[2] = {(char)('1' + i), 0};
      text(F_L, i, x + 8, y + 7, b);
      text(F_L, i, x + 24, y + 7, cats[i].name);
      text(F_S, i, x + 24, y + 29, cats[i].desc);
    }
    keys((const char *const[]){0, 0, 0, 0, "Ende"});
    plat_flip();
    uint8_t k = plat_key(), d = digit(k);
    if (k == K_GRAPH || back(k) || k == K_CLEAR) break;
    if (k == K_DOWN) sel = (uint8_t)((sel + 2) % 6);
    if (k == K_UP) sel = (uint8_t)((sel + 4) % 6);
    if (k == K_LEFT || k == K_RIGHT) sel ^= 1;
    if (d >= 1 && d <= 6) { sel = d - 1; cat = sel; submenu(); }
    else if (k == K_ENTER) submenu();
  }
  plat_exit();
  return 0;
}
