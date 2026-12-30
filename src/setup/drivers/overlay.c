/* The start of the graphics driver, a DOS overlay file, and a small routine
 * for the page that is drawn to.
 *
 * Segments 0ACF (000A..0024) and 0AD1 (0005..00DC).
 *
 * SETUP starts no graphics driver (graphics/initialize.c); setup_overlay_load
 * is not reached. The game has the driver in its program file
 * (src/dune2/engine/video/gfxstart.c). */
#include "../include/overlay.h"
#include "../include/memory_overlay.h"
#include <dos.h>
extern void far setup_0875_003f(void);

/* [0ACF:000A] Select the page to draw to, 0 for the screen; returns the page
 * that was selected. */
int SETUP_FAR setup_overlay_set_setting(int value)
{
    int old;
    old = setup_overlay_setting;
    setup_overlay_setting = value;
    return old;
}

/* [0AD1:0005] Load a graphics driver and start it. Returns 1, or 0 if the
 * file is missing or DOS could not load it.
 *
 *   name       the driver file
 *   argument   the block that its second entry gets
 *
 * DOS loads the file into a block of 64000 bytes (service 4B03h, load
 * overlay). Its first byte is called with 3Fh and the segment of
 * setup_0875_003f; it returns an address. The segment part of that is the
 * size it needs, in units of 16 bytes, to which the block is cut down; the
 * offset part is its second entry, which is called with `argument`. At the
 * end setup_overlay_loaded_flag becomes the opposite of
 * setup_overlay_input_flag.
 *
 * DEFECT: the block is not released when DOS reports an error, and its
 * allocation is not tested. */
int SETUP_FAR setup_overlay_load(const char SETUP_FAR *name, const void SETUP_FAR *argument)
{
    void SETUP_FAR *entry;
    void SETUP_FAR *buffer;
    struct SREGS segments;
    struct {unsigned segment, relocation;} parameters;
    union REGS registers;
    if (!setup_file_find_drive(name)) return 0;
    buffer = setup_memory_allocate(64000L, 32);
    parameters.segment = FP_SEG(buffer);
    parameters.relocation = 0;
    registers.x.ax = 0x4b03;
    registers.x.bx = FP_OFF(&parameters);
    segments.es = FP_SEG(&parameters);
    registers.x.dx = FP_OFF(name);
    segments.ds = FP_SEG(name);
    intdosx(&registers, &registers, &segments);
    if (registers.x.cflag) return 0;
    entry = ((void SETUP_FAR *(SETUP_FAR *)(int,int))buffer)(0x3f,(unsigned int)FP_SEG(setup_0875_003f));
    buffer = setup_memory_reallocate(buffer, (unsigned long)(FP_SEG(entry) << 4));
    ((void (SETUP_FAR *)(const void SETUP_FAR *))MK_FP(FP_SEG(buffer),FP_OFF(entry)))(argument);
    setup_overlay_loaded_flag = !setup_overlay_input_flag;
    return 1;
}
