#ifndef UI_H
#define UI_H
#include "plat.h"
/* Stil = Farbpaar; Palettenindex = Stil * 4 + Stufe (0 Grund ... 3 Schrift) */
enum { ST_CAT0, ST_BG = 6, ST_FIELD, ST_MUTED, ST_MUTEDW, ST_ACTIVE, ST_RES, ST_RESM, ST_KEY, ST_ERR, ST_LINE,
#ifdef MODELLE
  ST_BLUE, ST_GREEN, ST_RED, ST_T1, ST_T2, ST_T3,   /* farbige Schrift, getoente Flaechen */
#endif
  ST_N };
#define BGC(s) ((uint8_t)((s) * 4))
#define FGC(s) ((uint8_t)((s) * 4 + 3))
enum { F_S, F_M, F_L };
typedef struct { uint8_t h; const uint8_t *w; const uint16_t *off; const uint8_t *data; } Font;
extern const Font fonts[3];
extern const uint16_t extra_cp[];
extern const uint8_t extra_n;
void ui_init(void);
void rect(int x, int y, int w, int h, uint8_t c);
void card(int x, int y, int w, int h, uint8_t c, uint8_t outside);
int textw(uint8_t f, const char *s);
int text(uint8_t f, uint8_t st, int x, int y, const char *s);
void textr(uint8_t f, uint8_t st, int xr, int y, const char *s);
int wrap(uint8_t f, uint8_t st, int x, int y, int maxw, const char *s);
#endif
