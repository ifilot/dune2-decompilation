/* As memory.h, but some routines have their address as name here.
 * graphics/initialize.c includes this one. */
#ifndef DUNE2_SETUP_MEMORY_H
#define DUNE2_SETUP_MEMORY_H
#include "../config.h"

/* The heap; see memory.h. */
extern unsigned long setup_memory_low_water;
extern unsigned long setup_memory_peak_used;
extern unsigned long setup_memory_initial_capacity;
extern int (SETUP_FAR *setup_memory_retry)(void);
extern int setup_memory_allocation_count;
extern const char SETUP_FAR *setup_memory_heap_error;

void SETUP_FAR * SETUP_FAR setup_memory_allocate(unsigned long size, int mode);
void SETUP_FAR setup_memory_free(void SETUP_FAR *buffer);
void SETUP_FAR * SETUP_FAR setup_memory_reallocate(void SETUP_FAR *buffer, unsigned long size);
long SETUP_FAR setup_memory_largest_block(void);
unsigned long SETUP_FAR setup_memory_total_free(void);
extern int setup_interpolation_initialize;
extern int SETUP_FAR *setup_interpolation_error;
extern int SETUP_FAR *setup_interpolation_delta;
extern int SETUP_FAR *setup_interpolation_step;
extern int setup_interpolation_maximum;
extern int setup_interpolation_remaining;
extern const char setup_numeric_digits[];
extern int setup_memory_file_error;
int SETUP_FAR setup_memory_interpolate(int SETUP_FAR *values, const int SETUP_FAR *target, int count);
long SETUP_FAR setup_memory_parse_number(char SETUP_FAR *text, int base);
int SETUP_FAR setup_memory_file_error_get(void);
long SETUP_FAR setup_memory_file_size(const char SETUP_FAR *name);
void SETUP_FAR * SETUP_FAR setup_memory_file_load(const char SETUP_FAR *name, void SETUP_FAR *buffer);
void SETUP_FAR * SETUP_FAR setup_memory_file_load_aligned(const char SETUP_FAR *name);
int SETUP_FAR setup_memory_file_save(const char SETUP_FAR *name, const void SETUP_FAR *buffer, unsigned long size);
int SETUP_FAR setup_memory_file_append(const char SETUP_FAR *name, const void SETUP_FAR *buffer, unsigned long size);
void SETUP_FAR * SETUP_FAR setup_0817_007b(const void SETUP_FAR *pointer, unsigned long displacement);

/* Extended memory, pointers, and the way out after an error. */
void SETUP_FAR * SETUP_FAR setup_pool_allocate(unsigned long size, int flags);
int SETUP_FAR setup_pool_is_token(const void SETUP_FAR *buffer);
void SETUP_FAR setup_pool_release(void SETUP_FAR *buffer);
const void SETUP_FAR * SETUP_FAR setup_memory_normalize_pointer(const void SETUP_FAR *pointer);
void SETUP_FAR setup_0b46_0003(void);
void SETUP_FAR setup_dos_text_print(const char SETUP_FAR *message);
void SETUP_FAR setup_10d2_07f8(void);
void SETUP_FAR setup_bios_mode_select(int code);
#endif
