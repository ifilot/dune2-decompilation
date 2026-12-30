#ifndef DUNE2_SETUP_RETRACE_H
#define DUNE2_SETUP_RETRACE_H
#include "../config.h"
int SETUP_FAR setup_12ab_000c(void); /* sample03DA bit3; AX0/8, DX03DA */
void SETUP_FAR setup_retrace_wait(unsigned int phase); /* 12AB:0015, phase&1 */
#endif
