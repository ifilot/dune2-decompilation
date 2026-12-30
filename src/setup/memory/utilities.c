/* Helpers of the engine library: a step by step change of a table of numbers,
 * number parsing, and loading and saving of whole files.
 *
 * Segment 07B5, 0004..062A. The game has the same unit in
 * src/dune2/engine/files/utility.c.
 *
 * The file routines use the C library directly, not the catalogue and the
 * handles of files.c. The program uses only setup_memory_file_load_aligned,
 * for sound drivers (drivers/driver.c), and what that one uses.
 *
 * setup_memory_file_error tells what went wrong in the last file routine: 0
 * nothing, 2 no memory, 3 not found, 4 DOS could not create or write, 5 read
 * error, 6 fewer bytes written than asked for.
 *
 * EXACT: the assembly for "return 0", "return -1", "return number", "maximum
 * / 2" and "text[index]". The original was compiled with an older compiler,
 * which gives its bytes from plain C; the one used here gives others. The
 * code for other compilers says what each stands for. */
#include <alloc.h>
#include <dos.h>
#include <mem.h>
#include <stdlib.h>
#include <io.h>
#include <ctype.h>
#include <string.h>
#include "../include/memory.h"

/* [07B5:0004] Move the `count` numbers of `values` one step closer to
 * `target`: the first call works out the differences, and each call changes
 * every number by at most 1, so that all arrive together after as many steps
 * as the largest difference. Returns 1, or 0 from the call after the last
 * step, which releases the tables. Nothing in the program calls it.
 *
 * ORIGINAL: when the largest difference is 1 the running sums start at 0 and
 * never pass it, so nothing is changed. */
int SETUP_FAR setup_memory_interpolate(int far *values, const int far *target, int count)
{
    register int index;
    register int delta;
    if (setup_interpolation_initialize) {
        setup_interpolation_error = malloc(count * 2);
        setup_interpolation_delta = malloc(count * 2);
        setup_interpolation_step = malloc(count * 2);
        setup_interpolation_maximum = 0;
        for (index = 0; index < count; index++) {
            delta = values[index] - target[index];
            if (delta < 0) {
                delta = -delta;
                setup_interpolation_step[index] = 1;
            } else {
                setup_interpolation_step[index] = -1;
            }
            setup_interpolation_delta[index] = delta;
            if (delta > setup_interpolation_maximum)
                setup_interpolation_maximum = delta;
        }
#ifdef __BORLANDC__
        /* EXACT: delta = maximum / 2. */
        asm {
            mov ax,word ptr setup_interpolation_maximum
            mov bx,2
            cwd
            idiv bx
        }
        delta = _AX;
#else
        delta = setup_interpolation_maximum / 2;
#endif
        for (index = 0; index < count; index++)
            setup_interpolation_error[index] = delta;
        setup_interpolation_remaining = setup_interpolation_maximum;
        setup_interpolation_initialize = 0;
    }
    if (!setup_interpolation_remaining--) {
        free(setup_interpolation_error);
        free(setup_interpolation_delta);
        free(setup_interpolation_step);
        setup_interpolation_initialize = 1;
        return 0;
    }
    for (index = 0; index < count; index++) {
        if ((setup_interpolation_error[index] += setup_interpolation_delta[index]) > setup_interpolation_maximum) {
            setup_interpolation_error[index] -= setup_interpolation_maximum;
            values[index] += setup_interpolation_step[index];
        }
    }
#ifdef __BORLANDC__
    /* EXACT: return 1. */
    asm {
        mov ax,1
        jmp short interpolation_finished
    }
interpolation_finished: ;
#else
    return 1;
#endif
}

/* [07B5:0186] The value of a string of digits in a base of 2 to 16, -1 if
 * there is another character in it. There is no sign, and an empty string
 * gives 0. Nothing in the program calls it. */
