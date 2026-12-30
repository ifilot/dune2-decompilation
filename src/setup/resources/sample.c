#include "../include/timer.h"
#ifdef __BORLANDC__
#include <dos.h>
#else
void harderr(int (*handler)());
void hardretn(int result);
#endif

/* 0A6E:002B..006A. Sample while the timer countdown remains nonzero. */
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
