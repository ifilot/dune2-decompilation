/* Finds which state of the display retrace bit is the common one.
 *
 * Segment 0A70, 000B..0049. The game has it in
 * src/dune2/engine/time/retrchk.c. */
#include "../include/timer.h"
#ifdef __BORLANDC__
#include <dos.h>
#else
void harderr(int (*handler)());
void hardretn(int result);
#endif

/* [0A70:000B] Read the retrace bit over and over for 15 timer ticks and count
 * how often it is set. setup_retrace_status becomes 1 if it was set more
 * often than clear, else 0.
 *
 * ORIGINAL: both counts are signed 16-bit numbers and are not guarded against
 * wrapping. */
void SETUP_FAR setup_retrace_sample(void)
{
    register int failures;
    register int successes;
    failures = successes = 0;
    setup_timer_countdown = 15L;
    do {
        if (setup_12ab_000c())
            successes++;
        else
            failures++;
    } while (setup_timer_countdown);
    setup_retrace_status = successes > failures;
}