long SETUP_FAR setup_memory_parse_number(char far *text, int base)
{
    long number = 0;
    register int digit;
#ifdef __BORLANDC__
    /* EXACT: the index is kept in DI, for the assembly below. */
#define SETUP_PARSE_INDEX _DI
#else
    int index;
#define SETUP_PARSE_INDEX index
#endif
    for (SETUP_PARSE_INDEX = 0; strlen(text) > SETUP_PARSE_INDEX; SETUP_PARSE_INDEX++) {
        for (digit = 0; digit < base; digit++) {
#ifdef __BORLANDC__
            asm {
                les bx,text
                mov al,es:[bx+di]
                cbw
            }
            if (toupper(_AX) == setup_numeric_digits[digit]) {
#else
            if (toupper(text[SETUP_PARSE_INDEX]) == setup_numeric_digits[digit]) {
#endif
                number = number * base + digit;
                break;
            }
        }
        if (digit == base)
            return -1;
    }
#ifdef __BORLANDC__
    asm {
        mov dx,word ptr number+2
        mov ax,word ptr number
        jmp short parser_finished
    }
parser_finished: ;
#else
    return number;
#endif
#undef SETUP_PARSE_INDEX
}

/* [07B5:0212] setup_memory_file_error. Nothing in the program calls it. */
int SETUP_FAR setup_memory_file_error_get(void)
{
    return setup_memory_file_error;
}

/* [07B5:021C] The size of a file, or -1. */
long SETUP_FAR setup_memory_file_size(const char far *name)
{
    long size;
    register int descriptor;
    setup_memory_file_error = 0;
    descriptor = open(name, 0x8001);
    if (descriptor == -1) {
        setup_memory_file_error = 3;
        return -1;
    }
    size = filelength(descriptor);
    if (size == -1)
        setup_memory_file_error = 5;
    close(descriptor);
#ifdef __BORLANDC__
    asm {
        mov dx,word ptr size+2
        mov ax,word ptr size
        jmp short file_size_finished
    }
file_size_finished: ;
#else
    return size;
#endif
}

/* [07B5:0283] Load a file; returns its place, or 0 for an error. `buffer`
 * says where to put it; if null, a block of the heap is allocated.
 *
 * DEFECT: when opening or reading fails the block is released, also if it
 * is the buffer of the caller, and after a read error the DOS handle stays
 * open. */
void far * far setup_memory_file_load(const char far *name, void far *buffer)
{
    unsigned long size;
    unsigned char far *working;
    unsigned char far *allocated;
    register int descriptor;
    register int transferred;
    setup_memory_file_error = 0;
    size = setup_memory_file_size(name);
    if (size == -1UL) {
        setup_memory_file_error = 3;
        #ifdef __BORLANDC__
        /* Preserve the original separate null-return block. */
        asm {
            db 033h,0d2h /* XOR DX,DX: select r <- r/m encoding. */
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp file_load_finished
        }
#else
        return 0;
#endif
    }
    working = allocated = !buffer ? farmalloc(size) : buffer;
    if (!working) {
        setup_memory_file_error = 2;
        #ifdef __BORLANDC__
        /* Preserve the original separate null-return block. */
        asm {
            db 033h,0d2h /* XOR DX,DX: select r <- r/m encoding. */
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp file_load_finished
        }
#else
        return 0;
#endif
    }
    descriptor = open(name, 0x8001);
    if (descriptor == -1) {
        farfree(allocated);
        setup_memory_file_error = 3;
        #ifdef __BORLANDC__
        /* Preserve the original separate null-return block. */
        asm {
            db 033h,0d2h /* XOR DX,DX: select r <- r/m encoding. */
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp file_load_finished
        }
#else
        return 0;
#endif
    }
    while (size >= 4096UL) {
        transferred = read(descriptor, working, 4096);
        if (transferred != 4096) {
            farfree(allocated);
            setup_memory_file_error = 5;
            #ifdef __BORLANDC__
        /* Preserve the original separate null-return block. */
        asm {
            db 033h,0d2h /* XOR DX,DX: select r <- r/m encoding. */
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_load_finished
        }
#else
        return 0;
#endif
        }
        size -= 4096UL;
        working = setup_0817_007b(working, 4096UL);
    }
    transferred = read(descriptor, working, (unsigned int)size);
    if (transferred != (unsigned int)size) {
        farfree(allocated);
        setup_memory_file_error = 5;
        #ifdef __BORLANDC__
        /* Preserve the original separate null-return block. */
        asm {
            db 033h,0d2h /* XOR DX,DX: select r <- r/m encoding. */
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_load_finished
        }
#else
        return 0;
#endif
    }
    close(descriptor);
    return allocated;
#ifdef __BORLANDC__
file_load_finished: ;
#endif
}

/* [07B5:03DD] Load a file into a new block, at offset 0 of a segment. Returns
 * its place, or 0 for an error. The heap block starts up to 16 bytes in front
 * of it, and nothing records where.
 *
 * DEFECT: when loading fails the block is not released properly:
 * setup_memory_file_load passes the aligned address to farfree. */
void far * far setup_memory_file_load_aligned(const char far *name)
{
    unsigned long size;
    void far *buffer;
    size = setup_memory_file_size(name);
    if (size == -1UL) {
        setup_memory_file_error = 3;
        #ifdef __BORLANDC__
        asm {
            db 033h,0d2h /* XOR DX,DX: select r <- r/m encoding. */
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_load_aligned_finished
        }
#else
        return 0;
#endif
    }
    size += 16UL;
    if (farcoreleft() < size) {
        setup_memory_file_error = 2;
        #ifdef __BORLANDC__
        asm {
            db 033h,0d2h /* XOR DX,DX: select r <- r/m encoding. */
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_load_aligned_finished
        }
#else
        return 0;
#endif
    }
    buffer = MK_FP(FP_SEG(farmalloc(size)) + 1, 0);
    if (!setup_memory_file_load(name, buffer))
        #ifdef __BORLANDC__
        asm {
            db 033h,0d2h /* XOR DX,DX: select r <- r/m encoding. */
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_load_aligned_finished
        }
#else
        return 0;
#endif
    return buffer;
#ifdef __BORLANDC__
file_load_aligned_finished: ;
#endif
}

/* [07B5:0471] Write a new file, or replace the one there is; 1, or 0 for an
 * error. Nothing in the program calls it.
 *
 * ORIGINAL: after a write error the DOS handle stays open; so also in
 * setup_memory_file_append. */
int SETUP_FAR setup_memory_file_save(const char far *name, const void far *buffer, unsigned long size)
{
    register int transferred;
    register int descriptor;

    setup_memory_file_error = 0;
    descriptor = open(name, 0x8304, 0x180);
    if (descriptor == -1) {

        setup_memory_file_error = 4;
        #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp file_save_finished
        }
#else
        return 0;
#endif
    }
    while (size >= 4096UL) {
        transferred = write(descriptor, buffer, 4096);
        if (transferred == -1) {

            setup_memory_file_error = 4;
            #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp file_save_finished
        }
#else
        return 0;
#endif
        }
        if (transferred != 4096) {

            setup_memory_file_error = 6;
            #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_save_finished
        }
#else
        return 0;
#endif
        }
        size -= 4096UL;
        buffer = setup_0817_007b(buffer, 4096UL);
    }
    transferred = write(descriptor, buffer, (unsigned int)size);
    if (transferred == -1) {

        setup_memory_file_error = 4;
        #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_save_finished
        }
