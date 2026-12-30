#include <alloc.h>
#include <dos.h>
#include <mem.h>
#include <stdlib.h>
#include <io.h>
#include <ctype.h>
#include <string.h>
#include "../include/memory.h"

void SETUP_FAR * SETUP_FAR setup_memory_allocate(unsigned long size, int mode)
{
    unsigned char far *buffer;
    unsigned long remaining;
    unsigned long free_bytes;
    unsigned char far *working;
    if (!setup_memory_initial_capacity)
        setup_memory_initial_capacity = setup_memory_largest_block();
    if (mode & 64) {
        buffer = setup_pool_allocate(size, 0);
    } else {
        remaining = size;
        size += (mode & 32) ? 16 : 1;
        for (;;) {
            while ((buffer = farmalloc(size)) == 0) {
                break;
            }
            if (buffer || !setup_memory_retry)
                break;
            if (!setup_memory_retry())
                break;
        }
        if (!buffer)
            return 0;
        buffer = (unsigned char far *)setup_memory_normalize_pointer(buffer);
        if (mode & 32) {
            register unsigned char adjustment;
            adjustment = 15 - FP_OFF(buffer);
            buffer[adjustment] = adjustment | mode;
            buffer = MK_FP(FP_SEG(buffer) + 1, 0);
        } else {
            *buffer = mode;
            buffer++;
        }
        if (mode & 16) {
            working = buffer;
            while (remaining > 32000UL) {
                memset(working, 0, 32000);
                remaining -= 32000UL;
                working = MK_FP(FP_SEG(working) + 2000, FP_OFF(working));
            }
            memset(working, 0, (unsigned int)remaining);
        }
        free_bytes = setup_memory_total_free();
        if (free_bytes < setup_memory_low_water)
            setup_memory_low_water = free_bytes;
        if (setup_memory_initial_capacity - free_bytes > setup_memory_peak_used)
            setup_memory_peak_used = setup_memory_initial_capacity - free_bytes;
    }
    setup_memory_allocation_count++;
    return buffer;
}

void SETUP_FAR setup_memory_free(void SETUP_FAR *buffer)
{
    unsigned char far *header;
    unsigned char flags;
    if (!buffer)
        return;
    if (setup_pool_is_token(buffer)) {
        setup_pool_release(buffer);
    } else {
        header = MK_FP(FP_SEG(buffer) - 1, FP_OFF(buffer) + 15);
        flags = *header;
        if (flags & 32)
            farfree(MK_FP(FP_SEG(header), 15 - (flags & 15)));
        else {
            if (FP_OFF(buffer))
                free(MK_FP(FP_SEG(buffer), FP_OFF(buffer) - 1));
            else
                free(MK_FP(FP_SEG(buffer) - 1, FP_OFF(buffer) + 15));
        }
    }
    setup_memory_allocation_count--;
}

void SETUP_FAR * SETUP_FAR setup_memory_reallocate(void SETUP_FAR *buffer, unsigned long size)
{
    unsigned char far *header;
    unsigned char adjustment;
    unsigned char flags;
    if (FP_OFF(buffer))
        header = (unsigned char far *)buffer - 1;
    else
        header = MK_FP(FP_SEG(buffer) - 1, FP_OFF(buffer) + 15);
    adjustment = *header & 15;
    flags = *header & 240;
    size += (flags & 32) ? 16 : 1;
    if (flags & 32) {
        header = farrealloc(MK_FP(FP_SEG(header), 15 - adjustment), size);
        adjustment = 16 - FP_OFF(header);
        *(header + adjustment - 1) = (adjustment - 1) | flags;
        header = MK_FP(FP_SEG(header) + 1, 0);
    } else {
        header = farrealloc(header, size);
        if (header) {
            *header = flags;
            header++;
        }
    }
    return header;
}

long SETUP_FAR setup_memory_largest_block(void)
{
    long largest;
    struct farheapinfo info;
    if (farheapcheck() == -1) {
        setup_file_cleanup();
        setup_dos_text_print(setup_memory_heap_error);
        setup_key_read();
        exit(5);
    }
    largest = farcoreleft();
    info.ptr = 0;
    while (farheapwalk(&info) == 2) {
        if (!info.in_use && info.size > (unsigned long)largest)
            largest = info.size;
    }
    largest -= 16;
    return largest > 0 ? largest : 0;
}

unsigned long SETUP_FAR setup_memory_total_free(void)
{
    unsigned long total;
    struct farheapinfo info;
    if (farheapcheck() == -1) {
        setup_bios_mode_select(9);
        setup_dos_text_print(setup_memory_heap_error);
        setup_key_read();
        setup_file_cleanup();
        exit(5);
    }
    total = farcoreleft();
    info.ptr = 0;
    while (farheapwalk(&info) == 2) {
        if (!info.in_use)
            total = total + info.size;
    }
    return total;
}

