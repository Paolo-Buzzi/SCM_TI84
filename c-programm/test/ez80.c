// Fuehrt SCMPRO (unkomprimiert, ab 0xD1A87F) auf CEmus eZ80-Kern aus; OS-Aufrufe sind Attrappen
#include <setjmp.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include "cpu.h"
#include "asic.h"
#include "control.h"
#include "interrupt.h"
#include "registers.h"
#include "bus.h"
asic_state_t asic; control_state_t control; 
interrupt_state_t intrpt[2]; 
static uint8_t M[1<<24]; static jmp_buf J; static uint64_t last; static uint64_t worst; static uint32_t minsp=0xFFFFFF; static int nk; static uint64_t tot; static int oscalls[1<<18];
uint8_t bus_rand(void){return 0;} int gui_x; void gui_console_printf(const char*f,...){} void gui_console_err_printf(const char*f,...){}
uint8_t port_read_byte(uint16_t a){return 0;} void port_write_byte(uint16_t a,uint8_t v){}
uint32_t sched_event_next_cycle(){return 0xFFFFFFFF;} bool unprivileged_code(void){return true;}
static int idle; static uint64_t busyc; static uint32_t prof[1<<18];
static uint32_t bssend=0xD13FD8; static int alien; static uint32_t datalo;
static uint64_t v1,v2; static int lk=-1;
static void tlog(uint64_t c){ if(lk>=0&&getenv("TIMES"))fprintf(stderr,"K %d %.2f %.2f %.2f\n",lk,v1/48e3,v2/48e3,c/48e3); lk=-1; v1=v2=0;}
static uint8_t nextkey(void){
  static int rate=-1; if(rate<0)rate=getenv("RATE")?atoi(getenv("RATE"))*48000:0;
  if(!idle){busyc=cpu.cycles; if(!rate||cpu.cycles<rate)return 0; int p=getchar(); if(p==EOF||p>=0xFD){ungetc(p,stdin);return 0;} nk++; cpu.cycles=0; return p;} idle=0;
  uint64_t c=busyc; if(nk){ if(c-last>worst)worst=c-last; tot+=c-last;}
  for(;;){int k=getchar(); if(k==EOF){tlog(c);longjmp(J,1);}
    if(k==0xFE){uint32_t b=M[0xE30010]|M[0xE30011]<<8|M[0xE30012]<<16; fwrite(M+0xE30200,1,512,stdout); fwrite(M+b,1,76800,stdout);}
    else if(k==0xFD)continue; else {tlog(c); lk=k; nk++; cpu.cycles=0; last=0; return k;}}
}
uint8_t mem_read_cpu(uint32_t a,bool f){ a&=0xFFFFFF; 
  if(a>=0xD00000&&a<0xE00000)cpu.cycles+=4; else cpu.cycles+=2;
 if(f&&a<0x400000&&a>0x20000)oscalls[a&0x3FFFF]++;
  if(f&&a>=0xD1A87F)prof[a-0xD00000]+=4;
  if(f&&a==0xFFFFFE)longjmp(J,2);
  if((cpu.registers.SPL&0xFFFFFF)<minsp&&(cpu.registers.SPL&0xFFFFFF)>0xD00000)minsp=cpu.registers.SPL&0xFFFFFF;
  if(a==0xFF0000)return nextkey(); if(a==0xE30020)return 4; return M[a];}
void mem_write_cpu(uint32_t a,uint8_t v){a&=0xFFFFFF; cpu.cycles+=2; if(a<0xD00000){fprintf(stderr,"WRITE %06x pc %06x\n",a,cpu.registers.PC);longjmp(J,3);}
  { static uint32_t fb; if(a>=0xE30010&&a<0xE30013){if(!v1)v1=cpu.cycles;v2=cpu.cycles;} else if(a>=0xD40000&&a<0xD65800){fb=M[0xE30010]|M[0xE30011]<<8|M[0xE30012]<<16; if(a>=fb&&a<fb+76800){if(!v1)v1=cpu.cycles;v2=cpu.cycles;}}}
  bool okw=(a>=0xD40000&&a<0xD65800)||(a>=0xD052C6&&a<bssend)||(a>=0xD1987E&&a<=0xD1A87E)||(a>=0xD1A893&&a<0xD1A913)||(a>=0xD00080&&a<0xD00100)||(a>=0xE30000&&a<0xE30400)||a==0xE00305||(a>=datalo&&a<datalo+3)||cpu.registers.PC<0xD1A913;  // Startcode der Toolchain stellt Zeitgeber ein

  if(!okw){static int w; if(w++<5)fprintf(stderr,"FREMDER SCHREIBZUGRIFF %06x pc %06x\n",a,cpu.registers.PC); alien++;}
  M[a]=v;}
int main(int c,char**v){
  FILE*f=fopen(v[1],"rb"); static uint8_t b[200000]; int n=fread(b,1,sizeof b,f);
  int len=b[72]|b[73]<<8; (void)len; // 8xp: Kopf 74 Byte, danach Programmdaten
  memset(M,0xC9,0x400000); memset(M+0xD00000,0xA5,0x65800);
  static const uint8_t clr[]={0x36,0,0xE5,0xD1,0x13,0x0B,0xED,0xB0,0xC9}; memcpy(M+0xB0,clr,9); memcpy(M+0x210DC,clr,9);
  static const uint8_t csc[]={0x3A,0,0,0xFF,0xC9}; memcpy(M+0x21D3C,csc,5);
  memcpy(M+0xD1A87F,b,n);
  M[0xE30018]=0x2D;M[0xE30019]=9; if(getenv("BSS"))bssend=strtoul(getenv("BSS"),0,16);
  if(getenv("DATA"))datalo=strtoul(getenv("DATA"),0,16);
  cpu_init(); cpu.next=0xFFFFFFFF; cpu.ADL=1; cpu.registers.SPL=0xD1A87B;
  M[0xD1A87B]=0xFE;M[0xD1A87C]=0xFF;M[0xD1A87D]=0xFF;
  int r=setjmp(J); if(!r){extern uint8_t cpu_clear_signals(void); cpu_flush(0xD1A882,true); for(;;){cpu_clear_signals(); cpu.next=0xFFFFFF00; cpu_execute(); if(cpu.halted){idle=1;cpu.NMI=1;cpu.cycles=0;}}}
  fflush(stdout);
  fprintf(stderr,"ende=%d tasten=%d max=%.1fms mittel=%.1fms stack=%d bytes pc=%06x\n",r,nk,worst/48e3,nk?tot/48e3/nk:0,0xD1A87B-minsp,cpu.registers.PC);
  if(getenv("OS"))for(int i=0;i<1<<18;i++)if(oscalls[i]&&i!=0x21D3C)fprintf(stderr,"os %06x x%d\n",i,oscalls[i]);
  if(getenv("PROF"))for(int i=0;i<1<<18;i++)if(prof[i])printf("%06x %u\n",i+0xD00000,prof[i]);
  if(r==2){ uint32_t ct=M[0xE30018]|M[0xE30019]<<8|M[0xE3001A]<<16; if(ct!=0x92D){fprintf(stderr,"LCD nicht zurueckgestellt %06x\n",ct);alien++;} }
  return r==3||alien;
}
