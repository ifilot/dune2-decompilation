/* Two waits: for a number of timer ticks and for the display retrace.
 *
 * Segment 0875, 0000..004D. The game has them in
 * src/dune2/engine/time/delay.c. */
#include "../include/tick_wait.h"

/* [0875:0000] Wait `count` times until the tick count has passed the value it
 * had at the start of that turn plus one: up to 2 ticks for the first turn
 * and 2 for each one after it.
 *
 * ORIGINAL: a negative count is not refused; it counts down through the 16
 * bits and so waits about 64K times. */
void SETUP_FAR setup_driver_callback_delay(int count)
{
    unsigned long target;
    register int remaining = count;
    while (remaining--) {
        target = setup_palette_ticks + 1;
        while (target >= setup_palette_ticks) { }
    }
}

/* [0875:003F] Wait until the retrace bit changes to the state given by
 * setup_tick_parameter. The graphics driver gets the address of this
 * routine. */
void SETUP_FAR setup_0875_003f(void)
{
    setup_retrace_wait(setup_tick_parameter);
}
