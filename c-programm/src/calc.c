/* Zahlen, Ausdruecke und alle Rechnungen */
#include "calc.h"
#include <string.h>
#ifdef HOST
typedef uint32_t uint24_t;
#endif

num P[10], T[MAXR][MAXC], O[MAXR][4];
Res res[12];
uint8_t nres;
char steps[8][90];
uint8_t nsteps;
bool want_steps;

/* Direkt an den Bits pruefen, Gleitkomma ist auf dem Rechner langsam */
static bool special(const num *x) {            /* leer (NaN) oder unendlich */
  const uint8_t *b = (const uint8_t *)x;
  return (b[7] & 0x7F) == 0x7F && b[6] >= 0xF0;
}
static bool empty(const num *x) { return special(x) && *x != *x; }
bool ok(num x) { return !special(&x); }
static num z(num x) { return empty(&x) ? 0 : x; }  /* leer = 0 */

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
  /* in zwei 32-Bit-Haelften zerlegen, 64-Bit-Division waere gross und langsam */
  uint32_t hi = (uint32_t)(x / 1000000000), lo = (uint32_t)(x - (num)hi * 1000000000);
  bool n = hi || lo;
  char t[32];
  uint8_t i = 0, k = 0, dig = 0;
  bool seen = false;
  do {
    char c = (char)('0' + (uint8_t)(lo % 10));
    lo /= 10;
    if (++k == 9) { lo = hi; hi = 0; }
    if (k <= d) {                               /* Nachkommastellen ohne Nullen am Ende */
      if (c != '0' || seen) { t[i++] = c; seen = true; }
      if (k == d && seen) t[i++] = '.';
    } else {
      if (dig && dig % 3 == 0) t[i++] = '\'';
      t[i++] = c; dig++;
    }
  } while (lo || hi || k <= d);
  if (neg && n) *b++ = '-';
  while (i) *b++ = t[--i];
  *b = 0;
}

/* Wurzel nach Heron, kleiner als die Fassung aus der C-Bibliothek */
static num root(num a) {
  if (!(a > 0) || !ok(a)) return a == 0 ? 0 : NONE;
  num x = a > 1 ? a : 1, y;
  while ((y = (x + a / x) / 2) < x) x = y;
  return x;
}

/* Ausdruck auswerten: + - * / ^ ( )
   Die Rechnungen selbst sind aus Platzgruenden auch solche Texte. Darin gilt zusaetzlich:
   a..j  Einzelfeld 1 bis 10        A..Z  Zwischenwert, X=... weist zu, ; trennt
   !k    Spalte k der Zeile ro      &rk   Tabelle Zeile r, Spalte k
   ?x    leer = 0                   $x    Wurzel        %x  76 und 0.76 = 76 %
   x@y   x nur, wenn y > 0, sonst leer */
static const char *q;
static uint8_t depth;
static num v_[26];
static uint8_t ro;
#define V(c) v_[(c) - 'A']
static num pct(num x) { return x > 1 ? x / 100 : x; }
static num sum(void);
static num atom(void) {
  char c = *q;
  if (c >= 'a' && c <= 'j') { q++; return P[c - 'a']; }
  if (c >= 'A' && c <= 'Z') { q++; return V(c); }
  if (c == '!') { q += 2; return T[ro][q[-1] - '0']; }
  if (c == '&') { q += 3; return T[q[-2] - '0'][q[-1] - '0']; }
  if (c == '?') { q++; return z(atom()); }
  if (c == '$') { q++; return root(atom()); }
  if (c == '%') { q++; return pct(atom()); }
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
    else v = e == (num)0.5 ? root(v) : NONE;   /* ausser ^0.5 nur ganze Hochzahlen */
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
    else if (*q == '@') { q++; return sum() > 0 ? v : NONE; }
    else return v;
  }
}
num eval(const char *s) {
  q = s; depth = 0;
  num v = sum();
  return *q ? NONE : v;
}

