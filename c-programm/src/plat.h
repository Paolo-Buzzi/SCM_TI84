/* Kleine Schicht zwischen Programm und Geraet (Rechner oder PC-Test) */
#ifndef PLAT_H
#define PLAT_H
#include <stdint.h>
#include <stdbool.h>
#include <stddef.h>
#ifdef HOST
typedef double num;            /* gleiches 64-Bit-Format wie auf dem Rechner */
#else
typedef long double num;
#endif
#define SW 320
#define SH 240
enum { K_DOWN = 1, K_LEFT, K_RIGHT, K_UP, K_ENTER = 9, K_ADD, K_SUB, K_MUL, K_DIV, K_POW, K_CLEAR,
  K_CHS = 0x11, K_3, K_6, K_9, K_RP, K_DOT = 0x19, K_2, K_5, K_8, K_LP,
  K_0 = 0x21, K_1, K_4, K_7, K_SQ = 0x2D, K_GRAPH = 0x31, K_TRACE, K_ZOOM, K_WINDOW, K_YEQU,
  K_2ND, K_MODE, K_DEL };
extern uint8_t *vbuf;                       /* unsichtbarer Bildpuffer */
void plat_init(const uint16_t *pal, uint8_t n);
void plat_flip(void);
void plat_show(int x, int y, int w, int h);  /* Rechteck aus dem Puffer auf den Bildschirm kopieren */
void plat_scroll(int y, int h, int d);      /* h Zeilen auf dem Bildschirm um d nach oben schieben */
uint8_t plat_key(void);                     /* wartet auf eine Taste */
void plat_poll(void);                       /* merkt sich eine Taste, die gerade gedrueckt wird */
bool plat_pending(void);                    /* wartet schon eine Taste? */
void plat_exit(void);
#endif
