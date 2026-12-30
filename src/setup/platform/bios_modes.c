#include "../include/bios_modes.h"

int SETUP_FAR setup_bios_mode_query(void)
{
    setup_bios_mode_input.x.ax = 0x0F00;
    int86(0x10, &setup_bios_mode_input, &setup_bios_mode_output);
    return setup_bios_mode_output.x.ax & 0xFF;
}

void SETUP_FAR setup_bios_mode_select(int selection)
{
    register int index = selection;
    setup_bios_mode_input.x.ax = index < 9
        ? setup_bios_mode_table[index] : setup_bios_mode_default;
    /* The second lookup is unconditional, even when selection is >=9.
     * Signed negative indices are likewise unchecked in the original. */
    if (setup_bios_mode_table[index] != setup_bios_mode_default)
        int86(0x10, &setup_bios_mode_input, &setup_bios_mode_output);
}