static num X(const char *s) {
  num r;
  q = s; depth = 0;
  for (;; q++) {
    char c = *q;
    if (c >= 'A' && c <= 'Z' && q[1] == '=') { q += 2; r = sum(); V(c) = r; }
    else r = sum();
    if (*q != ';') return r;
  }
}
/* Resultate: "Text:Ausdruck;Text:Ausdruck" */
static void R(const char *s) {
  for (;; s++) {
    Res *e = &res[nres++];
    char *l = e->label;
    while (*s != ':') *l++ = *s++;
    *l = 0;
    q = s + 1; depth = 0;
    e->txt = NULL;
    e->v = sum();
    s = q;
    if (*s != ';') return;
  }
}
static void RT(const char *l, const char *t) { Res *e = &res[nres++]; strcpy(e->label, l); e->v = 0; e->txt = t; }
static const char *buch(int i) {               /* Artikel a, b, c */
  static char b[4][2]; static uint8_t k;
  k = (k + 1) & 3;
  b[k][0] = (char)('a' + i);
  return i < 0 ? "–" : b[k];
}
static const char *nr(int i) {                 /* Zeilennummer als Text */
  static char b[4][8]; static uint8_t k;
  k = (k + 1) & 3;
  strcpy(b[k], "Nr. ");
  uint8_t p = 4;
  if (i >= 9) b[k][p++] = (char)('0' + (i + 1) / 10);
  b[k][p++] = (char)('0' + (i + 1) % 10); b[k][p] = 0;
  return i < 0 ? "–" : b[k];
}
/* Rechenweg: jedes ~ wird durch den naechsten Ausdruck ersetzt; nur wenn alle Zahlen da sind */
static void S(const char *f, const char *x) {
  if (!want_steps || nsteps >= 8) return;
  char *o = steps[nsteps], *end = o + 64;
  q = x; depth = 0;
  for (; *f && o < end; f++) {
    if (*f == '~') {
      num v = sum();
      if (*q == ',') q++;
      if (!ok(v)) return;
      fmt(v, o);
      o += strlen(o);
    } else *o++ = *f;
  }
  *o = 0;
  nsteps++;
}
static uint8_t cr, cc;                          /* Tabellengroesse der aktuellen Rechnung */
static bool used(uint8_t r) { for (uint8_t c = 0; c < cc; c++) if (!empty(&T[r][c])) return true; return false; }
/* naechste benutzte Zeile: setzt ro und N = Zeilennummer */
static bool next(int8_t *r) {
  while (++*r < cr) if (used((uint8_t)*r)) { ro = (uint8_t)*r; V('N') = ro + 1; return true; }
  return false;
}
#define ROWS for (int8_t r_ = -1; next(&r_);)
static void best(int *i, uint8_t k, bool low) {
  num a = O[ro][k];
  if (ok(a) && (*i < 0 || (low ? a < O[*i][k] : a > O[*i][k]))) *i = ro;
}

void run(const Calc *c) {
  nres = nsteps = 0;
  cr = c->nrow; cc = c->nin;
  for (uint8_t r = 0; r < MAXR; r++) for (uint8_t k = 0; k < 4; k++) O[r][k] = NONE;
  c->fn();
}

#define L(...) (const char *const[]){__VA_ARGS__}

