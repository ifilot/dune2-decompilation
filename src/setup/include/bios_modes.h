#ifndef DUNE2_SETUP_BIOS_MODES_H
#define DUNE2_SETUP_BIOS_MODES_H
#include "../config.h"
#include <dos.h>

/* platform/bios_modes.c: the registers of the BIOS calls, the normal mode,
 * and the mode of each kind of display. */
extern union REGS setup_bios_mode_input, setup_bios_mode_output;
extern unsigned int setup_bios_mode_default;
extern unsigned int setup_bios_mode_table[];
int SETUP_FAR setup_bios_mode_query(void);
void SETUP_FAR setup_bios_mode_select(int index);
#endif
