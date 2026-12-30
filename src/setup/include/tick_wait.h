#ifndef DUNE2_SETUP_TICK_WAIT_H
#define DUNE2_SETUP_TICK_WAIT_H
#include "../config.h"
#include "retrace.h"
extern volatile unsigned long setup_palette_ticks; /* DS15F8, existing alias */
extern int setup_tick_parameter; /* DS1C1F */
void SETUP_FAR setup_driver_callback_delay(int count); /* 0875:0000 */
void SETUP_FAR setup_0875_003f(void);
#endif
