#ifndef DUNE2_SETUP_TERMINATION_H
#define DUNE2_SETUP_TERMINATION_H
#include "../layouts.h"
#include "../config.h"
/* Caller selects presentation: 0 write failure, 1 menu exit, 2 welcome ESC.
 * All paths terminate through exit(0); these are not DOS exit status values.
 */
void SETUP_FAR setup_ui_terminate(int presentation);
/* DOS REGS layout; unsigned short is the 16-bit machine word. */

extern union setup_termination_regs setup_termination_registers; /* DS:1A7C */
void SETUP_FAR setup_screen_clear_row(int); /* 06D8:0083 */
void SETUP_FAR setup_screen_attribute(unsigned char); /* 06D8:028B */
void SETUP_FAR setup_screen_print(const char SETUP_FAR *); /* 06D8:002C */
char SETUP_FAR * SETUP_FAR setup_ui_text(unsigned int); /* 0450:132E */
int SETUP_FAR setup_key_read(void); /* 10D2:07F8 */
void SETUP_FAR setup_file_cleanup(void); /* 0B46:0003 */
#endif
