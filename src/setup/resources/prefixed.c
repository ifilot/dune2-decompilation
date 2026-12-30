/* Loading a font file. SETUP loads no font.
 *
 * Segment 0AA4, 0009..00E6. The game has it in
 * src/dune2/engine/text/fontload.c. */
#include "../include/prefixed_resource.h"

/* [0AA4:0009] Does nothing. Nothing in the program calls it. */
void SETUP_FAR setup_prefixed_resource_noop(void)
{
}

/* [0AA4:000E] Load a font file into a new block of memory. Returns the block,
 * or a null pointer if the file is missing, its size cannot be read or it is
 * not a font of this format.
 *
 * The first word of the file is the size of the whole file, that word
 * included. The bytes at offsets 2 and 3 of a font are 0 and 5.
 *
 * DEFECT: the file stays open when the size cannot be read, neither the
 * allocation nor the second read is checked, and a block of the wrong format
 * is not freed. */
unsigned char SETUP_FAR * SETUP_FAR setup_prefixed_resource_load(const char SETUP_FAR *name)
{
    signed char valid;
    unsigned char SETUP_FAR *buffer=0;
    unsigned int size;
    register int handle;
    if(setup_file_find_drive(name)) {
        handle=setup_file_open(name,1);
        if(setup_file_read(handle,&size,2L)!=2L) return 0;
        buffer=setup_memory_allocate((unsigned long)size,16);
        *(unsigned int SETUP_FAR *)buffer=size;
        setup_file_read(handle,buffer+2,(unsigned int)(size-2));
        setup_file_close(handle);
    } else return 0;
    valid=0;
    if(buffer[2]==0 && buffer[3]==5) valid=1;
    if(!valid) return 0;
    return buffer;
}
