/* Overlay settings and loading share one application interface. */
#include "../include/overlay.h"
#include "../include/memory_overlay.h"
#include <dos.h>
extern void far setup_0875_003f(void);

int SETUP_FAR setup_overlay_set_setting(int value)
{
    int old;
    old = setup_overlay_setting;
    setup_overlay_setting = value;
    return old;
}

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
