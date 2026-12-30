#include "../include/video_detect.h"

/* BIOS display-combination identification. Signed char conversion is part
 * of the original contract, including BIOS replies with the high bit set. */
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
