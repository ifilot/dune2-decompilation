/* Resource files: a whole file read, written or loaded through the handles of
 * files.c, packed files, which are loaded and unpacked in the page buffers,
 * and the addresses of these buffers.
 *
 * Segments 0A6A (000F..0042) and 0A74 (000A..0308): the buffers and the
 * files, two original files. In the game they are
 * src/dune2/engine/video/resslot.c and engine/files/resfile.c.
 *
 * The head of a packed file, 10 bytes
 *   +0  word   length of the rest of the file; only on disk
 *   +2  byte   how the data is packed: 0 not at all, 3 runs, 4 LCW
 *              (resources/decoder.asm)
 *   +3  byte   not used here
 *   +4  long   length of the unpacked data
 *   +8  word   length of an extra block in front of the data; in a picture
 *              that is the palette
 * In memory the header is the last eight of these bytes. */
#ifdef __BORLANDC__
#define SETUP_SLOT_POINTER(segment) ((void SETUP_FAR *)((unsigned long)(segment)<<16))
#else
#include <stdint.h>
#define SETUP_SLOT_POINTER(segment) ((void *)(uintptr_t)((unsigned long)(segment)<<16))
#endif

#include "../include/resource.h"
#ifdef __BORLANDC__
#define SETUP_RESOURCE_ADDRESS(pointer) ((unsigned long)(pointer))
#define SETUP_RESOURCE_POINTER(address) ((unsigned char SETUP_FAR *)(address))
#else
#include <stdint.h>
#define SETUP_RESOURCE_ADDRESS(pointer) ((uintptr_t)(pointer))
#define SETUP_RESOURCE_POINTER(address) ((unsigned char *)(uintptr_t)(address))
#endif

/* [0A74:000A] Read up to `size` bytes from the start of a file; returns the
 * number read. */
unsigned long SETUP_FAR setup_resource_read_file(const char SETUP_FAR *name,
                                                void SETUP_FAR *buffer,
                                                unsigned long size)
{
    register int handle;
    handle=setup_file_open(name,1);
    size=setup_file_read(handle,buffer,size);
    setup_file_close(handle);
    return size;
}

/* [0A74:004F] Write a new file, or replace the one there is; returns the
 * number of bytes written. Nothing in the program calls it. */
long SETUP_FAR setup_resource_write_file(const char SETUP_FAR *name,
                                        const void SETUP_FAR *buffer,long size)
{
    register int handle;
    handle=setup_file_open(name,2);
    size=setup_file_write(handle,buffer,size);
    setup_file_close(handle);
    return size;
}

/* [0A74:0094] Load a file into a new block; `mode` is for
 * setup_memory_allocate. Returns the block, or 0 when there is no memory. */
char SETUP_FAR * SETUP_FAR setup_resource_load(const char SETUP_FAR *name,
                                             unsigned int mode)
{
    unsigned long size;
    char SETUP_FAR *buffer;
    register int handle;
    handle=setup_file_open(name,1);
    size=setup_file_length(handle);
    buffer=setup_memory_allocate(size,mode);
    if(buffer!=0) setup_file_read(handle,buffer,size);
    setup_file_close(handle);
    return buffer;
}

/* [0A74:0104] Load a packed file and unpack it into a page buffer; returns
 * the length of the unpacked data. Nothing in the program calls it.
 *
 *   index              the page buffer for the packed data
 *   destination_index  the one for the result; it may be the same
 *   optional           receives the extra block of the file; if null, that
 *                      block is passed over
 *
 * The packed data is put at the end of its page, at a multiple of 16. The
 * first eight bytes of page `index` are overwritten as well: the header is
 * read there first. */
unsigned long SETUP_FAR setup_resource_load_packed(const char SETUP_FAR *name,
                                                 unsigned int index,
                                                 unsigned int destination_index,
                                                 void SETUP_FAR *optional)
{
    unsigned int size;
    unsigned char SETUP_FAR *header;
    unsigned char SETUP_FAR *destination;
    register int handle;
    register unsigned int skip;
    header=setup_resource_slot(index);
    handle=setup_file_open(name,1);
    setup_file_read(handle,&size,2L);
    setup_file_read(handle,header,8L);
    size-=8;
    skip=*(unsigned int SETUP_FAR *)(header+6);
    if(optional!=0 && skip!=0) setup_file_read(handle,optional,(unsigned long)skip);
    else setup_file_seek(handle,(unsigned long)skip,1);
    *(unsigned int SETUP_FAR *)(header+6)=0;
    size-=skip;
    destination=SETUP_RESOURCE_POINTER((unsigned long)setup_resource_segments[index]<<16);
    destination+=(unsigned int)setup_resource_capacities[index]-(size+8);
    destination=(unsigned char SETUP_FAR *)setup_memory_normalize_pointer(destination);
    destination=SETUP_RESOURCE_POINTER((unsigned long)(unsigned int)(SETUP_RESOURCE_ADDRESS(destination)>>16)<<16);
    setup_memory_copy(header,destination,8L);
    setup_file_read(handle,destination+8,(unsigned long)size);
    setup_file_close(handle);
    return setup_resource_unpack(destination,setup_resource_slot(destination_index));
}

/* [0A74:0244] Unpack data that starts with the header; returns the length of
 * the result. For kind 3 both must start at offset 0 of their segment.
 *
 * ORIGINAL: for another kind of packing nothing is done and the value
 * returned is not set. */
unsigned long SETUP_FAR setup_resource_unpack(const void SETUP_FAR *packed,
                                            void SETUP_FAR *output)
{
    const unsigned char SETUP_FAR *source=packed;
    unsigned char SETUP_FAR *destination=output;
    unsigned long result;
    register unsigned int skip;
    switch(*source) {
    case 0:
        result=*(const unsigned long SETUP_FAR *)(source+2);
        source+=6;
        skip=*(const unsigned int SETUP_FAR *)source;
        source+=2;
        source+=skip;
        setup_memory_copy(source,destination,result);
        break;
    case 3:
        result=setup_resource_decode3((unsigned int)(SETUP_RESOURCE_ADDRESS(source)>>16),
                                     (unsigned int)(SETUP_RESOURCE_ADDRESS(destination)>>16));
        break;
    case 4:
        source+=6;
        skip=*(const unsigned int SETUP_FAR *)source;
        source+=2;
        source+=skip;
        result=setup_resource_decode4(source,destination,0xFFFF);
        break;
    }
    return result;
}

/* [0A6A:000F] The buffer of the odd slot of the pair that index belongs to.
 * Only the low four bits of index are used. */
void SETUP_FAR * SETUP_FAR setup_resource_slot(unsigned int index)
{
    index &= 15;
    return SETUP_SLOT_POINTER(setup_resource_segments[index|1]);
}

/* [0A6A:0029] The buffer of the even slot of that pair. */
void SETUP_FAR * SETUP_FAR setup_resource_slot_even(unsigned int index)
{
    index &= 15;
    return SETUP_SLOT_POINTER(setup_resource_segments[index&0xFFFE]);
}
