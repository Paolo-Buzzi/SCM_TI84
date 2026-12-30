/* PC-Ersatz fuer den Rechner: Tasten kommen als Bytes von stdin.
   Byte 0xFE: Bild nach stdout, 0xFD: Resultate als Text nach stderr. */
#include "../src/calc.h"
#include "../src/ui.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static uint8_t b0[SW * SH + SW * 4], b1[SW * SH + SW * 4], *shown = b0;
uint8_t *vbuf = b1;
static uint16_t pal[256];
void plat_init(const uint16_t *p, uint8_t n) { for (int i = 0; i < n; i++) pal[i] = p[i]; }
void plat_flip(void) { uint8_t *t = shown; shown = vbuf; vbuf = t; }
void plat_show(int x, int y, int w, int h) {
  unsigned o = (unsigned)y * SW + (unsigned)x;
  for (; h; h--, o += SW) memcpy(shown + o, vbuf + o, (size_t)w);
}
void plat_scroll(int y, int h, int d) {
  uint8_t *a = shown + (unsigned)(d > 0 ? y : y - d) * SW, *b = shown + (unsigned)(d > 0 ? y + d : y) * SW;
  memmove(a, b, (size_t)h * SW);
}
void plat_exit(void) {}
void plat_poll(void) {}
bool plat_pending(void) { return false; }
uint8_t plat_key(void) {
  for (;;) {
    int c = getchar();
    if (c == EOF) { fflush(stdout); exit(0); }
    if (c == 0xFE) { fwrite(pal, 2, 256, stdout); fwrite(shown, 1, SW * SH, stdout); }
    else if (c == 0xFD) {
      char s[40];
      for (int i = 0; i < nres; i++) { if (res[i].txt) snprintf(s, 40, "%s", res[i].txt); else fmt(res[i].v, s); fprintf(stderr, "%s=%s\n", res[i].label, s); }
      for (int r = 0; r < MAXR; r++) for (int k = 0; k < 4; k++) if (ok(O[r][k])) { fmt(O[r][k], s); fprintf(stderr, "O%d.%d=%s\n", r + 1, k + 1, s); }
      fprintf(stderr, "--\n");
    } else return (uint8_t)c;
  }
}