/* ---------- 1 Beschaffung ---------- */
static void eoq(void) {
  num d = X("L=c*d/100;M=?f;X=$(2*a*b/L);K=a*b/X+(X/2+M)*L;Y=a*b/e+(e/2+M)*L;X-e");
  bool gut = d > -(num)0.5 && d < (num)0.5;
  R("Opt. Menge:X"); RT("Heute optimal", !ok(d) ? "–" : gut ? "Ja" : "Nein");
  R("Liefer./Monat:a/X/12;Liefer./Jahr:a/X;Ø Best. heute:e/2+M;Ø Best. optimal:X/2+M;"
    "Kosten heute:Y;Kosten optimal:K");
  RT("Höhere Fracht", ok(X("X")) ? "seltener" : "–");
  RT("Neu", !ok(d) ? "–" : gut ? "gleich" : d < 0 ? "öfter bestellen" : "seltener best.");
  S("Lagerkosten je Stück = ~ × ~% = ~", "c,d,L");
  S("√(2 × ~ × ~ / ~) = ~", "a,b,L,X");
  S("Lieferungen/Jahr = ~ / ~ = ~", "a,X,a/X");
  S("Ø Bestand heute = ~ / 2 + ~ = ~", "e,M,e/2+M");
  S("Ø Bestand optimal = ~ / 2 + ~ = ~", "X,M,X/2+M");
}
static void kra(void) {
  int hi = -1, lo = -1, ri = -1;
  X("S=0");
  ROWS {
    O[ro][0] = X("M=!1-!0;Q=!2+!3;G=M*Q;S=S+G;G");
    O[ro][1] = X("!3/Q");
    best(&hi, 0, false); best(&lo, 1, true); best(&ri, 1, false);
  }
  ROWS {
    char f[] = "a: ~ × ~ = ~ / ~% / ~% / ~%";     /* Wirkung, Risiko, Sicherheit */
    f[0] = (char)('a' + ro);
    V('G') = O[ro][0];
    O[ro][0] = X("G/S");
    S(f, "!1-!0,!2+!3,G,100*G/S,100*!3/(!2+!3),100*!2/(!2+!3)");
  }
  RT("Grösster Einfluss", buch(hi)); RT("Kleinstes Risiko", buch(lo));
  RT("Grösstes Risiko", buch(ri));
  R("Summe:S@S;Sicherheit a:&02/(&02+&03);Sicherheit b:&12/(&12+&13);Sicherheit c:&22/(&22+&23);Sicherheit d:&32/(&32+&33)");
}
static void abc(void) {
  int top = -1;
  bool done[MAXR] = {false};
  X("S=0;C=0;A=0/0");
  ROWS O[ro][0] = X("G=!0*!1;S=S+G;G");
  if (X("S@S") > 0) for (;;) {
    int b = -1;
    ROWS if (!done[ro]) best(&b, 0, false);
    if (b < 0) break;
    done[b] = true;
    V('G') = O[b][0]; V('N') = b + 1;
    O[b][2] = X("C") < (num)79.9999 ? 0 : X("C") < (num)94.9999 ? 1 : 2;
    O[b][1] = X("H=100*G/S;C=C+H;H");
    if (top < 0) { top = b; X("A=H"); }
    S("Nr. ~: ~ / ~ = ~%", "N,G,S,H");
  }
  R("Summe:S@S"); RT("Grösster Hebel", nr(top)); R("Anteil %:A");
}
static void ope(void) {
  X("O=?&30+?&40+?&50+?&60;U=?&00+?&10+?&20+?&70;T=O+U");
  R("Operativ:O@T;Übrige:U@T;Total:T@T");
  S("~ + ~ + ~ + ~ = ~", "?&30,?&40,?&50,?&60,O");
}
/* ---------- 2 Prognose ---------- */
static void mit(void) {
  uint8_t n = 0, k = 0;
  X("S=0;A=0");
  ROWS n++;
  uint8_t w = ok(P[0]) && P[0] >= 1 && P[0] < n ? (uint8_t)P[0] : n;
  ROWS { X("A=A+!0"); if (P[1] == 1 ? k < w : k >= n - w) X("S=S+!0"); k++; }
  V('W') = w; V('N') = n;
  R("Prognose:S/W;Summe:S@N;Anzahl:W@N;Ø aller Werte:A/N");
  S("~ / ~ = ~", "S,W,S/W");
}
static void gla(void) {
  X("S=0;E=0;N=0");
  V('F') = P[1] != P[1] ? T[0][0] : P[1];
  for (ro = 0; ro < cr && used(ro); ro++) {
    O[ro][0] = V('F');
    O[ro][1] = X("H=100*(!0-F)/!0;H");
    if (X("H") < 0) X("H=-H");
    X("E=E+H;S=S+!0;N=N+1;G=a*!0+(1-a)*F");
    S("P~ = ~ × ~ + ~ × ~ = ~", "N+1,a,!0,1-a,F,G");
    X("F=G");
  }
  if (ro && ro < cr) O[ro][0] = V('F');
  R("Nächste Prognose:F@N;für Periode:N+1@N;Mittelwert Ist:S/N;Ø |Fehler| %:E/N");
}
static void feh(void) {
  X("A=0;B=0;E=0;C=0");
  ROWS {
    O[ro][0] = X("D=!0-!1;D");
    O[ro][1] = X("H=100*D/!0;H");
    S("(~ − ~) / ~ = ~%", "!0,!1,!0,H");
    X("B=B+D;C=C+1");
    if (X("D") < 0) X("D=-D");
    if (X("H") < 0) X("H=-H");
    X("A=A+D;E=E+H");
  }
  R("Ø |Fehler| %:E/C;Ø |Fehler|:A/C;Summe Fehler:B@C");
}
static void rei_w(void) {
  X("M=a/2+?c;T=M/b");
  R("Ø Bestand:M;Monate:T*12;Wochen:T*52;Tage (360):T*360");
  S("(~ / 2 + ~) / ~ × 12 = ~", "a,?c,b,T*12");
}
/* ---------- 3 Produktion ---------- */
static void net(void) {
  X("N=a+?b+?c-?d-?e");
  R("Nettobedarf:N");
  S("~ + ~ + ~ − ~ − ~ = ~", "a,?b,?c,?d,?e,N");
}
static void oee(void) {
  bool any = false;
  for (uint8_t r = 0; r < 3; r++) if (T[r][1] == T[r][1]) any = true; else T[r][1] = 1;
  X("A=%&00*%&10*%&20;B=%&00*&01*(%&10*&11)*(%&20*&21)");
  if (!any) X("B=0/0");
  R("OEE heute:A;in %:100*A;OEE neu:B;in %:100*B;Steigt um:B-A;in %-Punkten:100*(B-A)");
  S("~ × ~ × ~ = ~", "%&00,%&10,%&20,A");
  S("Neu: ~ × ~ × ~ = ~", "%&00*&01,%&10*&11,%&20*&21,B");
  S("~ − ~ = ~", "B,A,B-A");
}
static void dlz(void) {
  X("B=a;L=b;T=c");
  if (P[2] != P[2]) { X("T=a/b"); S("~ / ~ = ~", "a,b,T"); }
  else if (P[0] != P[0]) { X("B=b*c"); S("~ × ~ = ~", "b,c,B"); }
  else if (P[1] != P[1]) { X("L=a/c"); S("~ / ~ = ~", "a,c,L"); }
  R("Durchlaufzeit:T;Bestand:B;Leistung:L");
}
static void kap(void) {
  if (P[3] != P[3]) P[3] = 52;
  X("S=a/d*c;K=S*b");
  R("Kapital:K;in Mio.:K/1000000;Stück in Arbeit:S");
  S("~ / ~ × ~ = ~ Stück", "a,d,c,S");
  S("~ × ~ = ~", "S,b,K");
}
static void war(void) {
  X("M=d+c;T=M+b;E=T+a");
  R("Make-to-Stock:d;Assemble-to-O.:M;Make-to-Order:T;Engineer-to-O.:E");
  S("ATO = ~ + ~ = ~", "d,c,M");
  S("MTO = ~ + ~ = ~", "M,b,T");
  S("ETO = ~ + ~ = ~", "T,a,E");
}
static bool leaf(uint8_t c) { return T[ro][c] != T[ro][c] && T[ro][c + 1] != T[ro][c + 1]; }
static void goz(void) {
  num tot[MAXR], nx[MAXR];
  bool chg = true, some = false;
  for (uint8_t r = 0; r < cr; r++) tot[r] = z(T[r][0]);
  for (uint8_t it = 0; it <= cr && chg; it++) {
    chg = false;
    for (ro = 0; ro < cr; ro++) {
      nx[ro] = z(T[ro][0]);
      for (uint8_t c = 1; c < 7; c += 2) if (!leaf(c)) {
        num k = T[ro][c];
        nx[ro] += ok(k) && k >= 1 && k <= cr ? T[ro][c + 1] * tot[(uint8_t)k - 1] : NONE;
      }
    }
    for (uint8_t r = 0; r < cr; r++) { if (ok(nx[r]) ? nx[r] != tot[r] : ok(tot[r])) chg = true; tot[r] = nx[r]; }
  }
  ROWS {
    if (chg || !ok(tot[ro])) continue;
    O[ro][0] = V('T') = tot[ro];
    if (tot[ro] > 0) some = true;
    if (T[ro][1] == T[ro][1]) {
      for (uint8_t j = 0; j < 3; j++) v_[j] = leaf(1 + 2 * j) ? 0 : T[ro][2 + 2 * j] * tot[(uint8_t)T[ro][1 + 2 * j] - 1];
      S("Teil ~: ~ + ~ + ~ + ~ = ~", "N,?!0,A,B,C,T");
    }
  }
  RT("Bedarf", chg ? "Zyklus, bitte Teile prüfen" : some ? "steht in Spalte Total" : "–");
}
/* ---------- 4 Absatz ---------- */
static void csa(void) {
  if (P[0] != P[0]) P[0] = 10;
  X("S=0;C=0");
  ROWS X("S=S+!0;C=C+1");
  R("CSAT %:100*S/(C*a);Ø Score:S/C;Summe Scores:S@C;Antworten:C@C");
  S("~ / (~ × ~) × 100 = ~%", "S,C,a,100*S/(C*a)");
}
static void ces(void) {
  X("S=0;C=0");
  ROWS X("S=S+N*!0;C=C+!0");
  R("CES:S/C;Antworten:C@C");
  S("~ / ~ = ~", "S,C,S/C");
}
static void nps(void) {
  X("A=?a;C=?c;N=A+?b+C");
  R("NPS:100*(A-C)/N;Antworten:N@N;Promotoren %:100*A/N;Detraktoren %:100*C/N");
  S("(~ − ~) / ~ × 100 = ~", "A,C,N,100*(A-C)/N");
}
static void per(void) {
  X("P=1;N=0");
  ROWS { X("O=P;P=P*%!0"); S("~ × ~ = ~", "O,%!0,P"); }
  R("Perfekt %:100*P@N;Fehlerhaft %:100-100*P@N");
}
/* ---------- 5 Vorteile und CO2 ---------- */
static void sco(void) {
  X("A=a*b;B=c*d;S=A+B;V=100*(S-e)/S");
  R("Verbundvorteil %:V;Kosten getrennt:S;Produkt 1:A;Produkt 2:B");
  S("Getrennt: ~ + ~ = ~", "A,B,S");
  S("(~ − ~) / ~ = ~%", "S,e,S,V");
}
static void sca(void) {
  X("A=?&10/&00+?&20;B=?&11/&01+?&21;V=100*(A-B)/A");
  R("Stückkosten 1:A;Stückkosten 2:B;Kostenvorteil %:V;je Stück:A-B");
  S("Menge 1: ~ / ~ + ~ = ~", "?&10,&00,?&20,A");
  S("Menge 2: ~ / ~ + ~ = ~", "?&11,&01,?&21,B");
  S("(~ − ~) / ~ = ~%", "A,B,A,V");
}
static void den(void) {
  X("M=&00+?&10;A=a*M-?&20;N=&01+?&11;B=a*N-?&21");
  S("Land: ~ × ~ − ~ = ~", "a,M,?&20,A");
  S("Stadt: ~ × ~ − ~ = ~", "a,N,?&21,B");
  R("Gewinn Land:A;Gewinn Stadt:B;Dichtevorteil:B-A");
  S("~ − ~ = ~", "B,A,B-A");
}
static void co2(void) {
  X("S=0;N=0");
  ROWS { O[ro][0] = X("G=!0*!1;S=S+G;G"); S("~ × ~ = ~", "!0,!1,G"); }
  R("Total kg CO2e:S@N;in Tonnen:S/1000@N");
}
static void rei(void) {
  num d = X("D=b-a;D");
  if (ok(d)) V('D') = d < 0 ? 1 : 0;
  R("REI:D"); RT("Element", !ok(d) ? "–" : d < 0 ? "kritisch" : "nicht kritisch");
}
/* ---------- 6 Kennzahlen ---------- */
static void roi(void) {
  if (P[6] != P[6]) X("G=b*a/100"); else X("G=g");
  X("V=?c+?d+?e;W=V-?c*f/100;A=100*G/V;B=100*G/W");
  R("ROI %:A;ROI neu %:B;Steigt um Pkt.:B-A;Kapitalumschlag:b/V;Gewinn:G;Umsatzrend. %:100*G/b;Vermögen:V@V;Verm. neu:W");
  S("ROI = ~ / ~ = ~%", "G,V,A");
  S("Vermögen neu = ~ − ~ × ~% = ~", "V,?c,f,W");
  S("ROI neu = ~ / ~ = ~%", "G,W,B");
  S("~ − ~ = ~ Punkte", "B,A,B-A");
}
static void bes(const char *a, const char *b) {
  num d = X("D=A-B;D");
  RT("Besser", !ok(d) ? "–" : d < 0 ? a : d > 0 ? b : "gleich");
}
static void tco(void) {
  bool any[2] = {false, false};
  for (uint8_t c = 0; c < 2; c++) for (uint8_t r = 0; r < cr; r++) if (T[r][c] == T[r][c]) any[c] = true;
  X("E=?&00+?&60+?&70;J=?&10+?&20+?&30+?&40+?&50;A=E+a*J-?&80");
  if (!any[0]) X("A=0/0");
  S("A: ~ + ~ × ~ − ~ = ~", "E,a,J,?&80,A");
  X("E=?&01+?&61+?&71;J=?&11+?&21+?&31+?&41+?&51;B=E+a*J-?&81");
  if (!any[1]) X("B=0/0");
  S("B: ~ + ~ × ~ − ~ = ~", "E,a,J,?&81,B");
  R("Angebot A:A;Angebot B:B"); bes("Angebot A", "Angebot B");
  if (X("D") < 0) X("B=A");
  R("in Mio.:B/1000000+0*A");
}
static void tlc(void) {
  X("W=&00+?&10*?&20+?&10*?&30;U=1+?&50/100;X=W*U;S=&00*?&70/100;A=X+?&40+?&60+S");
  S("China: Zollwert ~ × ~ = ~", "W,U,X"); S("+ ~ + ~ + ~ = ~", "?&40,?&60,S,A");
  X("W=&01+?&11*?&21+?&11*?&31;U=1+?&51/100;X=W*U;S=&01*?&71/100;B=X+?&41+?&61+S");
  S("USA: Zollwert ~ × ~ = ~", "W,U,X"); S("+ ~ + ~ + ~ = ~", "?&41,?&61,S,B");
  R("ex China:A;ex USA:B"); bes("China", "USA");
  if (X("D") < 0) X("D=-D");
  R("Differenz:D");
}
static void wc(void) {
  X("A=?a+?b+?c;B=?d+?e;A=A@B;B=B@A;A=A@B");
  R("Working Cap. %:100*A/B;absolut:A-B;Umlaufverm.:A;Kurzfr. Verb.:B");
  S("~ / ~ × 100 = ~%", "A,B,100*A/B");
}
static void c2c(void) {
  X("X=a+b-c");
  R("Cash-to-Cash:X");
  S("~ + ~ − ~ = ~ Tage", "a,b,c,X");
}

