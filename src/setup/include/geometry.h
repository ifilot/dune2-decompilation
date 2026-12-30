#ifndef DUNE2_SETUP_GEOMETRY_H
#define DUNE2_SETUP_GEOMETRY_H
#include "../layouts.h"
#include "font.h"
#include "text.h"

/* The text windows (graphics/geometry.c). setup_geometry_enabled is the page
 * that is drawn to, 0 for the screen; the pointer has to be hidden only
 * there. The addresses are those of the data segment. */
extern struct setup_geometry_window setup_geometry_windows[]; /* DS:02E6 */
extern int setup_geometry_window_index,setup_geometry_foreground,setup_geometry_background; /* DS:09B3, 09B1, 09AF */
extern int setup_geometry_x;
extern unsigned int setup_geometry_y; /* DS:1C15, 1C13 */
extern unsigned int setup_geometry_cursor_x,setup_geometry_cursor_y; /* DS:1C1D, 1C1B */
extern int setup_geometry_column; /* DS:1D31 */
extern int setup_geometry_y_spacing; /* DS:08C4 */
extern int setup_geometry_enabled; /* DS:08E7 */
extern char setup_geometry_paging; /* DS:08E2 */
extern int setup_geometry_lines; /* DS:0DC6 */
extern const char SETUP_FAR *setup_geometry_prompt; /* DS:03E2 */
extern int setup_geometry_prompt_length,setup_geometry_prompt_a,setup_geometry_prompt_b; /* DS:0DC9, 0DCB, 0DCD */
extern char setup_geometry_default_prompt[],setup_geometry_decimal_format[]; /* DS:0DCF, 0DD6 */
extern void (SETUP_FAR *setup_geometry_prompt_callback)(const char SETUP_FAR *,int,int,int); /* DS:09AB */
extern void (SETUP_FAR * SETUP_FAR setup_geometry_fill)(int,int,int,int,int); /* DS:0ED4 */
extern char setup_geometry_wrapped; /* DS:0DC8 */
extern char setup_geometry_saved_second,setup_geometry_current,setup_geometry_next; /* DS:1D26..1D28 */
extern char SETUP_FAR *setup_geometry_insert; /* DS:1D29 */
extern const char SETUP_FAR *setup_geometry_format; /* DS:1D2D */
extern int setup_geometry_buffer_width,setup_geometry_buffer_length; /* DS:1D33, 1D35 */
extern char setup_geometry_buffer[]; /* DS:1D37 */
void SETUP_FAR setup_geometry_wait(const char SETUP_FAR *,int,int,int); /* 000C */
void SETUP_FAR setup_geometry_prompt_set(const char SETUP_FAR *,int,int,int); /* 00DF */
void SETUP_FAR setup_geometry_paging_enable(void); /* 0125 */
void SETUP_FAR setup_geometry_paging_disable(void); /* 0135 */
int SETUP_FAR setup_geometry_select(int); /* 013F */
int SETUP_FAR setup_geometry_select_clear(int); /* 0223 */
void SETUP_FAR setup_geometry_clear(void); /* 0242 */
void SETUP_FAR setup_geometry_number(int); /* 02A9 */
void SETUP_FAR setup_geometry_print(const char SETUP_FAR *,...); /* 02BE */
void SETUP_FAR setup_geometry_scroll(void); /* 06AF */
void SETUP_FAR setup_geometry_flush(void); /* 07A8 */
void SETUP_FAR setup_geometry_decode_pair(char SETUP_FAR *); /* 0943 */
char SETUP_FAR setup_geometry_next_character(void); /* 0A03 */
void SETUP_FAR setup_font_draw(const char SETUP_FAR *,int,int,int,int); /* 127F:0008 */
void SETUP_FAR setup_overlay_reset(void); /* 0E5B:0070 */
void SETUP_FAR setup_overlay_window(int); /* 0E5B:0009 */
void SETUP_FAR setup_overlay_1235_0191(int,int,int,int);
void SETUP_FAR setup_overlay_1235_028c(void);
void SETUP_FAR setup_10d2_073d(void); /* 10D2:073D */
int SETUP_FAR setup_key_read(void);
void SETUP_FAR setup_pointer_blit_clipped(int,int,int,int,int,int,int,int); /* 0854:000B */
#endif
