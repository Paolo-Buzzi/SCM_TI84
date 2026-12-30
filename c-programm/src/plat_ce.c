#include "plat.h"
#ifndef HOST
#include <string.h>
#include <sys/lcd.h>
#include <sys/power.h>
#include <ti/getcsc.h>
#include <ti/screen.h>
#include <ti/ui.h>

#define BUF0 ((uint8_t *)0xD40000)
#define BUF1 ((uint8_t *)0xD52C00)
uint8_t *vbuf = BUF1;
static uint24_t oldctl;
static uint16_t palette[256];

static void mode8(void) {
  memcpy(lcd_Palette, palette, sizeof palette);
  lcd_Control = (oldctl & ~(uint24_t)0x0E) | 0x06;    /* 8 Bit je Pixel, Palette */
}

void plat_init(const uint16_t *pal, uint8_t n) {
  memset(BUF0, 0, (size_t)SW * SH * 2);
  boot_Set48MHzMode();                      /* falls der Starter den Rechner gedrosselt hat */
  oldctl = lcd_Control;
  memcpy(palette, pal, (size_t)n * 2);
  os_DisableAPD();                          /* sonst schaltet das Geraet mitten im Formular ab */
  lcd_UpBase = (uint24_t)BUF0;
  mode8();
}
#define FRONT (vbuf == BUF0 ? BUF1 : BUF0)
static bool flipped;
void plat_flip(void) {
  mode8();                                  /* falls das Geraet zwischendurch aus war */
  lcd_UpBase = (uint24_t)vbuf;
  vbuf = vbuf == BUF0 ? BUF1 : BUF0;
  lcd_IntAcknowledge = 4;
  flipped = true;
}
/* warten, bis der Bildschirm den neuen Puffer uebernommen hat; erst wenn wieder gezeichnet wird */
static void settle(void) {
  if (flipped) for (uint24_t i = 0; i < 25000 && !(lcd_IntStatus & 4); i++) { }
  flipped = false;
}
static uint8_t queue[16], qr, qw;
void plat_poll(void) {
  uint8_t k = os_GetCSC();
  if (k && (uint8_t)(qw - qr) < 16) queue[qw++ & 15] = k;
}
bool plat_pending(void) { plat_poll(); return qr != qw; }
uint8_t plat_key(void) {
  while (!plat_pending()) __asm__ volatile("ei\n\thalt");   /* schlafen spart Batterie */
  settle();
  return queue[qr++ & 15];
}
void plat_show(int x, int y, int w, int h) {
  unsigned o = (unsigned)y * SW + (unsigned)x;
  for (; h; h--, o += SW) memcpy(FRONT + o, vbuf + o, (size_t)w);
}
void plat_scroll(int y, int h, int d) {
  uint8_t *a = FRONT + (unsigned)(d > 0 ? y : y - d) * SW, *b = FRONT + (unsigned)(d > 0 ? y + d : y) * SW;
  memmove(a, b, (size_t)h * SW);
}
void plat_exit(void) {
  memset(BUF0, 0xFF, (size_t)SW * SH * 2);
  lcd_UpBase = (uint24_t)BUF0;
  lcd_Control = oldctl;
  os_EnableAPD();
  os_ClrHomeFull();
}
#endif
