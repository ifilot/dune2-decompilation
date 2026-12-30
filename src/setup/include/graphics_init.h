#ifndef DUNE2_SETUP_GRAPHICS_INIT_H
#define DUNE2_SETUP_GRAPHICS_INIT_H
#include "../config.h"

/* graphics/initialize.c. The segments and capacities of the page buffers have
 * 16 entries each. The addresses are those of the data segment. */
extern const char SETUP_FAR *setup_graphics_driver_names[]; /* DS:0A08 */
extern unsigned char setup_graphics_driver_state[]; /* DS:0E74 */
extern const char SETUP_FAR *setup_graphics_driver_error; /* DS:037A */
extern const char SETUP_FAR *setup_graphics_font_error; /* DS:037E */
extern char setup_graphics_error_buffer[]; /* DS:1C21 */
extern const char setup_graphics_capacity_error[]; /* DS:0A5C */
extern unsigned long setup_resource_capacities[]; /* DS:0929, paired entries */
extern unsigned int setup_resource_segments[]; /* DS:08E9, paired entries */
extern unsigned int setup_graphics_allocation_flags[]; /* DS:1BD5 */
extern void (SETUP_FAR * SETUP_FAR setup_graphics_driver_initialize)(void); /* 12C6:0EAC */
extern unsigned char SETUP_FAR *setup_graphics_font; /* DS:1CD7 */
extern unsigned char SETUP_FAR *setup_graphics_palette; /* DS:1C72 */
extern const unsigned char setup_graphics_colors2[16]; /* DS:09E8 */
extern const unsigned char setup_graphics_colors4[16]; /* DS:09F8 */
int SETUP_FAR setup_graphics_initialize(int mode,const char SETUP_FAR *font,int contiguous);
void SETUP_FAR setup_109b_0224(void);
void SETUP_FAR setup_10d2_073d(void);
int SETUP_FAR setup_key_read(void);
int SETUP_FAR setup_geometry_select(int value);
void SETUP_FAR setup_file_cleanup(void);
unsigned char SETUP_FAR * SETUP_FAR setup_prefixed_resource_load(const char SETUP_FAR *name);
unsigned char SETUP_FAR * SETUP_FAR setup_font_bind(unsigned char SETUP_FAR *font);
#endif
