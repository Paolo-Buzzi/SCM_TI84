/* Zahlen, Ausdruecke und alle Rechnungen */
#include "calc.h"
#include <math.h>
#include <stdarg.h>
#include <string.h>
#ifdef HOST
typedef uint32_t uint24_t;
#define sqrtl sqrt
#endif

num P[10], T[MAXR][MAXC], O[MAXR][4];
Res res[12];
uint8_t nres;
char steps[8][90];
uint8_t nsteps;
bool want_steps;

bool ok(num x) { return x - x == 0; }          /* weder leer (NaN) noch unendlich */
static num z(num x) { return x != x ? 0 : x; }  /* leer = 0 */

/* 1234567.891 -> 1'234'567.89 */
void fmt(num x, char *b) {
  if (!ok(x)) { strcpy(b, "–"); return; }
  bool neg = x < 0;
  if (neg) x = -x;
  if (x >= 1e15) { strcpy(b, "zu gross"); return; }
  uint8_t d = x >= 1000000 ? 0 : x >= 100 ? 2 : x >= 1 ? 3 : 4;
  uint24_t p = d == 0 ? 1 : d == 2 ? 100 : d == 3 ? 1000 : 10000;
  if (x < 1e9) x *= 1 + (num)1e-13;             /* 0.285 soll wie von Hand aufgerundet werden */
  x = x * p + (num)0.5;
  bool big = x >= 4e9;
  uint64_t n = big ? (uint64_t)x : (uint32_t)x;
  uint64_t ip = big ? n / p : (uint32_t)n / p;
  uint24_t fp = (uint24_t)((uint32_t)n - (uint32_t)ip * p);
  char t[32];
  uint8_t i = 0, dig = 0;
  while (d && fp % 10 == 0) { fp /= 10; d--; }
  if (d) { while (d--) { t[i++] = (char)('0' + fp % 10); fp /= 10; } t[i++] = '.'; }
  do {
    if (dig && dig % 3 == 0) t[i++] = '\'';
    if (big) { t[i++] = (char)('0' + (uint8_t)(ip % 10)); ip /= 10; big = ip >> 32 != 0; }
    else { uint32_t s = (uint32_t)ip; t[i++] = (char)('0' + (uint8_t)(s % 10)); ip = s / 10; }
    dig++;
  } while (ip);
  if (neg && n) *b++ = '-';
  while (i) *b++ = t[--i];
  *b = 0;
}

/* Ausdruck auswerten: + - * / ^ ( ) */
static const char *q;
static uint8_t depth;
static num sum(void);
static num atom(void) {
  if (*q == '(') {
    if (++depth > 10) return NONE;
    q++;
    num v = sum();
    if (*q == ')') q++;                         /* schliessende Klammer darf fehlen */
    return v;
  }
  /* Ziffern als Ganzzahl sammeln (schnell), erst am Schluss umwandeln */
  uint32_t m = 0, k = 1;
  num v = 0, f = 1;
  bool any = false, dot = false;
  for (;; q++) {
    if (*q == '.' && !dot) { dot = true; continue; }
    if (*q < '0' || *q > '9') break;
    if (m >= 100000000) { v = v * k + m; m = 0; k = 1; }
    m = m * 10 + (uint32_t)(*q - '0');
    k *= 10;
    if (dot) f *= 10;
    any = true;
  }
  v = v == 0 ? (num)m : v * k + m;
  return !any ? NONE : f == 1 ? v : v / f;
}
static num factor(void) {
  if (*q == '-') { q++; return -factor(); }
  num v = atom();
  if (*q == '^') {
    q++;
    num e = factor();
    long n = ok(e) && e > -100 && e < 100 ? (long)e : 0;
    if ((num)n == e) { num r = 1; for (long i = n < 0 ? -n : n; i; i--) r *= v; v = n < 0 ? 1 / r : r; }
    else v = e == (num)0.5 ? sqrtl(v) : NONE;   /* ausser ^0.5 nur ganze Hochzahlen */
  }
  return v;
}
static num prod(void) {
  num v = factor();
  for (;;) {
    if (*q == '*') { q++; v *= factor(); }
    else if (*q == '/') { q++; v /= factor(); }
    else return v;
  }
}
static num sum(void) {
  num v = prod();
  for (;;) {
    if (*q == '+') { q++; v += prod(); }
    else if (*q == '-') { q++; v -= prod(); }
    else return v;
  }
}
num eval(const char *s) {
  q = s; depth = 0;
  num v = sum();
  return *q ? NONE : v;
}

