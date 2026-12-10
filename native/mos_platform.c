/* mos_platform.c - native MorphOS PPC only: what the 68k build takes from 68k code.
 * MorphOS always takes the RTG deep path (WriteLUTPixelArray), so the planar c2p routines are never
 * called; a 68k exception frame cannot be read on PPC, so the trap handler is a no-op (the game
 * still logs how far it got). */
#include "amiga_trap.h"

jmp_buf amiga_trap_jb;
volatile unsigned long amiga_trap_number, amiga_trap_pc, amiga_trap_sr, amiga_trap_fmt;
volatile unsigned long amiga_trap_regs[16];
void amiga_trap_install(void) {}
void amiga_trap_disarm(void) {}
void amiga_trap_describe(char *buf, int len) { if (len > 0) buf[0] = 0; }

struct C2PArgs;
struct C2P6Args;
void c2p_rect_asm(struct C2PArgs *a) { (void)a; }
void c2p6_bm_asm(struct C2P6Args *a) { (void)a; }
