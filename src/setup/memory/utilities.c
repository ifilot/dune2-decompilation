#include <alloc.h>
#include <dos.h>
#include <mem.h>
#include <stdlib.h>
#include <io.h>
#include <ctype.h>
#include <string.h>
#include "../include/memory.h"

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
        /* Preserve the original signed division and its evaluation order. */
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
    /* Keep the original independent success return rather than tail merging. */
    asm {
        mov ax,1
        jmp short interpolation_finished
    }
interpolation_finished: ;
#else
    return 1;
#endif
}

long SETUP_FAR setup_memory_parse_number(char far *text, int base)
{
    long number = 0;
    register int digit;
#ifdef __BORLANDC__
    /* Explicit index register permits the original far indexed byte load. */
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

int SETUP_FAR setup_memory_file_error_get(void)
{
    return setup_memory_file_error;
}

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