static void R(const char *l, num v) { res[nres].label = l; res[nres].txt = NULL; res[nres++].v = v; }
static void RT(const char *l, const char *t) { res[nres].label = l; res[nres].v = 0; res[nres++].txt = t; }
static const char *nr(int i) {                 /* Zeilennummer als Text */
  static char b[4][8]; static uint8_t k;
  k = (k + 1) & 3;
  strcpy(b[k], "Nr. ");
  uint8_t p = 4;
  if (i >= 9) b[k][p++] = (char)('0' + (i + 1) / 10);
  b[k][p++] = (char)('0' + (i + 1) % 10); b[k][p] = 0;
  return i < 0 ? "–" : b[k];
}
/* Rechenweg: jedes ~ wird durch die naechste Zahl ersetzt; nur wenn alle Zahlen da sind */
static void S(const char *f, int n, ...) {
  va_list a;
  if (!want_steps || nsteps >= 8) return;
  char *o = steps[nsteps], *end = o + 64;
  va_start(a, n);
  for (; *f && o < end; f++) {
    if (*f == '~') {
      num v = va_arg(a, num);
      if (!ok(v)) { va_end(a); return; }
      fmt(v, o);
      o += strlen(o);
    } else *o++ = *f;
  }
  *o = 0;
  va_end(a);
  nsteps++;
}
static uint8_t cr, cc;                          /* Tabellengroesse der aktuellen Rechnung */
static bool used(uint8_t r) { for (uint8_t c = 0; c < cc; c++) if (T[r][c] == T[r][c]) return true; return false; }
static num pct(num x) { return x > 1 ? x / 100 : x; }   /* 76 und 0.76 gelten beide als 76 % */

void run(const Calc *c) {
  nres = nsteps = 0;
  cr = c->nrow; cc = c->nin;
  for (uint8_t r = 0; r < MAXR; r++) for (uint8_t k = 0; k < 4; k++) O[r][k] = NONE;
  c->fn();
}

#define L(...) (const char *const[]){__VA_ARGS__}

