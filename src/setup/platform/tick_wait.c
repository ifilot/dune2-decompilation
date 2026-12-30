#include "../include/tick_wait.h"
/* Wait until ticks is strictly greater than ticks-at-start plus one.
 * The unsigned >= comparison and count-- wrap are original behavior. */
void SETUP_FAR setup_driver_callback_delay(int count)
{
    unsigned long target;
    register int remaining = count;
    while (remaining--) {
        target = setup_palette_ticks + 1;
        while (target >= setup_palette_ticks) { }
    }
}
void SETUP_FAR setup_0875_003f(void)
{
    setup_retrace_wait(setup_tick_parameter);
}
