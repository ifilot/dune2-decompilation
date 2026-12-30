#ifndef DUNE2_SETUP_FONT_H
#define DUNE2_SETUP_FONT_H
#include "../config.h"
extern unsigned char SETUP_FAR *setup_width_table; /* DS08C8 */
extern int setup_width_base; /* DS08C2 */
extern const char SETUP_FAR *setup_width_memory_message; /* DS036E */
extern const char SETUP_FAR *setup_width_alloc_message; /* DS0372 */
int SETUP_FAR setup_character_width(unsigned char); /* 0A5E:000D */
int SETUP_FAR setup_string_width(const char SETUP_FAR *); /* 0A5E:0033 */
int SETUP_FAR setup_width_memory_failure(void); /* 0A5E:0072 */
int SETUP_FAR setup_application_retry_default(void); /* 0A5E:00A8 */
int SETUP_FAR setup_key_read(void);
void SETUP_FAR setup_file_cleanup(void);

extern unsigned char SETUP_FAR *setup_font_current; /* DS1CDB */
extern signed char setup_font_width,setup_font_height; /* DS08C6/08C7 */
extern int setup_font_screen_width; /* DS1C17 */
extern unsigned int setup_font_screen_height; /* DS1C19 */
extern unsigned int setup_font_rows; /* DS09B5 */
extern int setup_font_columns,setup_font_pixels; /* DS09B7/09B9 */
extern void (SETUP_FAR * SETUP_FAR setup_font_callback)(void); /* DS0EBC, far storage */
unsigned char SETUP_FAR * SETUP_FAR setup_font_bind(unsigned char SETUP_FAR *); /* 0B4F:000B */
void SETUP_FAR setup_bios_mode_select(int);
void SETUP_FAR setup_dos_text_print(const char SETUP_FAR *);
#endif
