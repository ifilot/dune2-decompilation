#ifndef DUNE2_SETUP_TIMER_H
#define DUNE2_SETUP_TIMER_H
#include "../config.h"

/* resources/timing.c and resources/sample.c. setup_disk_error is the last
 * critical error of DOS. setup_timer_countdown is counted down by the clock
 * (platform/clock.asm). setup_12ab_000c reads the retrace bit
 * (platform/retrace.asm). */
extern int setup_disk_error;
extern volatile unsigned long setup_timer_countdown;
extern int setup_retrace_status;
int SETUP_FAR setup_12ab_000c(void);
/* The arguments are those that harderr of the Borland library gives; only the
 * first is used. */
int SETUP_FAR setup_disk_error_handler(int error, int ax, int bp, int si);
void SETUP_FAR setup_disk_error_install(void);
void SETUP_FAR setup_retrace_sample(void);
#endif