/* ---------- 1 Beschaffung ---------- */
static void eoq(void) {
  num b = P[0], k = P[1], l = P[2] * P[3] / 100, y = P[4], m = z(P[5]);
  num x = sqrtl(2 * b * k / l), kx = b * k / x + (x / 2 + m) * l, ky = b * k / y + (y / 2 + m) * l;
  R("Bestellmenge", x); R("Ø Bestand", x / 2 + m);
  R("Best./Jahr", b / x); R("Best./Monat", b / x / 12);
  R("Kosten/Jahr", kx); R("Reichw. Monate", (x / 2 + m) / b * 12);
  R("Ø Best. heute", y / 2 + m); R("Kosten heute", ky);
  R("Ersparnis/J.", ky - kx);
  num d = x - y;
  RT("Neu", !ok(d) ? "–" : d < -(num)0.5 ? "öfter bestellen" : d > (num)0.5 ? "seltener best." : "ist optimal");
  S("Lagerkosten je Stück = ~ × ~% = ~", 3, P[2], P[3], l);
  S("√(2 × ~ × ~ / ~) = ~", 4, b, k, l, x);
  S("Bestellungen/Jahr = ~ / ~ = ~", 3, b, x, b / x);
  S("Ø Bestand = ~ / 2 + ~ = ~", 3, x, m, x / 2 + m);
}
static void kra(void) {
  num s = 0;
  int hi = -1, lo = -1, ri = -1;
  for (uint8_t r = 0; r < cr; r++) if (used(r)) {
    O[r][0] = (T[r][1] - T[r][0]) * (T[r][2] + T[r][3]);
    O[r][1] = 100 * T[r][3] / (T[r][2] + T[r][3]);
    s += O[r][0];
    S("Nr. ~: ~ × ~ = ~", 4, (num)(r + 1), T[r][1] - T[r][0], T[r][2] + T[r][3], O[r][0]);
    if (ok(O[r][0]) && (hi < 0 || O[r][0] > O[hi][0])) hi = r;
    if (ok(O[r][1]) && (lo < 0 || O[r][1] < O[lo][1])) lo = r;
    if (ok(O[r][1]) && (ri < 0 || O[r][1] > O[ri][1])) ri = r;
  }
  for (uint8_t r = 0; r < cr; r++) O[r][0] = 100 * O[r][0] / s;
  RT("Grösste Wirkung", nr(hi)); RT("Kleinstes Risiko", nr(lo));
  R("Summe Wirkung", s > 0 ? s : NONE); RT("Grösstes Risiko", nr(ri));
}
static void abc(void) {
  num s = 0, cum = 0;
  int top = -1;
  bool done[MAXR] = {false};
  for (uint8_t r = 0; r < cr; r++) if (used(r)) { O[r][0] = T[r][0] * T[r][1]; s += O[r][0]; }
  if (ok(s) && s > 0) for (;;) {
    int b = -1;
    for (uint8_t r = 0; r < cr; r++) if (!done[r] && ok(O[r][0]) && (b < 0 || O[r][0] > O[b][0])) b = r;
    if (b < 0) break;
    done[b] = true;
    if (top < 0) top = b;
    O[b][2] = cum < (num)79.9999 ? 0 : cum < (num)94.9999 ? 1 : 2;
    O[b][1] = 100 * O[b][0] / s;
    cum += O[b][1];
    S("Nr. ~: ~ / ~ = ~%", 4, (num)(b + 1), O[b][0], s, O[b][1]);
  }
  R("Summe", s > 0 ? s : NONE);
  RT("Grösster Hebel", nr(top));
  R("Anteil %", top < 0 ? NONE : O[top][1]);
}
static void ope(void) {
  num o = 0, t = 0;
  for (uint8_t r = 0; r < cr; r++) { t += z(T[r][0]); if (r >= 3 && r <= 6) o += z(T[r][0]); }
  R("Operativ", t > 0 ? o : NONE); R("Übrige", t > 0 ? t - o : NONE); R("Total", t > 0 ? t : NONE);
  S("~ + ~ + ~ + ~ = ~", 5, z(T[3][0]), z(T[4][0]), z(T[5][0]), z(T[6][0]), o);
}
/* ---------- 2 Prognose ---------- */
static void mit(void) {
  uint8_t n = 0, k = 0;
  num s = 0, all = 0;
  for (uint8_t r = 0; r < cr; r++) if (used(r)) n++;
  num w = ok(P[0]) && P[0] >= 1 && P[0] < n ? (num)(uint8_t)P[0] : n;
  for (uint8_t r = 0; r < cr; r++) if (used(r)) { all += T[r][0]; if (k++ >= n - (uint8_t)w) s += T[r][0]; }
  R("Prognose", n ? s / w : NONE); R("Summe", n ? s : NONE);
  R("Anzahl", n ? w : NONE); R("Ø aller Werte", n ? all / n : NONE);
  if (n) S("~ / ~ = ~", 3, s, w, s / w);
}
static void gla(void) {
  num a = P[0], f = P[1] != P[1] ? T[0][0] : P[1], s = 0, e = 0;
  uint8_t n = 0;
  while (n < cr && used(n)) {
    num y = T[n][0], g = a * y + (1 - a) * f;
    O[n][0] = f; O[n][1] = 100 * (y - f) / y;
    e += O[n][1] < 0 ? -O[n][1] : O[n][1];
    s += y;
    S("P~ = ~ × ~ + ~ × ~ = ~", 6, (num)(n + 2), a, y, 1 - a, f, g);
    f = g;
    n++;
  }
  if (n && n < cr) O[n][0] = f;
  R("Nächste Prognose", n ? f : NONE); R("für Periode", n ? n + 1 : NONE);
  R("Mittelwert Ist", n ? s / n : NONE); R("Ø |Fehler| %", n ? e / n : NONE);
}
static void feh(void) {
  num a = 0, p = 0, b = 0;
  uint8_t n = 0;
  for (uint8_t r = 0; r < cr; r++) if (used(r)) {
    num d = T[r][0] - T[r][1], e = 100 * d / T[r][0];
    O[r][0] = d; O[r][1] = e;
    S("(~ − ~) / ~ = ~%", 4, T[r][0], T[r][1], T[r][0], e);
    a += d < 0 ? -d : d; p += e < 0 ? -e : e; b += d; n++;
  }
  R("Ø |Fehler| %", n ? p / n : NONE); R("Ø |Fehler|", n ? a / n : NONE); R("Summe Fehler", n ? b : NONE);
}
static void rei_w(void) {
  num m = P[0] / 2 + z(P[1]), t = m / P[2];
  R("Ø Bestand", m); R("Monate", t * 12); R("Wochen", t * 52); R("Tage (360)", t * 360);
  S("(~ / 2 + ~) / ~ × 12 = ~", 4, P[0], z(P[1]), P[2], t * 12);
}
/* ---------- 3 Produktion ---------- */
static void net(void) {
  num b = P[0] + z(P[1]) + z(P[2]), n = b - z(P[3]) - z(P[4]);
  R("Nettobedarf", n);
  S("~ + ~ + ~ − ~ − ~ = ~", 6, P[0], z(P[1]), z(P[2]), z(P[3]), z(P[4]), n);
}
static void oee(void) {
  num a = 1, b = 1, v[3], w[3];
  bool any = false;
  for (uint8_t r = 0; r < 3; r++) {
    v[r] = pct(T[r][0]);
    if (T[r][1] == T[r][1]) { w[r] = pct(T[r][1]); any = true; } else w[r] = v[r];
    a *= v[r]; b *= w[r];
  }
  R("OEE heute", a); R("in %", 100 * a);
  R("OEE neu", any ? b : NONE); R("in %", any ? 100 * b : NONE);
  R("Differenz", any ? b - a : NONE);
  S("~ × ~ × ~ = ~", 4, v[0], v[1], v[2], a);
  if (any) S("Neu: ~ × ~ × ~ = ~", 4, w[0], w[1], w[2], b);
}
static void dlz(void) {
  num b = P[0], l = P[1], t = P[2];
  R("Durchlaufzeit", t != t ? b / l : t); R("Bestand", b != b ? l * t : b); R("Leistung", l != l ? b / t : l);
  if (t != t) S("~ / ~ = ~", 3, b, l, b / l);
  else if (b != b) S("~ × ~ = ~", 3, l, t, l * t);
  else if (l != l) S("~ / ~ = ~", 3, b, t, b / t);
}
static void kap(void) {
  num w = P[3] != P[3] ? 52 : P[3], s = P[0] / w * P[1], k = s * P[2];
  R("Kapital", k); R("in Mio.", k / 1000000); R("Stück in Arbeit", s);
  S("~ / ~ × ~ = ~ Stück", 4, P[0], w, P[1], s);
  S("~ × ~ = ~", 3, s, P[2], k);
}
static void war(void) {
  num l = P[3], m = l + P[2], t = m + P[1], e = t + P[0];
  R("Make-to-Stock", l); R("Assemble-to-O.", m); R("Make-to-Order", t); R("Engineer-to-O.", e);
  S("ATO = ~ + ~ = ~", 3, l, P[2], m);
  S("MTO = ~ + ~ = ~", 3, m, P[1], t);
  S("ETO = ~ + ~ = ~", 3, t, P[0], e);
}
static void goz(void) {
  num tot[MAXR], nx[MAXR];
  bool chg = true;
  for (uint8_t r = 0; r < cr; r++) tot[r] = z(T[r][0]);
  for (uint8_t it = 0; it <= cr && chg; it++) {
    chg = false;
    for (uint8_t r = 0; r < cr; r++) {
      nx[r] = z(T[r][0]);
      for (uint8_t c = 1; c < 7; c += 2) if (T[r][c] == T[r][c] || T[r][c + 1] == T[r][c + 1]) {
        num k = T[r][c];
        nx[r] += ok(k) && k >= 1 && k <= cr ? T[r][c + 1] * tot[(uint8_t)k - 1] : NONE;
      }
    }
    for (uint8_t r = 0; r < cr; r++) { if (ok(nx[r]) ? nx[r] != tot[r] : ok(tot[r])) chg = true; tot[r] = nx[r]; }
  }
  num s = 0;
  for (uint8_t r = 0; r < cr; r++) if (used(r)) {
    O[r][0] = chg ? NONE : tot[r];
    if (ok(O[r][0])) s += O[r][0];
    if (T[r][1] == T[r][1] && ok(O[r][0])) {
      num a[3] = {0, 0, 0};
      for (uint8_t j = 0; j < 3; j++) if (T[r][1 + 2 * j] == T[r][1 + 2 * j]) a[j] = T[r][2 + 2 * j] * tot[(uint8_t)T[r][1 + 2 * j] - 1];
      S("Teil ~: ~ + ~ + ~ + ~ = ~", 6, (num)(r + 1), z(T[r][0]), a[0], a[1], a[2], tot[r]);
    }
  }
  RT("Bedarf", chg ? "Zyklus: «in» prüfen" : s > 0 ? "steht in Spalte Total" : "–");
}
/* ---------- 4 Absatz ---------- */
static void csa(void) {
  num m = P[0] != P[0] ? 10 : P[0], s = 0, n = 0;
  for (uint8_t r = 0; r < cr; r++) if (used(r)) { num k = T[r][1] != T[r][1] ? 1 : T[r][1]; s += T[r][0] * k; n += k; }
  R("CSAT %", 100 * s / (n * m)); R("Ø Score", s / n);
  R("Summe Scores", n > 0 ? s : NONE); R("Antworten", n > 0 ? n : NONE);
  if (n > 0) S("~ / (~ × ~) × 100 = ~%", 4, s, n, m, 100 * s / (n * m));
}
static void ces(void) {
  num s = 0, n = 0;
  for (uint8_t r = 0; r < cr; r++) { s += (r + 1) * z(T[r][0]); n += z(T[r][0]); }
  R("CES", s / n); R("Antworten", n > 0 ? n : NONE);
  if (n > 0) S("~ / ~ = ~", 3, s, n, s / n);
}
static void nps(void) {
  num a = z(P[0]), b = z(P[1]), c = z(P[2]), n = a + b + c;
  R("NPS", 100 * (a - c) / n); R("Antworten", n > 0 ? n : NONE);
  R("Promotoren %", 100 * a / n); R("Detraktoren %", 100 * c / n);
  if (n > 0) S("(~ − ~) / ~ × 100 = ~", 4, a, c, n, 100 * (a - c) / n);
}
static void per(void) {
  num p = 1;
  uint8_t n = 0;
  for (uint8_t r = 0; r < cr; r++) if (used(r)) { num o = p; p *= pct(T[r][0]); S("~ × ~ = ~", 3, o, pct(T[r][0]), p); n++; }
  R("Perfekt %", n ? 100 * p : NONE); R("Fehlerhaft %", n ? 100 - 100 * p : NONE);
}
/* ---------- 5 Vorteile und CO2 ---------- */
static void sco(void) {
  num a = T[0][0] * T[0][1], b = T[1][0] * T[1][1], s = a + b, v = 100 * (s - P[0]) / s;
  O[0][0] = a; O[1][0] = b;
  R("Vorteil %", v); R("Getrennt total", s); R("Ersparnis", s - P[0]);
  S("Getrennt: ~ + ~ = ~", 3, a, b, s);
  S("(~ − ~) / ~ = ~%", 4, s, P[0], s, v);
}
static void sca(void) {
  num k[2];
  for (uint8_t c = 0; c < 2; c++) k[c] = z(T[1][c]) / T[0][c] + z(T[2][c]);
  R("Stückkosten A", k[0]); R("Stückkosten B", k[1]);
  R("Vorteil B %", 100 * (k[0] - k[1]) / k[0]); R("je Stück", k[0] - k[1]);
  S("A: ~ / ~ + ~ = ~", 4, z(T[1][0]), T[0][0], z(T[2][0]), k[0]);
  S("B: ~ / ~ + ~ = ~", 4, z(T[1][1]), T[0][1], z(T[2][1]), k[1]);
  S("(~ − ~) / ~ = ~%", 4, k[0], k[1], k[0], 100 * (k[0] - k[1]) / k[0]);
}
static void den(void) {
  num g[2];
  for (uint8_t c = 0; c < 2; c++) {
    num n = T[0][c] + z(T[1][c]);
    g[c] = P[0] * n - z(T[2][c]);
    S(c ? "Stadt: ~ × ~ − ~ = ~" : "Land: ~ × ~ − ~ = ~", 4, P[0], n, z(T[2][c]), g[c]);
  }
  R("Gewinn Land", g[0]); R("Gewinn Stadt", g[1]); R("Vorteil Stadt", g[1] - g[0]);
  S("~ − ~ = ~", 3, g[1], g[0], g[1] - g[0]);
}
static void co2(void) {
  num s = 0;
  uint8_t n = 0;
  for (uint8_t r = 0; r < cr; r++) if (used(r)) {
    O[r][0] = T[r][0] * T[r][1]; s += O[r][0]; n++;
    S("~ × ~ = ~", 3, T[r][0], T[r][1], O[r][0]);
  }
  R("Total kg CO2e", n ? s : NONE); R("in Tonnen", n ? s / 1000 : NONE);
}
static void rei(void) {
  num d = P[1] - P[0];
  R("REI", ok(d) ? (d < 0 ? 1 : 0) : NONE); RT("Element", !ok(d) ? "–" : d < 0 ? "kritisch" : "nicht kritisch");
}
/* ---------- 6 Kennzahlen ---------- */
static void roi(void) {
  num g = P[2] != P[2] ? P[0] * P[1] / 100 : P[2], v = z(P[3]) + z(P[4]) + z(P[5]);
  num w = v - z(P[3]) * P[6] / 100, a = 100 * g / v, b = 100 * g / w;
  R("ROI %", a); R("ROI neu %", b);
  R("Diff. Punkte", b - a); R("Kapitalumschlag", P[0] / v);
  R("Gewinn", g); R("Umsatzrend. %", 100 * g / P[0]);
  R("Vermögen", v > 0 ? v : NONE); R("Verm. neu", w);
  S("ROI = ~ / ~ = ~%", 3, g, v, a);
  S("Vermögen neu = ~ − ~ × ~% = ~", 4, v, z(P[3]), P[6], w);
  S("ROI neu = ~ / ~ = ~%", 3, g, w, b);
  S("~ − ~ = ~ Punkte", 3, b, a, b - a);
}
static void bes(num a, num b) {
  R("Total A", a); R("Total B", b);
  num d = a - b;
  RT("Besser", !ok(d) ? "–" : d < 0 ? "Angebot A" : d > 0 ? "Angebot B" : "gleich"); R("Differenz", d < 0 ? -d : d);
}
static void tco(void) {
  num t[2];
  for (uint8_t c = 0; c < 2; c++) {
    num e = z(T[0][c]) + z(T[6][c]) + z(T[7][c]), j = 0;
    bool any = false;
    for (uint8_t r = 0; r < cr; r++) if (T[r][c] == T[r][c]) any = true;
    for (uint8_t r = 1; r < 6; r++) j += z(T[r][c]);
    t[c] = any ? e + P[0] * j - z(T[8][c]) : NONE;
    S(c ? "B: ~ + ~ × ~ − ~ = ~" : "A: ~ + ~ × ~ − ~ = ~", 5, e, P[0], j, z(T[8][c]), t[c]);
  }
  bes(t[0], t[1]);
}
static void tlc(void) {
  num t[2];
  for (uint8_t c = 0; c < 2; c++) {
    num p = T[0][c], g = z(T[1][c]), w = p + g * z(T[2][c]) + g * z(T[3][c]), s = p * z(T[7][c]) / 100;
    num x = w * (1 + z(T[5][c]) / 100);
    t[c] = x + z(T[4][c]) + z(T[6][c]) + s;
    S(c ? "B: Zollwert ~ × ~ = ~" : "A: Zollwert ~ × ~ = ~", 3, w, 1 + z(T[5][c]) / 100, x);
    S("+ ~ + ~ + ~ = ~", 4, z(T[4][c]), z(T[6][c]), s, t[c]);
  }
  bes(t[0], t[1]);
}
static void wc(void) {
  num a = z(P[0]) + z(P[1]) + z(P[2]), b = z(P[3]) + z(P[4]);
  if (a == 0 || b == 0) a = b = NONE;
  R("Working Cap. %", 100 * a / b); R("absolut", a - b); R("Umlaufverm.", a); R("Kurzfr. Verb.", b);
  S("~ / ~ × 100 = ~%", 3, a, b, 100 * a / b);
}
static void c2c(void) {
  num x = P[0] + P[1] - P[2];
  R("Cash-to-Cash", x);
  S("~ + ~ − ~ = ~ Tage", 4, P[0], P[1], P[2], x);
}

