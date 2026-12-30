#ifndef DUNE2_SETUP_PALETTE_H
#define DUNE2_SETUP_PALETTE_H
#include "../config.h"

/* graphics/palette.c. setup_palette_video_mode is the kind of display given
 * to setup_graphics_initialize, setup_palette_ticks the clock of the program
 * (platform/clock.asm). */
extern unsigned char setup_palette_current[768]; /* DS:0FF2 */
extern int setup_palette_video_mode;             /* DS:08CC */
extern volatile unsigned long setup_palette_ticks; /* DS:15F8 */
extern void (SETUP_FAR * SETUP_FAR setup_palette_callback16)(const unsigned char SETUP_FAR *,int,int); /* 12C6:0F3C */
void SETUP_FAR setup_palette_fade_default(const unsigned char SETUP_FAR *target,int duration);
void SETUP_FAR setup_palette_apply16(const unsigned char SETUP_FAR *palette);
void SETUP_FAR setup_palette_apply256(const unsigned char SETUP_FAR *palette);
void SETUP_FAR setup_palette_set_color(unsigned char SETUP_FAR *palette,int index,const unsigned char SETUP_FAR *color);
void SETUP_FAR setup_palette_fade(const unsigned char SETUP_FAR *source,const unsigned char SETUP_FAR *target,int duration);
void SETUP_FAR setup_palette_load(const char SETUP_FAR *name,unsigned char SETUP_FAR *palette);
void SETUP_FAR setup_126e_0000(const unsigned char SETUP_FAR *palette,int first,int last);
unsigned long SETUP_FAR setup_resource_read_file(const char SETUP_FAR *name,void SETUP_FAR *buffer,unsigned long size);
#endif
