#ifndef DUNE2_SETUP_SCREEN_H
#define DUNE2_SETUP_SCREEN_H
#include "devices.h"
#ifdef __BORLANDC__
#include <dos.h>
#else
union REGS {
 struct { unsigned short ax,bx,cx,dx,si,di,cflag,flags; } x;
 struct { unsigned char al,ah,bl,bh,cl,ch,dl,dh; } h;
};
#endif

/* The routines of graphics/screen.c, and the two of platform/video.asm that
 * put characters on the screen. The two unions hold the registers of a BIOS
 * call each. */
extern union REGS setup_screen_box_registers; /* DS:1B32 */
extern union REGS setup_screen_cursor_registers; /* DS:1B42 */
void SETUP_FAR setup_screen_repeat(unsigned char, unsigned char, int); /* 072A:000D */
void SETUP_FAR setup_screen_put(unsigned char, unsigned char); /* 072A:002F */
void SETUP_FAR setup_screen_fill_background(void);
void SETUP_FAR setup_screen_beep(void);
void SETUP_FAR setup_screen_raw_box(int,int,int,const char SETUP_FAR *);
void SETUP_FAR setup_screen_box_row(int);
void SETUP_FAR setup_screen_cursor(void);
void SETUP_FAR setup_screen_shadow(int,int,int);
void SETUP_FAR setup_screen_flush_keyboard(void);
#endif
