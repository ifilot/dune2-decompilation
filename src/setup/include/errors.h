#ifndef DUNE2_SETUP_ERRORS_H
#define DUNE2_SETUP_ERRORS_H
#include "../config.h"

/* The windows of the engine, as this file addresses them: the table begins
 * six bytes in front of setup_geometry_windows (geometry.h), so x to height
 * are the first four words of a window. */
struct setup_error_window {
    int unknown0,unknown2,unknown4,x,y,width,height,unknown14;
};

/* The numbers are the addresses in the data segment. setup_error_reset_a and
 * _b are the text cursor of the current window, setup_error_x to _height its
 * area. */
extern struct setup_error_window setup_error_windows[]; /* DS:02E0 */
extern int setup_error_window_index; /* DS:09B3 */
extern int setup_error_reset_a,setup_error_reset_b; /* DS:1C1B, 1C1D */
extern const char SETUP_FAR *setup_error_formats[]; /* DS:0382 */
extern int setup_error_screen; /* DS:08C0 */
extern unsigned char SETUP_FAR *setup_error_font; /* DS:1CD7 */
extern int setup_error_x,setup_error_y,setup_error_width; /* DS:1C15, 1C13, 1C17 */
extern unsigned int setup_error_height; /* DS:1C19 */
extern void SETUP_FAR *setup_error_backing; /* DS:0D98 */
extern unsigned int (SETUP_FAR * SETUP_FAR setup_error_backing_size)(int,unsigned int); /* DS:0F50 */
extern void (SETUP_FAR * SETUP_FAR setup_error_save)(int,int,int,unsigned int,void SETUP_FAR *); /* DS:0F2C */
extern void (SETUP_FAR * SETUP_FAR setup_error_restore)(int,int,int,unsigned int,void SETUP_FAR *); /* DS:0E98 */
extern int setup_error_drive; /* DS:1D00 */
extern const char SETUP_FAR *setup_error_drive_format,*setup_error_escape_text; /* DS:03CA, 03B2 */
extern int setup_error_enabled; /* DS:08E7 */
extern const char SETUP_FAR *setup_error_open_failure_format,*setup_error_io_failure_format; /* DS:03CE, 03D2 */
extern char setup_error_exit_flag; /* DS:0DA2 */
void SETUP_FAR setup_error_adjust(int); /* 0D46:0008 */
int SETUP_FAR setup_error_display(int,const char SETUP_FAR *); /* 0D46:0064 */
int SETUP_FAR setup_error_handler(int,const char SETUP_FAR *); /* 0D46:0291 */
int SETUP_FAR setup_error_open_failure(int,const char SETUP_FAR *); /* 0D46:02C2 */
int SETUP_FAR setup_error_io_failure(int,const char SETUP_FAR *); /* 0D46:02F5 */
int SETUP_FAR setup_geometry_select(int); /* 0DB7:013F */
int SETUP_FAR setup_overlay_set_setting(int); /* 0ACF:000A */
void SETUP_FAR setup_geometry_clear(void); /* 0DB7:0242 */
void SETUP_FAR setup_border_draw(int,int,int,int,int); /* 088D:0007 */
void SETUP_FAR setup_geometry_print(const char SETUP_FAR *,...); /* 0DB7:02BE */
int SETUP_FAR setup_file_archive_drive(const char SETUP_FAR *); /* 0895:175D */
void SETUP_FAR setup_1235_0131(void); /* 1235:0131 */
void SETUP_FAR setup_1235_0163(void); /* 1235:0163 */
void SETUP_FAR setup_10d2_073d(void); /* 10D2:073D */
void SETUP_FAR exit(int); /* 0000:035B, of the Borland library */
#endif
