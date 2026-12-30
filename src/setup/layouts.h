#ifndef SETUP_PROJECT_LAYOUTS_H
#define SETUP_PROJECT_LAYOUTS_H

#include "abi.h"

/* Records that several files share. The sizes at the end hold for the Borland
 * compiler, which does not align members. */

/* An open file; a handle is an index into the table of these.
 *   available         1: the slot is free
 *   descriptor        handle of DOS; 0 if the file is held in memory
 *   position          of the next read or write
 *   catalogue_index   row in the catalogue, -1 if the file is not listed
 *   mode              1 read, 2 write, 3 both
 *   name              the name in that row; null if not listed */
struct setup_file_slot {
    int available;
    int descriptor;
    long position;
    int catalogue_index;
    int mode;
    const char SETUP_FAR *name;
};

/* A file the program knows.
 *   name              an empty string ends the table
 *   size              0 while it is not known
 *   buffer            its copy in extended memory, or that of the archive
 *                     it is in; null if there is none
 *   archive_position  of its first byte, for a member of an archive
 *   archive_index     row of its archive; for a file that is no member the
 *                     number of the disk it is on
 *   flags             1   the list of this archive has been read
 *                     2   as 4, and load it when the program starts
 *                     4   hold it in extended memory once it was opened
 *                     8   drop the copy when the file is closed
 *                     16  member of an archive */
struct setup_file_catalogue_entry {
    char SETUP_FAR *name;
    unsigned long size;
    unsigned char SETUP_FAR *buffer;
    unsigned long archive_position;
    signed char archive_index;
    unsigned char unused;
    unsigned char flags;
};

/* A line of a menu: the number that goes into DUNE.CFG and the text shown. */
struct setup_device {
    int value;
    const char SETUP_FAR *label;
};

/* The registers for a software interrupt (int86). */
#ifdef __BORLANDC__
#include <dos.h>
#define setup_termination_regs REGS
#else
union setup_termination_regs {
    struct { unsigned short ax, bx, cx, dx, si, di, cflag, flags; } x;
    struct { unsigned char al, ah, bl, bh, cl, ch, dl, dh; } h;
};
#endif

/* A text window (graphics/geometry.c). x and width count units of 8 pixels,
 * the rest is in pixels. */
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
