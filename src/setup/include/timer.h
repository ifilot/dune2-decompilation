#ifndef DUNE2_SETUP_TIMER_H
#define DUNE2_SETUP_TIMER_H
#include "../config.h"
extern int setup_disk_error;
extern volatile unsigned long setup_timer_countdown;
extern int setup_retrace_status;
int SETUP_FAR setup_12ab_000c(void);
/* Borland harderr callback ABI. Only error is consumed; hardretn terminates
 * the critical-error path before a callback return value is required. */
int SETUP_FAR setup_disk_error_handler(int error, int ax, int bp, int si);
void SETUP_FAR setup_disk_error_install(void);
void SETUP_FAR setup_retrace_sample(void);
#endif
