#include "../include/engine.h"
#include "../include/overlay.h"
#include "../include/recording.h"
#include <alloc.h>
#include <dos.h>
#include <dir.h>
#include <io.h>
#include <stdlib.h>
#include <string.h>

/* Kept in its original FAR_DATA unit by the native build selection. */
int SETUP_FAR setup_engine_overlay_handle;

int SETUP_FAR setup_engine_initialize(const char SETUP_FAR *overlay_name,
                          long minimum_memory,
                          unsigned long extended_memory_bytes, int flag)
{
    int drive;
    setup_cleanup_original_mode=setup_bios_mode_query();
    setup_cleanup_vector=getvect(0x3F);
    if(overlay_name) {
        setvect(0x3F,setup_engine_int3f);
        memcpy((void SETUP_FAR *)setup_cleanup_vector,setup_engine_vector_patch,9);
        ((unsigned char SETUP_FAR *)setup_cleanup_vector)[0x65]=0xCB;
    }
    drive=getdisk();
    setup_disk_error_install();
    setup_drive_initialize();
    if(overlay_name) {
        if(!setup_engine_overlay_handle) {
            setup_dos_text_print(setup_engine_manager_error);
            setvect(0x3F,setup_cleanup_vector);
            return 1;
        } else {
            close(setup_engine_overlay_handle);
        }
        if(setup_file_find_drive(overlay_name)) {
            getcwd(setup_engine_overlay_path,80);
            strcpy(setup_engine_source_directory,setup_engine_overlay_path);
            if(setup_engine_overlay_path[strlen(setup_engine_overlay_path)-1]!='\\')
                strcat(setup_engine_overlay_path,setup_engine_slash_init);
            strcat(setup_engine_overlay_path,overlay_name);
            setup_engine_overlay_handle=-1;
            setdisk(drive);
            if(flag) {
                setup_0894_0006(0,0,0);
                setup_0894_000f(0L,0L);
            }
        } else {
            setup_dos_text_print(setup_engine_source_error);
            setvect(0x3F,setup_cleanup_vector);
            return 1;
        }
    }
    if(setup_memory_largest_block()<minimum_memory) {
        setup_dos_text_print(setup_engine_memory_error);
        setvect(0x3F,setup_cleanup_vector);
        return 1;
    }
    setup_pool_initialize(extended_memory_bytes);
    setup_10d2_096f();
    setup_128e_0002();
    setup_file_initialize();
    setup_cleanup_file_flag=1;
    return 0;
}

/* 0D95:0002, physically 0D78:01D2. Interrupt stack and chained-handler
 * protocol are explicit; the original patched handler returns with RETF. */
void SETUP_CLEANUP_INTERRUPT SETUP_FAR setup_engine_int3f(void)
{
    int found;
    int descriptor;
    int drive;
    setup_file_activity++;
    if(setup_engine_overlay_handle!=-1)
        close(setup_engine_overlay_handle);
    if((descriptor=open(setup_engine_overlay_path,0x8001))==-1) {
        drive=getdisk();
        goto check_program;
        do {
            if(!setup_file_error_handler(2,setup_engine_program_name))
                break;
check_program:
            found=setup_file_find_drive(setup_engine_program_name);
        } while(!found);
        if(!found) {
            setup_file_cleanup();
            exit(5);
        }
        if(!getcwd(setup_engine_overlay_path,80)) {
            setup_file_error_handler(12,setup_engine_program_name);
            setup_file_cleanup();
            exit(5);
        }
        if(setup_engine_overlay_path[strlen(setup_engine_overlay_path)-1]!='\\')
            strcat(setup_engine_overlay_path,setup_engine_slash_handler);
        strcat(setup_engine_overlay_path,setup_engine_program_name);
        if((setup_engine_overlay_handle=open(setup_engine_overlay_path,0x8001))==-1) {
            setup_file_error_handler(2,setup_engine_program_name);
            setup_file_cleanup();
            exit(5);
        }
        setdisk(drive);
    } else {
        setup_engine_overlay_handle=descriptor;
    }
#ifdef __BORLANDC__
    asm {
        mov sp,bp
        pop bp
        pop di
        pop si
        pop ds
        pop es
        pop dx
        pop cx
        pop bx
        pop ax
        push bp
        call dword ptr setup_cleanup_vector
        pop bp
        push ax
        push bx
        push cx
        push dx
        push es
        push ds
        push si
        push di
        push bp
        sti
    }
#endif
    close(setup_engine_overlay_handle);
    setup_engine_overlay_handle=-1;
    setup_file_activity--;
#ifdef __BORLANDC__
    asm {
        pop bp
        pop di
        pop si
        pop ds
        pop es
        pop dx
        pop cx
        pop bx
        pop ax
        iret
    }
#endif
}

/* 0B46:0003..009B: all 152 bytes verified after symbolic OMF linking.
 * External cleanup services retain their original order and mutation points. */
void SETUP_FAR setup_file_cleanup(void)
{
    setup_driver_shutdown();
    if(setup_overlay_input_flag)setup_109b_02bd();
    if(setup_recording_file!=-1)setup_recording_set_mode(0,NULL);
    if(setup_cleanup_file_flag)setup_file_noop();
    setup_128e_0003();
    setup_10d2_0f78();
    if(setup_cleanup_hook)setup_cleanup_hook();
    if(setup_bios_mode_query()!=setup_cleanup_original_mode)setup_bios_mode_select(9);
    setup_pool_shutdown();
    if(heapcheck()==-1)setup_dos_text_print(setup_cleanup_heap_error);
    setvect(0x3f,setup_cleanup_vector);
}
