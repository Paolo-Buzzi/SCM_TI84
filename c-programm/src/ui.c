#include "ui.h"
#include <string.h>

typedef struct { uint8_t bg[3], fg[3]; } Pair;
#define PAPER {236, 240, 246}
#define INK {22, 30, 46}
static const Pair pairs[ST_N] = {
  {{22, 92, 170}, {255, 255, 255}},  {{0, 122, 116}, {255, 255, 255}}, {{190, 84, 16}, {255, 255, 255}},
  {{170, 38, 92}, {255, 255, 255}},  {{46, 118, 50}, {255, 255, 255}}, {{98, 62, 168}, {255, 255, 255}},
  {PAPER, INK}, {{255, 255, 255}, INK}, {PAPER, {86, 98, 120}}, {{255, 255, 255}, {86, 98, 120}},
  {{255, 236, 150}, INK}, {{216, 228, 244}, {10, 24, 60}}, {{216, 228, 244}, {66, 82, 112}},
  {{30, 40, 60}, {255, 255, 255}}, {{255, 255, 255}, {200, 20, 30}}, {PAPER, {190, 200, 216}},
#ifdef MODELLE
  {PAPER, {0, 110, 190}}, {PAPER, {0, 130, 60}}, {PAPER, {205, 25, 35}},
  {{196, 222, 250}, INK}, {{255, 255, 255}, INK}, {{255, 222, 190}, INK},
#endif
};

void ui_init(void) {
  uint16_t pal[ST_N * 4];
  for (uint8_t s = 0; s < ST_N; s++)
    for (uint8_t l = 0; l < 4; l++) {
      uint8_t c[3];
      for (uint8_t k = 0; k < 3; k++)
        c[k] = (uint8_t)(((int)pairs[s].bg[k] * (3 - l) + (int)pairs[s].fg[k] * l) / 3);
      pal[s * 4 + l] = (uint16_t)(((unsigned)(c[1] >> 2 & 1) << 15) | ((unsigned)(c[0] >> 3) << 10) |
                                  ((unsigned)(c[1] >> 3) << 5) | (c[2] >> 3));
    }
  plat_init(pal, ST_N * 4);
}

void rect(int x, int y, int w, int h, uint8_t c) {
  if (w <= 0) return;
  uint8_t *d = vbuf + (unsigned)y * SW + x;
  for (; h > 0; h--, d += SW) memset(d, c, (size_t)w);
}

/* Rechteck mit abgerundeten Ecken */
void card(int x, int y, int w, int h, uint8_t c, uint8_t o) {
  rect(x, y, w, h, c);
  uint8_t *a = vbuf + (unsigned)y * SW + x, *b = a + (unsigned)(h - 1) * SW;
  a[0] = a[1] = a[w - 1] = a[w - 2] = a[SW] = a[SW + w - 1] = o;
  b[0] = b[1] = b[w - 1] = b[w - 2] = o;
  b -= SW;
  b[0] = b[w - 1] = o;
}

static uint8_t glyph(const char **ps) {
  const uint8_t *s = (const uint8_t *)*ps;
  unsigned c = *s++;
  if (c >= 0xE0) { c = (c & 15) << 12 | (unsigned)(s[0] & 63) << 6 | (s[1] & 63); s += 2; }
  else if (c >= 0xC0) { c = (c & 31) << 6 | (s[0] & 63); s++; }
  *ps = (const char *)s;
  if (c < 127) return (uint8_t)(c - 32);
  for (uint8_t i = 0; i < extra_n; i++) if (extra_cp[i] == c) return (uint8_t)(95 + i);
  return '?' - 32;
}

int textw(uint8_t f, const char *s) {
  int w = 0;
  while (*s) w += fonts[f].w[glyph(&s)];
  return w;
}

#ifdef HOST
static void blit(const uint8_t *d, uint8_t *q, uint8_t bytes, uint8_t rows, uint8_t base, unsigned skip) {
  for (; rows; rows--, q += skip)
    for (uint8_t i = 0; i < bytes; i++, d++)
      for (int8_t k = 6; k >= 0; k -= 2, q++) if (*d >> k & 3) *q = base | (*d >> k & 3);
}
#else
void blit(const uint8_t *d, uint8_t *q, uint8_t bytes, uint8_t rows, uint8_t base, unsigned skip);
#endif

int text(uint8_t f, uint8_t st, int x, int y, const char *s) {
  const Font *F = &fonts[f];
  uint8_t base = BGC(st);
  plat_poll();                                  /* beim Zeichnen keine Taste verpassen */
  while (*s) {
    uint8_t g = glyph(&s), w = F->w[g];
    if (x + w > SW) break;
    const uint8_t *d = F->data + F->off[g];
    uint8_t n = (uint8_t)((w + 3) >> 2);
    blit(d, vbuf + (unsigned)y * SW + x, n, F->h, base, SW - 4 * (unsigned)n);
    x += w;
  }
  return x;
}

void textr(uint8_t f, uint8_t st, int xr, int y, const char *s) { text(f, st, xr - textw(f, s), y, s); }

/* Text mit Umbruch an Leerzeichen und \n; gibt die naechste freie y-Position zurueck */
int wrap(uint8_t f, uint8_t st, int x, int y, int maxw, const char *s) {
  char line[80];
  while (*s) {
    size_t n = 0, brk = 0;
    int w = 0;
    while (s[n] && s[n] != '\n' && n < sizeof line - 4) {
      const char *p = s + n;
      if (s[n] == ' ') brk = n;
      w += fonts[f].w[glyph(&p)];
      if (w > maxw) { if (brk) n = brk; break; }
      n = (size_t)(p - s);
    }
    if (y + fonts[f].h > SH - 16) return y;
    memcpy(line, s, n);
    line[n] = 0;
    text(f, st, x, y, line);
    y += fonts[f].h + 1;
    s += n;
    if (*s == ' ' || *s == '\n') s++;
  }
  return y;
}