static const Calc beschaffung[] = {
  {"Optimale Bestellmenge", "EOQ, Bestellungen, Bestand, Kosten", L("Jahresbedarf", "Fracht-/Bestellkosten", "Einkaufspreis je Stück", "Lagerkosten %", "Aktuelle Menge (opt.)", "Mindestbestand (opt.)"), 6, 0, 0, 0, 0, 0, 5,
   "√(2 × Jahresbedarf × Bestellkosten / (Preis × Lagersatz))\nHöhere Frachtkosten: weniger häufig bestellen.", eoq},
  {"Kraljic", "Finanzeinfluss, Versorgungsrisiko", 0, 0, L("Einkauf", "Verkauf", "VRL", "n. VRL", "Wirk.", "Risiko"), 4, 2, L("a", "b", "c", "d", "e", "f", "g", "h"), 8, 4,
   "Wirkung = (Verkauf − Einkauf) × (VRL + nicht-VRL), Anteil an der Summe. Risiko = nicht-VRL / alle Lieferungen. Sicherheit = 1 − Risiko\nUnten: Marge × Menge / Wirkung / Risiko / Sicherheit", kra},
  {"ABC-Analyse", "Wertanteil und Klasse je Artikel", 0, 0, L("Lief.menge", "Stückpreis", "Wert", "Anteil %", "Klasse"), 2, 3, 0, 12, 2,
   "Anteil = Menge × Preis / Summe aller\nKlassen nach kumuliertem Wert: A bis 80 %, B bis 95 %, C Rest", abc},
  {"Operative Kosten", "Beschaffungskosten aufteilen", 0, 0, L("Aufwand in TCHF"), 1, 0, L("Bedarfsspezifikation", "Lieferantenauswahl", "Vertragsabschluss", "Bestellauslösung (op.)", "Bestellüberwachung (op.)", "Abwicklung (op.)", "Lief.-Evaluation (op.)", "Aus- und Weiterbildung"), 8, 2,
   "Operativ = Bestellauslösung + Überwachung + Abwicklung + Lieferantenevaluation", ope},
};
static const Calc prognose[] = {
  {"Mittelwert", "Einfach und gleitend", L("Anzahl Jahre, die zählen (opt.)", "Neueste zuerst? 1 = ja"), 2, L("Absatz"), 1, 0, 0, 12, 2,
   "Summe der letzten n Werte / n\nWerte eintippen wie in der Aufgabe. Steht das neueste Jahr zuerst, oben 1 eingeben.", mit},
  {"Exponentielle Glättung", "Prognose Schritt für Schritt", L("Alpha", "Prognose 1 (leer = Ist 1)"), 2, L("Ist", "Prognose", "Fehler %"), 1, 2, 0, 12, 2,
   "Prognose neu = α × Ist + (1 − α) × alte Prognose", gla},
  {"Prognosefehler", "Fehler je Periode und im Mittel", 0, 0, L("Ist", "Prognose", "Fehler", "Fehler %"), 2, 2, 0, 12, 2,
   "Fehler % = (Ist − Prognose) / Ist × 100", feh},
  {"Lagerreichweite", "Bestand in Monaten, Wochen, Tagen", L("Bestellmenge", "Jahresbedarf", "Mindestbestand (opt.)"), 3, 0, 0, 0, 0, 0, 2,
   "(Bestellmenge / 2 + Mindestbestand) / Jahresbedarf × 12", rei_w},
};
static const Calc produktion[] = {
  {"Nettobedarf", "Brutto minus Lager und offene Best.", L("Bruttobedarf", "Zusatzbedarf", "Reservierungen", "Lagerbestand", "Offene Mengen"), 5, 0, 0, 0, 0, 0, 1,
   "Brutto + Zusatz + Reservierungen − Lager − offene Mengen", net},
  {"OEE", "Anlageneffektivität, heute und neu", 0, 0, L("Faktor", "mal (2 = doppelt)"), 2, 0, L("Nutzungsgrad", "Effizienz", "Qualität"), 3, 3,
   "Nutzung × Effizienz × Qualität\n0.76 und 76 gelten beide als 76 %. Verdoppelt sich ein Faktor: rechts daneben 2 eingeben.", oee},
  {"Durchlaufzeit", "Little: Gesuchtes leer lassen", L("Bestand", "Leistung", "Durchlaufzeit"), 3, 0, 0, 0, 0, 0, 2,
   "Durchlaufzeit = Bestand / Leistung", dlz},
  {"Gebundenes Kapital", "Wert der Ware in Arbeit", L("Stück pro Jahr", "Wert je Stück", "Durchlaufzeit in Wochen", "Wochen pro Jahr (leer = 52)"), 4, 0, 0, 0, 0, 0, 2,
   "Stück pro Jahr / 52 × Durchlaufzeit in Wochen × Wert\nDen Personalkostenanteil braucht es nicht.", kap},
  {"Wartezeit", "MTS, ATO, MTO und ETO", L("Entwicklung", "Teilefertigung", "Montage", "Lieferung"), 4, 0, 0, 0, 0, 0, 2,
   "Alle Schritte ab dem Entkopplungspunkt addieren", war},
  {"Gozintograph", "Gesamtbedarf aller Teile", 0, 0, L("Direkt", "in", "Mg", "in", "Mg", "in", "Mg", "Total"), 7, 1, 0, 9, 1,
   "Total = Direktbedarf + Σ Menge × Total des übergeordneten Teils\nBeispiel: Teil 4 steckt 3-mal in Teil 1. Zeile 4: in = 1, Mg = 3", goz},
};
static const Calc absatz[] = {
  {"CSAT", "Kundenzufriedenheit in %", L("Skala 1 bis (leer = 10)"), 1, L("Score je Antwort"), 1, 0, 0, 20, 2,
   "Summe der Scores / (Anzahl × Maximum) × 100", csa},
  {"CES", "Customer Effort Score", 0, 0, L("Anzahl Antworten"), 1, 0, L("Score 1", "Score 2", "Score 3", "Score 4", "Score 5", "Score 6", "Score 7", "Score 8", "Score 9", "Score 10"), 10, 1,
   "Σ (Score × Anzahl) / Σ Anzahl", ces},
  {"NPS", "Net Promoter Score", L("Antworten Score 9 oder 10", "Antworten Score 7 oder 8", "Antworten Score 0 bis 6"), 3, 0, 0, 0, 0, 0, 2,
   "% Promotoren (9, 10) − % Detraktoren (0 bis 6)", nps},
  {"Perfekte Bestellung", "Quoten multiplizieren", 0, 0, L("Quote in %"), 1, 0, L("Auftragserfassung", "Verfügbarkeit", "Lager", "Transport", "Annahme", "Rechnung", "Weitere", "Weitere"), 8, 1,
   "Alle Quoten miteinander multiplizieren", per},
};
static const Calc vorteile[] = {
  {"Verbundvorteil (Scope)", "Gemeinsam statt getrennt", L("Produkt 1: Menge", "Produkt 1: Kosten je Stück", "Produkt 2: Menge", "Produkt 2: Kosten je Stück", "Gemeinsame Produktion total"), 5, 0, 0, 0, 0, 0, 2,
   "(K1 + K2 − K gemeinsam) / (K1 + K2) × 100", sco},
  {"Skaleneffekt (Scale)", "Stückkosten bei zwei Mengen", 0, 0, L("Menge 1", "Menge 2"), 2, 0, L("Produktion", "Fixkosten", "Variable Stückkosten"), 3, 2,
   "Stückkosten = Fixkosten / Menge + variable Stückkosten\nVorteil = (Stückkosten 1 − 2) / Stückkosten 1 × 100", sca},
  {"Dichtevorteil (Density)", "Stadt gegenüber Land", L("Umsatz je Stopp"), 1, L("Land", "Stadt"), 2, 0, L("Zustellungen", "Abholungen", "Fahrzeugkosten"), 3, 2,
   "Umsatz je Stopp × Stopps − Fahrzeugkosten, dann Stadt − Land", den},
  {"CO2-Fussabdruck", "Menge mal Emissionsfaktor", 0, 0, L("Menge", "CO2e/Einheit", "kg CO2e"), 2, 1, L("Material", "Energie", "Weitere", "Weitere", "Weitere", "Weitere"), 6, 1,
   "Σ Menge × CO2e je Einheit", co2},
  {"Risiko (REI)", "TTS und TTR vergleichen", L("TTR Element 1", "TTS Element 2"), 2, 0, 0, 0, 0, 0, 1,
   "REI = 1, wenn die TTS kleiner ist als die TTR des Vorgängers, sonst 0", rei},
};
static const Calc kennzahlen[] = {
  {"ROI", "Du Pont, auch bei tieferen Beständen", L("Umsatzrendite %", "Umsatz", "Bestände", "Sonst. Umlaufvermögen", "Anlagevermögen", "Bestände sinken um %", "Gewinn (statt Rendite)"), 7, 0, 0, 0, 0, 0, 4,
   "Gewinn / Vermögen × 100\nGewinn = Umsatzrendite × Umsatz\nNur das Gesamtvermögen bekannt? Bei Anlagevermögen eingeben.", roi},
  {"TCO", "Gesamtkosten, zwei Angebote", L("Einsatzdauer in Jahren"), 1, L("Angebot A", "Angebot B"), 2, 0, L("Anschaffung", "Betrieb /J.", "Energie, Treibst. /J.", "Wartung /J.", "Ausfälle /J.", "Weitere Lief.k. /J.", "Diverse", "Entsorgung", "Entsorgungserlöse"), 9, 2,
   "Einmalkosten + Jahre × jährliche Kosten − Erlöse\n/J. = fällt jährlich an. Fehlende Zeilen leer lassen.", tco},
  {"Total Landed Cost", "Einstandskosten, zwei Angebote", 0, 0, L("China", "USA"), 2, 0, L("Rechnungspreis", "Gewicht kg", "Luftfracht je kg", "Zoll je kg", "Einfuhrverzollung", "Einfuhrsteuer %", "Zustellung Schweiz", "Schäden, Nacharb. %"), 8, 2,
   "(Preis + Fracht + Zoll) × (1 + Steuer) + Verzollung + Zustellung + Preis × Schäden", tlc},
  {"Working Capital", "In % und absolut", L("Kasse", "Forderungen", "Bestände", "Verbindlichkeiten", "Kredite"), 5, 0, 0, 0, 0, 0, 2,
   "Umlaufvermögen / kurzfristige Verbindlichkeiten × 100", wc},
  {"Cash-to-Cash", "Geldumschlag in Tagen", L("DOH", "DSO", "DPO"), 3, 0, 0, 0, 0, 0, 1,
   "DOH + DSO − DPO", c2c},
};
#define C(a) a, sizeof a / sizeof *a
const Cat cats[6] = {
  {"Beschaffung", "Bestellmenge, ABC", C(beschaffung)}, {"Prognose", "Mittelwert, Glättung", C(prognose)},
  {"Produktion", "OEE, Bedarf, Kapital", C(produktion)}, {"Absatz", "CSAT, CES, NPS", C(absatz)},
  {"Vorteile + CO2", "Scope, Scale, REI", C(vorteile)}, {"Kennzahlen", "ROI, TCO, TLC", C(kennzahlen)},
};
