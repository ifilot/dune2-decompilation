#ifndef SETUP_PROJECT_FILES_H
#define SETUP_PROJECT_FILES_H
#include "layouts.h"

#include "abi.h"
#include "config.h"

/* Files on disk, in archives and in extended memory; the routines are
 * described in files.c. */
/* config.c writes DUNE.CFG with these three. */
int SETUP_FAR setup_file_open(const char SETUP_FAR *name, int mode);
long SETUP_FAR setup_file_write(int handle, const void SETUP_FAR *buffer,
                               long size);
void SETUP_FAR setup_file_close(int handle);

/* config.c reads DUNE.CFG with the DOS calls of the Borland library, past the
 * routines above. The other declarations are for reading this source with
 * another compiler; there they have to be supplied, with the arguments of
 * DOS. */
#ifdef __BORLANDC__
#include <io.h>
#include <fcntl.h>
#define setup_dos_open open
#define setup_dos_read read
#define setup_dos_close close
#else
int setup_dos_open(const char *name, int flags, ...);
int setup_dos_read(int handle, void *buffer, unsigned int size);
int setup_dos_close(int handle);
#endif

/* The open files, the known files (layouts.h), and the routine that reports
 * an error. It returns 0 to give up, else the operation is tried again. */

extern struct setup_file_slot SETUP_FAR setup_file_slots[20];
extern struct setup_file_catalogue_entry SETUP_FAR setup_file_catalogue[];
extern int (SETUP_FAR *setup_file_error_handler)(int code,
                                               const char SETUP_FAR *context);
void SETUP_FAR setup_file_cleanup(void);

int SETUP_FAR setup_file_validate(int handle, int error,
                                const char SETUP_FAR *context);
int SETUP_FAR setup_file_catalogue_find(const char SETUP_FAR *name);
int SETUP_FAR setup_file_retry(int error, char SETUP_FAR *name);
void SETUP_FAR setup_file_fatal(int error, const char SETUP_FAR *context);

/* Counts the DOS calls and file services under way; not 0 while one runs. */
extern char setup_file_activity;
int SETUP_FAR setup_file_dos_close(int descriptor);
unsigned int SETUP_FAR setup_file_dos_write(int descriptor,
                                    const void SETUP_FAR *buffer,
                                    unsigned int count);
void SETUP_FAR setup_memory_free(void SETUP_FAR *buffer);
int SETUP_FAR setup_pool_is_token(const void SETUP_FAR *buffer);
long SETUP_FAR setup_memory_largest_block(void);
void SETUP_FAR * SETUP_FAR setup_memory_allocate(unsigned long size, int mode);
void SETUP_FAR setup_memory_copy(const void SETUP_FAR *source,
                             void SETUP_FAR *destination, long size);
const void SETUP_FAR * SETUP_FAR setup_memory_normalize_pointer(const void SETUP_FAR *pointer);

int SETUP_FAR setup_file_descriptor(int handle);

long SETUP_FAR setup_file_dos_seek(int descriptor, long position, int origin);
int SETUP_FAR setup_file_dos_open(const char SETUP_FAR *name,
                            int flags, int permissions);
long SETUP_FAR setup_0895_0aef(int handle, void SETUP_FAR *buffer, long size);
long SETUP_FAR setup_0895_120a(int handle, long position, int origin);
unsigned long SETUP_FAR setup_file_length(int handle);
int SETUP_FAR setup_file_check_with_retry(const char SETUP_FAR *name);
int SETUP_FAR setup_file_find_drive(const char SETUP_FAR *name);
unsigned long SETUP_FAR setup_pool_largest_free(int mode);
void SETUP_FAR * SETUP_FAR setup_pool_allocate(unsigned long size, int mode);

#ifndef __BORLANDC__
long setup_dos_seek(int descriptor, long position, int origin);
#else
#define setup_dos_seek lseek
#endif

/* Drives count from 0 for A:, but setup_file_found_drive and the result of
 * setup_file_find_drive are one higher, with 0 or -1 for none. */
extern char setup_file_search_drives;
extern int setup_file_found_drive;
extern char setup_file_highest_drive;

/* Whether setup_file_initialize loads files into extended memory, and the
 * text it shows before. */
extern unsigned char setup_file_preload_enabled;
extern const char SETUP_FAR *setup_file_preload_text;
int SETUP_FAR setup_100d_0031(int drive);
int SETUP_FAR setup_file_getdisk(void);
int SETUP_FAR setup_file_setdisk(int drive);
int SETUP_FAR setup_file_unlink(const char SETUP_FAR *name);
int SETUP_FAR setup_file_available_slots(void);
unsigned long SETUP_FAR setup_file_preload_capacity(unsigned long limit);
int SETUP_FAR setup_file_archive_drive(const char SETUP_FAR *name);
int SETUP_FAR setup_file_set_search_drives(int enabled);
long SETUP_FAR setup_file_zero_long(void);
int SETUP_FAR setup_file_remove(const char SETUP_FAR *name);
int SETUP_FAR setup_file_create(const char SETUP_FAR *name);
void SETUP_FAR setup_file_initialize(void);
int SETUP_FAR setup_file_release(const char SETUP_FAR *name);
void SETUP_FAR setup_file_noop(void);

unsigned int SETUP_FAR setup_file_dos_read(int descriptor,
                                    void SETUP_FAR *buffer,
                                    unsigned int count);
unsigned long SETUP_FAR setup_file_read(int handle, void SETUP_FAR *buffer,
                                       unsigned long size);

long SETUP_FAR setup_file_seek(int handle, long position, int origin);

int SETUP_FAR setup_file_force_preload(const char SETUP_FAR *name); /* 0895:1BB4 */
int SETUP_FAR setup_file_resize(int handle, long size); /* 0895:1C4D */

/* Stubs that take any arguments and return 0. */
int SETUP_FAR setup_0894_0006();
int SETUP_FAR setup_0894_000f();

#endif
