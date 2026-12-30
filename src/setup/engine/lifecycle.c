/* The start and the end of the engine, and the interrupt of the overlay
 * manager.
 *
 * Segments 0B46 (0003..009A), 0D78 (000B..01D1) and 0D95 (0002..01BF): the
 * end, the start and the interrupt, three original files. In the game they
 * are src/dune2/game/shutdown.c, src/dune2/game/startup.c and
 * src/dune2/engine/memory/ovrint.c. */
#include "../include/engine.h"
#include "../include/overlay.h"
#include "../include/recording.h"
#include <alloc.h>
#include <dos.h>
#include <dir.h>
#include <io.h>
#include <stdlib.h>
#include <string.h>

/* The handle from which the overlay manager reads the program file; the
 * variable _OvrDosHandle of the C library. It has a data segment of its
 * own. */
int SETUP_FAR setup_engine_overlay_handle;

/* [0D78:000B] Start the engine: disk errors, search for drives, extended
 * memory, keyboard and files.
 *
 *   overlay_name    the program file with overlays; null leaves the overlay
 *                   manager and its interrupt alone
 *   minimum_memory  bytes that must be free
 *   extended_memory_bytes   size of the pool in extended memory
 *   flag            1: let the overlay manager use expanded and extended
 *                   memory (here two stubs, files.c)
 *   returns         1 after an error, which has been printed; else 0
 *
 * With a program file setup_engine_int3f takes over INT 3Fh. It opens the
 * file at each interrupt, calls the old handler, which is patched for that,
 * and closes the file; so the handle of the manager is closed here. main
 * passes null and 256 bytes, so of all this only the calls that are not under
 * `if(overlay_name)` run.
 *
 * ORIGINAL: after an error the vector is put back, but the old handler stays
 * patched. */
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

/* [0D95:0002] Interrupt 3Fh: open the program file, call the overlay manager
 * with the registers of the interrupt, and close the file. If the file cannot
 * be opened, the user is asked for its disk and the path is found anew. SETUP
 * does not install it.
 *
 * The two blocks of assembly take the registers from the stack, call the old
 * handler, which ends with a far return here, and put the registers it
 * returns back for the end of the interrupt. */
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

/* [0B46:0003] Undo what the start has changed: stop the drivers, the mouse, a
 * recording and the keyboard handler, put back the video mode, give back the
 * extended memory and restore the vector of INT 3Fh. The callers end the
 * program after it.
 *
 * setup_cleanup_hook is called when it is set; nothing sets it. A damaged
 * heap is reported, but nothing else is done about it. */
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
