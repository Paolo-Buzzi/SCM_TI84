#ifndef CALC_H
#define CALC_H
#include "plat.h"
#define MAXR 20
#define MAXC 7
#define CELL 24
typedef struct {
  const char *name, *desc;
  const char *const *par; uint8_t npar;       /* Einzelfelder */
  const char *const *col; uint8_t nin, nout;  /* Tabelle: Eingabe- und Resultatspalten */
  const char *const *row; uint8_t nrow;       /* row = NULL: Zeilen nummeriert */
  uint8_t nres;                               /* Resultatzeilen (je 2 Werte) */
  const char *formula;
  void (*fn)(void);
} Calc;
typedef struct { const char *name, *desc; const Calc *c; uint8_t n; } Cat;
typedef struct { const char *label; num v; const char *txt; } Res;
extern const Cat cats[6];
extern num P[10], T[MAXR][MAXC], O[MAXR][4];
extern Res res[12];
extern uint8_t nres;
extern char steps[8][90];
extern uint8_t nsteps;
extern bool want_steps;                         /* Rechenweg nur bei Bedarf aufschreiben */
#define NONE ((num)__builtin_nan(""))
bool ok(num x);
void fmt(num x, char *b);
num eval(const char *s);
void run(const Calc *c);
#endif
