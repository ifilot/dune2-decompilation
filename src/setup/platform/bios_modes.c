/* The video mode of the BIOS (interrupt 10h): reading and setting it.
 *
 * Segment 0DB1, 0000..006B. The game has it in
 * src/dune2/engine/video/vidmode.c. */
#include "../include/bios_modes.h"

/* [0DB1:0000] The current video mode (service 0Fh). */
int SETUP_FAR setup_bios_mode_query(void)
{
    setup_bios_mode_input.x.ax = 0x0F00;
    int86(0x10, &setup_bios_mode_input, &setup_bios_mode_output);
    return setup_bios_mode_output.x.ax & 0xFF;
}

/* [0DB1:0029] Set the video mode of a kind of display (service 0).
 * `selection` is 0..8, as for setup_graphics_initialize; 9 or more stands for
 * the mode in setup_bios_mode_default. Nothing is done if the table entry
 * equals that mode.
 *
 * ORIGINAL: that test reads the table also for 9 or more, and a negative
 * number is not checked. */
void SETUP_FAR setup_bios_mode_select(int selection)
{
    register int index = selection;
    setup_bios_mode_input.x.ax = index < 9
        ? setup_bios_mode_table[index] : setup_bios_mode_default;
    /* See ORIGINAL above. */
    if (setup_bios_mode_table[index] != setup_bios_mode_default)
        int86(0x10, &setup_bios_mode_input, &setup_bios_mode_output);
}
