/* File errors: the window that shows one and waits for a key, and the plain
 * forms for a program without graphics.
 *
 * Segment 0D46, 0008..032A. The game has the same unit in
 * src/dune2/engine/files/fileerr.c.
 *
 * setup_file_retry and setup_file_fatal (files.c) call the handler in
 * setup_file_error_handler with the number of the error, which is the
 * index of its text in setup_error_formats, and the name of the file.
 * SETUP uses setup_error_io_failure from beginning to end: any file error
 * prints a line and ends the program. The window needs the graphics driver
 * and is not used. */
#include <stdio.h>
#include "../include/errors.h"
#include "../include/font.h"
#include "../include/termination.h"
extern unsigned long SETUP_FAR setup_memory_largest_block(void);
extern void SETUP_FAR * SETUP_FAR setup_memory_allocate(unsigned long,int);
extern void SETUP_FAR setup_memory_free(void SETUP_FAR *);

/* [0D46:0008] Make the error window larger by `amount` times 8 pixels on each
 * of its four sides, or smaller if `amount` is negative, and put the text
 * cursor at its top left. */
void SETUP_FAR setup_error_adjust(int amount)
{
    setup_error_windows[setup_error_window_index].x-=amount;
    setup_error_windows[setup_error_window_index].y-=amount<<3;
    setup_error_windows[setup_error_window_index].width+=amount<<1;
    setup_error_windows[setup_error_window_index].height+=amount<<4;
    setup_geometry_select(setup_error_window_index);
    setup_error_reset_b=setup_error_reset_a=0;
}

/* [0D46:0064] Show an error and wait for a key: Escape ends the program, any
 * other key returns 1. The part of the screen under the window is saved if
 * there is memory for it and restored at the end.
 *
 * ORIGINAL: without that memory the window stays on the screen.
 * ORIGINAL: for a file that is not listed in the catalogue
 * setup_file_archive_drive gives -1, and the user is asked for disk 0. */
int SETUP_FAR setup_error_display(int kind,const char SETUP_FAR *filename)
{
    int old_screen,key,x,y,width,right,bottom;
    const char SETUP_FAR *format;
    unsigned char SETUP_FAR *old_font;
    char drive[4];
    int old_mode;
    unsigned int allocated=0;
    unsigned int height;
    setup_1235_0131();
    format=setup_error_formats[kind];
    old_mode=setup_overlay_set_setting(0);
    old_screen=setup_geometry_select(setup_error_screen);
    old_font=setup_font_bind(setup_error_font);
    x=setup_error_x<<3;
    y=setup_error_y;
    width=setup_error_width<<3;
    height=setup_error_height;
    right=x+width-1;
    bottom=y+height-1;
    if(setup_error_backing==0) {
        allocated=setup_error_backing_size(setup_error_width,height);
        if((long)setup_memory_largest_block()>=allocated)setup_error_backing=setup_memory_allocate((unsigned long)allocated,0);
        else allocated=0;
    }
    if(setup_error_backing!=0)setup_error_save(setup_error_x,setup_error_y,setup_error_width,height,setup_error_backing);
    setup_geometry_clear();
    setup_border_draw(x,y,right,bottom,15);
    setup_error_adjust(-1);
    setup_error_drive=setup_file_archive_drive(filename);
    setup_geometry_print(format,filename);
    if(kind==2 || kind==0) {
        drive[0]=(char)setup_error_drive+'1';drive[1]=0;
        setup_geometry_print(setup_error_drive_format,drive,filename);
    }
    setup_10d2_073d();
    key=setup_key_read();
    if(key==27) {
        setup_geometry_clear();
        setup_geometry_print(setup_error_escape_text);
        setup_key_read();
        setup_file_cleanup();
        exit(5);
    }
    setup_error_adjust(1);
    if(setup_error_backing!=0)setup_error_restore(setup_error_x,setup_error_y,setup_error_width,height,setup_error_backing);
    setup_geometry_select(old_screen);
    setup_font_bind(old_font);
    setup_overlay_set_setting(old_mode);
    if(allocated!=0) {setup_memory_free(setup_error_backing);setup_error_backing=0;}
    setup_1235_0163();
    return 1;
}

/* [0D46:0291] The handler for a program with graphics: setup_error_display on
 * the visible page. Returns 1, so the caller tries again. Nothing in the
 * program calls it. */
int SETUP_FAR setup_error_handler(int kind,const char SETUP_FAR *filename)
{
    int enabled=setup_error_enabled;
    setup_error_enabled=0;
    setup_error_display(kind,filename);
    setup_error_enabled=enabled;
    return 1;
}

/* [0D46:02C2] Print that a file cannot be opened and end the program. main
 * stores its address, but nothing calls it. */
int SETUP_FAR setup_error_open_failure(int kind,const char SETUP_FAR *filename)
{
    printf(setup_error_open_failure_format,filename);
    setup_error_exit_flag=0;
    setup_file_cleanup();exit(5);
    return 0;
}

/* [0D46:02F5] Print the name of the file and the number of the error and end
 * the program with exit code 5. It does not return, so no file routine sees
 * the result of a failed attempt. */
int SETUP_FAR setup_error_io_failure(int kind,const char SETUP_FAR *filename)
{
    printf(setup_error_io_failure_format,filename,kind);
    setup_error_exit_flag=0;
    setup_file_cleanup();exit(5);
    return 0;
}
