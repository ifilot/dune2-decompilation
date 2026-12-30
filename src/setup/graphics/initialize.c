/* The start of the graphics: video mode, driver, page buffers, font and
 * palette.
 *
 * Segment 0B05, 0005..0412. The game has the same routine in
 * src/dune2/engine/video/gfxinit.c. */
#include "../include/graphics_init.h"
#include "../include/memory_initialize.h"
#include "../include/overlay.h"
#include "../include/palette.h"
#include "../include/timer.h"
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <dos.h>

/* [0B05:0005] Set up the graphics for one kind of display.
 *
 *   mode        0 CGA, 1 TGA, 2 EGA, 3 MGA, 4 VGA, 5 XGA, 6 YGA: the row in
 *               the table of drivers. 8: keep the screen as it is
 *   font        file name of the default font, or null for none
 *   contiguous  nonzero takes all page buffers in one allocation
 *   returns     1, or 0 after a message if the driver or the font did not
 *               load
 *
 * It also seeds rand() with the time and selects window 0. For all modes but
 * 8 it starts the mouse.
 *
 * SETUP calls it with 8, without a font and with all page sizes 0. So it only
 * allocates the palette, measures the retrace, seeds rand() and selects the
 * window, and always returns 1.
 *
 * setup_resource_capacities of the odd slots 3..15 gives the sizes of the
 * buffers to allocate; an even and the odd slot after it form a pair. Slot 0
 * is video memory. For some kinds of display further slots are pointed at
 * video memory.
 *
 * ORIGINAL: allocations are not checked, and mode indexes the table of driver
 * names without a test. */
int SETUP_FAR setup_graphics_initialize(register int mode,const char SETUP_FAR *font,int contiguous)
{
    unsigned long total;
    unsigned char SETUP_FAR *buffer;
    unsigned long size;
    register int slot;
    switch(mode){
    case 0:break;
    case 1:break;
    case 2:break;
    case 3:memset(MK_FP(0xa000,0),0,64000U);break;
    case 4:break;
    case 5:break;
    }
    if(mode!=8){
        setup_bios_mode_select(mode);
        setup_109b_0224();
        if(!setup_overlay_load(setup_graphics_driver_names[mode],setup_graphics_driver_state)){
            setup_bios_mode_select(9);
            sprintf(setup_graphics_error_buffer,setup_graphics_driver_error,setup_graphics_driver_names[mode]);
            setup_dos_text_print(setup_graphics_error_buffer);
            setup_10d2_073d();
            setup_key_read();
            return 0;
        }
    }
    /* Allocate the page buffers: all in one block, which is then divided, or
     * each on its own. */
    if(contiguous){
        total=0;
        for(slot=2;slot<16;slot+=2){
            size=setup_resource_capacities[slot+1];
            size=(size+15UL)&0xfffffff0UL;
            if(size&0xff000000UL){
                setup_file_cleanup();
                setup_dos_text_print(setup_graphics_capacity_error);
                setup_key_read();
                exit(5);
            }
            setup_resource_capacities[slot+1]=size;
            setup_resource_capacities[slot]=size;
            total+=size;
        }
        buffer=setup_memory_allocate(total,setup_graphics_allocation_flags[2]|0x30);
        for(slot=2;slot<16;slot+=2){
            if(setup_resource_capacities[slot]){
                setup_resource_segments[slot+1]=FP_SEG(buffer);
                setup_resource_segments[slot]=FP_SEG(buffer);
                buffer=(unsigned char SETUP_FAR *)((unsigned char huge *)buffer+setup_resource_capacities[slot]);
                buffer=(unsigned char SETUP_FAR *)setup_memory_normalize_pointer(buffer);
            }
        }
    }else{
        for(slot=2;slot<16;slot+=2){
            if(setup_resource_capacities[slot+1] && slot){
                setup_resource_segments[slot+1]=FP_SEG(setup_memory_allocate(setup_resource_capacities[slot+1],setup_graphics_allocation_flags[slot]|0x20));
                setup_resource_segments[slot]=setup_resource_segments[slot+1];
            }
        }
    }
    /* The slots that are video memory. */
    switch(mode){
    case 0:case 1:setup_resource_segments[0]=setup_resource_segments[1]=0xb800;break;
    case 2:
        setup_resource_segments[0]=0xa000;
        setup_resource_segments[2]=0xa200;
        setup_resource_segments[4]=0xa400;
        setup_resource_segments[6]=0xa600;
        setup_resource_segments[8]=0xa800;
        setup_resource_segments[10]=0xaa00;
        setup_resource_segments[12]=0xac00;
        setup_resource_segments[14]=0xae00;break;
    case 4:case 5:
        setup_resource_segments[0]=0xa000;
        setup_resource_segments[2]=0xa400;
        setup_resource_segments[4]=0xa800;
        setup_resource_segments[6]=0xac00;break;
    case 3:case 6:setup_resource_segments[0]=setup_resource_segments[1]=0xa000;break;
    case 8:break;
    }
    if(mode!=8){
        setup_graphics_driver_initialize();
        if(font){
            setup_graphics_font=setup_prefixed_resource_load(font);
            if(!setup_graphics_font){
                setup_bios_mode_select(9);
                sprintf(setup_graphics_error_buffer,setup_graphics_font_error,font);
                setup_dos_text_print(setup_graphics_error_buffer);
                setup_key_read();
                return 0;
            }
            setup_font_bind(setup_graphics_font);
        }
    }
    setup_graphics_palette=setup_memory_allocate(768UL,16);
    /* The first colours of the palette. */
    switch(mode){
    case 5:
        memcpy(setup_graphics_palette,setup_graphics_colors4,16);
        setup_126e_0000(setup_graphics_palette,0,16);break;
    case 2:
        memcpy(setup_graphics_palette,setup_graphics_colors2,16);
        setup_126e_0000(setup_graphics_palette,0,16);break;
    case 3:case 4:
        memset(setup_graphics_palette+45,63,3);
        setup_palette_apply256(setup_graphics_palette);break;
    }
    setup_retrace_sample();
    srand(time(NULL));
    setup_geometry_select(0);
    return 1;
}
