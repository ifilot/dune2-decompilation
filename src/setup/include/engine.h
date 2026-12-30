#ifndef DUNE2_SETUP_ENGINE_H
#define DUNE2_SETUP_ENGINE_H
#include "../config.h"

#ifdef __BORLANDC__
#define SETUP_CLEANUP_INTERRUPT interrupt
#else
#define SETUP_CLEANUP_INTERRUPT
#endif

/* Engine startup, cleanup, and INT 3Fh share these original DS values. */
extern unsigned char setup_cleanup_file_flag; /* DS:0DA2 */
extern void (SETUP_FAR *setup_cleanup_hook)(void); /* DS:08BC */
extern int setup_cleanup_original_mode; /* DS:0DB0 */
extern const char SETUP_FAR *setup_cleanup_heap_error; /* DS:0376 */
extern void (SETUP_CLEANUP_INTERRUPT SETUP_FAR *setup_cleanup_vector)(void); /* DS:1D02 */

extern int SETUP_FAR setup_engine_overlay_handle; /* 12B1:0000 */
extern char setup_engine_overlay_path[80]; /* DS:1B6A */
extern char setup_engine_source_directory[]; /* DS:1C76 */
extern const unsigned char setup_engine_vector_patch[9]; /* DS:0DA3 */
extern const char setup_engine_slash_init[]; /* DS:0DAC */
extern const char setup_engine_slash_handler[]; /* DS:0DAE */
extern const char SETUP_FAR *setup_engine_manager_error; /* DS:03D6 */
extern const char SETUP_FAR *setup_engine_source_error; /* DS:03DA */
extern const char SETUP_FAR *setup_engine_memory_error; /* DS:03DE */
extern const char SETUP_FAR *setup_engine_program_name; /* DS:0286 */
extern char setup_file_activity; /* DS:1B64, modulo-256 nesting counter */
extern int (SETUP_FAR *setup_file_error_handler)(int,const char SETUP_FAR *);

/* Public lifecycle entry points. */
int SETUP_FAR setup_engine_initialize(const char SETUP_FAR *overlay_name,
                                      long minimum_memory,
                                      unsigned long extended_memory_bytes,
                                      int flag);
void SETUP_CLEANUP_INTERRUPT SETUP_FAR setup_engine_int3f(void);
void SETUP_FAR setup_file_cleanup(void);

/* External lifecycle services, named after their actual providers. */
void SETUP_FAR setup_file_noop(void);
void SETUP_FAR setup_driver_shutdown(void);
void SETUP_FAR setup_109b_02bd(void);
void SETUP_FAR setup_128e_0003(void);
void SETUP_FAR setup_10d2_0f78(void);
int SETUP_FAR setup_bios_mode_query(void);
void SETUP_FAR setup_bios_mode_select(int index);
void SETUP_FAR setup_pool_shutdown(void);

void SETUP_FAR setup_disk_error_install(void);
void SETUP_FAR setup_drive_initialize(void);
int SETUP_FAR setup_pool_initialize(unsigned long requested_bytes);
void SETUP_FAR setup_10d2_096f(void);
void SETUP_FAR setup_128e_0002(void);
int SETUP_FAR setup_0894_0006(int,int,int);
int SETUP_FAR setup_0894_000f(long,long);
int SETUP_FAR setup_file_find_drive(const char SETUP_FAR *name);
void SETUP_FAR setup_file_initialize(void);
void SETUP_FAR setup_dos_text_print(const char SETUP_FAR *text);
long SETUP_FAR setup_memory_largest_block(void);

#endif
