// Prueft src/float.S und src/shift.S im emulierten Prozessor gegen die exakten Resultate des PCs.
// Bauen wie ez80.c (dazu -lm und -IPFAD/test), Aufruf: rechentest SCM.bin ADRESSE ART ANZAHL
// ART: + - * / fuer __dadd __dsub __dmul __ddiv, l r s fuer __llshl __llshru __llshrs (Adressen aus z80-none-elf-nm)
#define main ez_main
#include "ez80.c"
#undef main
#include <math.h>
#define R cpu.registers
static uint64_t call(uint32_t addr,uint64_t a,uint64_t b,int stk,uint64_t*cy){
  uint32_t sp=0xD1A800; for(int i=0;i<stk;i++)M[sp+3+i]=b>>8*i; for(int i=stk;i<12;i++)M[sp+3+i]=0x77;
  M[sp]=0xFE;M[sp+1]=0xFF;M[sp+2]=0xFF; R.SPL=sp; R.HL=a&0xFFFFFF;R.DE=a>>24&0xFFFFFF;R.BC=(a>>48&0xFFFF)|0x550000; R.IX=0x123456;
  cpu.cycles=0; cpu_flush(addr,true);
  int r=setjmp(J); if(!r){for(;;){cpu_clear_signals();cpu.next=0xFFFFFF00;cpu_execute();}}
  *cy+=cpu.cycles; if(R.IX!=0x123456)puts("IX!"); if((R.SPL&0xFFFFFF)!=sp+3)puts("SP!");
  return (R.HL&0xFFFFFF)|(uint64_t)(R.DE&0xFFFFFF)<<24|(uint64_t)(R.BC&0xFFFF)<<48;}
static uint64_t s=88172645463325252ull; static uint64_t rn(){s^=s<<13;s^=s>>7;s^=s<<17;return s;}
static double rd(){ int m=rn()%6; if(m==0)return (double)(rn()%100000); if(m==1)return (rn()%100000)/100.0; if(m==2)return -(double)(rn()%1000000)/1000; 
  if(m==5&&rn()%8==0){static double sp[]={0,-0.0,NAN,INFINITY,-INFINITY,1};return sp[rn()%6];}
  uint64_t x=rn(); int e=(m==3?1023-3+rn()%6:1023-60+rn()%120); x=(x&0x800FFFFFFFFFFFFFull)|(uint64_t)e<<52; if(rn()%8==0)x&=~0xFFFFFFFFFull; double d;memcpy(&d,&x,8);return d;}
int main(int c,char**v){ FILE*f=fopen(v[1],"rb"); fread(M+0xD1A87F,1,200000,f); uint32_t ad=strtoul(v[2],0,16); int n=atoi(v[4]),bad=0; uint64_t cy=0,mx=0;
  cpu_init();cpu.ADL=1; bssend=0xD1987E;
  for(int i=0;i<n;i++){ uint64_t a,b,w,g,c0=cy; char k=v[3][0];
    if(k=='l'||k=='r'||k=='s'){a=rn();b=rn()%64;w=k=='l'?a<<b:k=='r'?a>>b:(uint64_t)((int64_t)a>>b);g=call(ad,a,b,1,&cy);}
    else {double x=rd(),y=rd();if(i%7==0)y=x;if(i%7==1)y=-x*(1+(rn()%3)*0x1p-52);double z=k=='+'?x+y:k=='-'?x-y:k=='*'?x*y:x/y; memcpy(&a,&x,8);memcpy(&b,&y,8);memcpy(&w,&z,8);g=call(ad,a,b,8,&cy);double q;memcpy(&q,&g,8);if(isnan(z)&&isnan(q))g=w;}
    if(cy-c0>mx)mx=cy-c0;
    if(g!=w&&bad++<5)printf("%s FEHLER %016lx %016lx soll %016lx ist %016lx\n",v[3],a,b,w,g);}
  printf("%s: %d geprueft, %d falsch, Mittel %.0f Takte, max %lu\n",v[3],n,bad,(double)cy/n,mx); return bad>0;}