static const Calc beschaffung[] = {
  {"Optimale Bestellmenge", "EOQ, Bestellungen, Bestand, Kosten", L("Jahresbedarf", "Kosten je Bestellung", "Preis je Stück", "Lagersatz %", "Bestellmenge heute (opt.)", "Mindestbestand (opt.)"), 6, 0, 0, 0, 0, 0, 5,
   "√(2 × Jahresbedarf × Bestellkosten / (Preis × Lagersatz))\nTeurere Lieferungen: grössere Menge, seltener bestellen.", eoq},
  {"Kraljic", "Wirkung und Versorgungsrisiko", 0, 0, L("Einkauf", "Verkauf", "VRL", "n-VRL", "Wirk.%", "Risiko%"), 4, 2, 0, 8, 2,
   "Wirkung = (Verkauf − Einkauf) × (VRL + n-VRL), Anteil an der Summe\nRisiko = n-VRL / (VRL + n-VRL)", kra},
  {"ABC-Analyse", "Wertanteil und Klasse je Artikel", 0, 0, L("Menge", "Preis", "Wert", "Anteil %", "Klasse"), 2, 3, 0, 12, 2,
   "Anteil = Menge × Preis / Summe aller\nKlassen nach kumuliertem Wert: A bis 80 %, B bis 95 %, C Rest", abc},
  {"Operative Kosten", "Beschaffungskosten aufteilen", 0, 0, L("Aufwand"), 1, 0, L("Bedarfsspezifikation", "Lieferantenauswahl", "Vertragsabschluss", "Bestellauslösung (op.)", "Bestellüberwachung (op.)", "Abwicklung (op.)", "Lief.-Evaluation (op.)", "Weiteres"), 8, 2,
   "Operativ = Bestellauslösung + Überwachung + Abwicklung + Lieferantenevaluation", ope},
};
static const Calc prognose[] = {
  {"Mittelwert", "Einfach und gleitend", L("Nur letzte n Werte (leer = alle)"), 1, L("Wert (älteste zuerst)"), 1, 0, 0, 12, 2,
   "Summe der betrachteten Werte / Anzahl", mit},
  {"Exponentielle Glättung", "Prognose Schritt für Schritt", L("Alpha", "Prognose 1 (leer = Ist 1)"), 2, L("Ist", "Prognose", "Fehler %"), 1, 2, 0, 12, 2,
   "Prognose neu = α × Ist + (1 − α) × alte Prognose", gla},
  {"Prognosefehler", "Fehler je Periode und im Mittel", 0, 0, L("Ist", "Prognose", "Fehler", "Fehler %"), 2, 2, 0, 12, 2,
   "Fehler % = (Ist − Prognose) / Ist × 100", feh},
  {"Lagerreichweite", "Bestand in Monaten, Wochen, Tagen", L("Bestellmenge", "Mindestbestand (opt.)", "Jahresbedarf"), 3, 0, 0, 0, 0, 0, 2,
   "(Bestellmenge / 2 + Mindestbestand) / Jahresbedarf × 12", rei_w},
};
static const Calc produktion[] = {
  {"Nettobedarf", "Brutto minus Lager und offene Best.", L("Bruttobedarf", "Zusatzbedarf", "Reservierungen", "Lagerbestand", "Offene Bestellungen"), 5, 0, 0, 0, 0, 0, 1,
   "Brutto + Zusatz + Reservierungen − Lager − offene Bestellungen", net},
  {"OEE", "Anlageneffektivität, heute und neu", 0, 0, L("Heute", "Neu (opt.)"), 2, 0, L("Nutzung", "Effizienz", "Qualität"), 3, 3,
   "Nutzung × Effizienz × Qualität\n0.76 und 76 gelten beide als 76 %. Leeres Feld in «Neu» = wie heute.", oee},
  {"Durchlaufzeit", "Little: Gesuchtes leer lassen", L("Bestand", "Leistung", "Durchlaufzeit"), 3, 0, 0, 0, 0, 0, 2,
   "Durchlaufzeit = Bestand / Leistung", dlz},
  {"Gebundenes Kapital", "Wert der Ware in Arbeit", L("Stück pro Jahr", "Durchlaufzeit in Wochen", "Wert je Stück", "Wochen pro Jahr (leer = 52)"), 4, 0, 0, 0, 0, 0, 2,
   "Stück pro Jahr / 52 × Durchlaufzeit in Wochen × Wert", kap},
  {"Wartezeit", "MTS, ATO, MTO und ETO", L("Entwicklung", "Teilefertigung", "Montage", "Lieferung"), 4, 0, 0, 0, 0, 0, 2,
   "Alle Schritte ab dem Entkopplungspunkt addieren", war},
  {"Gozintograph", "Gesamtbedarf aller Teile", 0, 0, L("Direkt", "in", "Mg", "in", "Mg", "in", "Mg", "Total"), 7, 1, 0, 9, 1,
   "Total = Direktbedarf + Σ Menge × Total des übergeordneten Teils\nBeispiel: Teil 4 steckt 3-mal in Teil 1. Zeile 4: in = 1, Mg = 3", goz},
};
static const Calc absatz[] = {
  {"CSAT", "Kundenzufriedenheit in %", L("Maximaler Score (leer = 10)"), 1, L("Score", "Anzahl (leer = 1)"), 2, 0, 0, 20, 2,
   "Summe der Scores / (Anzahl × Maximum) × 100", csa},
  {"CES", "Customer Effort Score", 0, 0, L("Anzahl Antworten"), 1, 0, L("Score 1", "Score 2", "Score 3", "Score 4", "Score 5", "Score 6", "Score 7", "Score 8", "Score 9", "Score 10"), 10, 1,
   "Σ (Score × Anzahl) / Σ Anzahl", ces},
  {"NPS", "Net Promoter Score", L("Anzahl Score 9 bis 10", "Anzahl Score 7 bis 8", "Anzahl Score 0 bis 6"), 3, 0, 0, 0, 0, 0, 2,
   "% Promotoren (9, 10) − % Detraktoren (0 bis 6)", nps},
  {"Perfekte Bestellung", "Quoten multiplizieren", 0, 0, L("Quote (98 oder 0.98)"), 1, 0, 0, 10, 1,
   "Alle Quoten miteinander multiplizieren", per},
};
static const Calc vorteile[] = {
  {"Verbundvorteil (Scope)", "Gemeinsam statt getrennt", L("Kosten gemeinsam total"), 1, L("Menge", "Stückkosten", "Kosten"), 2, 1, L("Produkt 1", "Produkt 2"), 2, 2,
   "(K1 + K2 − K gemeinsam) / (K1 + K2) × 100", sco},
  {"Skaleneffekt (Scale)", "Stückkosten bei zwei Mengen", 0, 0, L("Menge A", "Menge B"), 2, 0, L("Produktion", "Fixkosten", "Variabel je Stück"), 3, 2,
   "Stückkosten = Fixkosten / Menge + variable Stückkosten\nVorteil = (A − B) / A × 100", sca},
  {"Dichtevorteil (Density)", "Stadt gegenüber Land", L("Umsatz je Stopp"), 1, L("Land", "Stadt"), 2, 0, L("Zustellungen", "Abholungen", "Fahrzeugkosten"), 3, 2,
   "Umsatz je Stopp × Stopps − Fahrzeugkosten, dann Stadt − Land", den},
  {"CO2-Fussabdruck", "Menge mal Emissionsfaktor", 0, 0, L("Menge", "CO2e/Einheit", "kg CO2e"), 2, 1, 0, 10, 1,
   "Σ Menge × CO2e je Einheit", co2},
  {"Risiko (REI)", "TTS und TTR vergleichen", L("TTR des Vorgängers", "TTS des Elements"), 2, 0, 0, 0, 0, 0, 1,
   "REI = 1, wenn die TTS kleiner ist als die TTR des Vorgängers, sonst 0", rei},
};
static const Calc kennzahlen[] = {
  {"ROI", "Du Pont, auch bei tieferen Beständen", L("Umsatz", "Umsatzrendite %", "oder Gewinn", "Bestände", "Sonst. Umlaufvermögen", "Anlagevermögen", "Bestände senken um % (opt.)"), 7, 0, 0, 0, 0, 0, 4,
   "Gewinn / Vermögen × 100\nGewinn = Umsatzrendite × Umsatz\nNur das Gesamtvermögen bekannt? Bei Anlagevermögen eingeben.", roi},
  {"TCO", "Gesamtkosten, zwei Angebote", L("Einsatzdauer in Jahren"), 1, L("Angebot A", "Angebot B"), 2, 0, L("Anschaffung 1×", "Betrieb /Jahr", "Energie /Jahr", "Wartung /Jahr", "Ausfälle /Jahr", "Weitere /Jahr", "Diverse 1×", "Entsorgung 1×", "Erlöse 1×"), 9, 2,
   "Einmalkosten + Jahre × jährliche Kosten − Erlöse", tco},
  {"Total Landed Cost", "Einstandskosten, zwei Angebote", 0, 0, L("Angebot A", "Angebot B"), 2, 0, L("Rechnungspreis", "Gewicht kg", "Fracht je kg", "Zoll je kg", "Verzollung", "Einfuhrsteuer %", "Zustellung", "Schäden %"), 8, 2,
   "(Preis + Fracht + Zoll) × (1 + Steuer) + Verzollung + Zustellung + Preis × Schäden", tlc},
  {"Working Capital", "In % und absolut", L("Kasse", "Forderungen", "Bestände", "Verbindlichkeiten", "Kurzfristige Kredite"), 5, 0, 0, 0, 0, 0, 2,
   "Umlaufvermögen / kurzfristige Verbindlichkeiten × 100", wc},
  {"Cash-to-Cash", "Geldumschlag in Tagen", L("DOH (Lager)", "DSO (Debitoren)", "DPO (Kreditoren)"), 3, 0, 0, 0, 0, 0, 1,
   "DOH + DSO − DPO", c2c},
};
#define C(a) a, sizeof a / sizeof *a
const Cat cats[6] = {
  {"Beschaffung", "Bestellmenge, ABC", C(beschaffung)}, {"Prognose", "Mittelwert, Glättung", C(prognose)},
  {"Produktion", "OEE, Bedarf, Kapital", C(produktion)}, {"Absatz", "CSAT, CES, NPS", C(absatz)},
  {"Vorteile + CO2", "Scope, Scale, REI", C(vorteile)}, {"Kennzahlen", "ROI, TCO, TLC", C(kennzahlen)},
};