#else
        return 0;
#endif
    }
    if (transferred != (unsigned int)size) {

        setup_memory_file_error = 6;
        #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_save_finished
        }
#else
        return 0;
#endif
    }
    close(descriptor);
    return 1;
#ifdef __BORLANDC__
file_save_finished: ;
#endif
}

/* [07B5:0550] Write at the end of a file, which must exist; 1, or 0 for an
 * error. Nothing in the program calls it. */
int SETUP_FAR setup_memory_file_append(const char far *name, const void far *buffer, unsigned long size)
{
    register int transferred;
    register int descriptor;
    setup_memory_file_error = 0;
    descriptor = open(name, 0x8804);
    if (descriptor == -1) {
        setup_memory_file_error = 3;
        #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp file_append_finished
        }
#else
        return 0;
#endif
    }
    while (size >= 4096UL) {
        transferred = write(descriptor, buffer, 4096);
        if (transferred == -1) {
            setup_memory_file_error = 4;
            #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp file_append_finished
        }
#else
        return 0;
#endif
        }
        if (transferred != 4096) {
            setup_memory_file_error = 6;
            #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_append_finished
        }
#else
        return 0;
#endif
        }
        size -= 4096UL;
        buffer = setup_0817_007b(buffer, 4096UL);
    }
    transferred = write(descriptor, buffer, (unsigned int)size);
    if (transferred == -1) {
        setup_memory_file_error = 4;
        #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_append_finished
        }
#else
        return 0;
#endif
    }
    if (transferred != (unsigned int)size) {
        setup_memory_file_error = 6;
        #ifdef __BORLANDC__
        asm {
            db 033h,0c0h /* XOR AX,AX: select r <- r/m encoding. */
            jmp short file_append_finished
        }
#else
        return 0;
#endif
    }
    close(descriptor);
    return 1;
#ifdef __BORLANDC__
file_append_finished: ;
#endif
}
