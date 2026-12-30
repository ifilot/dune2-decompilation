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

/* Complete 0B05 unit: 1000 code bytes and 38 switch-table bytes verified.
 * Dependencies and failure paths retain the observed original contracts. */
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
