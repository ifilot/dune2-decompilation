/* What the BIOS knows about the display card. SETUP only, and not used.
 *
 * Segment 0596, 0009..007B. */
#include "../include/video_detect.h"

/* [0596:0009] Ask the BIOS which display is active (service 1Ah). Returns its
 * code, or 255 on a computer without a VGA BIOS. Nothing in the program calls
 * it.
 * EXACT: the code is a signed char, so one of 80h or more comes out
 * negative. */
int SETUP_FAR setup_video_combination(void)
{
    char active, alternate, status;
    asm {
        mov ah,1Ah
        mov al,0
        int 10h
        mov status,al
        mov active,bl
        mov alternate,bh
    }
    if (status == 0x1A) return active;
    else return 0xFF;
}

/* [0596:0035] The memory of an EGA card in KB, as the BIOS gives it (service
 * 12h, BL = 10h); 64 for an answer that is not known. Nothing in the program
 * calls it. */
int SETUP_FAR setup_video_ega_memory(void)
{
    char memory;
    int result;
    asm {
        mov ah,12h
        mov bl,10h
        int 10h
        mov memory,bl
    }
    switch (memory) {
    case 0: result = 64; break;
    case 1: result = 128; break;
    case 2: result = 192; break;
    case 3: result = 256; break;
    default: result = 64; break;
    }
    return result;
}
