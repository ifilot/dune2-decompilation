#ifndef SETUP_PROJECT_LAYOUTS_H
#define SETUP_PROJECT_LAYOUTS_H

#include "abi.h"

/* Shared DOS record views. These describe proven accesses and layouts;
 * they do not claim original source names or host-compatible pointer sizes. */

struct setup_file_slot {
    int available;
    int descriptor;
    long position;
    int catalogue_index;
    int mode;
    const char SETUP_FAR *name;
};

struct setup_file_catalogue_entry {
    char SETUP_FAR *name;
    unsigned long size;
    unsigned char SETUP_FAR *buffer;
    unsigned long archive_position;
    signed char archive_index;
    unsigned char unused;
    unsigned char flags;
};

struct setup_device {
    int value;
    const char SETUP_FAR *label;
};

#ifdef __BORLANDC__
#include <dos.h>
#define setup_termination_regs REGS
#else
union setup_termination_regs {
    struct { unsigned short ax, bx, cx, dx, si, di, cflag, flags; } x;
    struct { unsigned char al, ah, bl, bh, cl, ch, dl, dh; } h;
};
#endif

struct setup_geometry_window {
    int x,y,width;
    unsigned int height;
    int foreground,background;
    unsigned int cursor_x,cursor_y;
};

#ifdef __BORLANDC__
typedef char setup_file_slot_size[(sizeof(struct setup_file_slot) == 16) ? 1 : -1];
typedef char setup_catalogue_entry_size[(sizeof(struct setup_file_catalogue_entry) == 19) ? 1 : -1];
typedef char setup_device_size[(sizeof(struct setup_device) == 6) ? 1 : -1];
typedef char setup_registers_size[(sizeof(union setup_termination_regs) == 16) ? 1 : -1];
typedef char setup_geometry_window_size[(sizeof(struct setup_geometry_window) == 16) ? 1 : -1];
#endif

#endif
