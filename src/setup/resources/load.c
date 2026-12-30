#ifdef __BORLANDC__
#define SETUP_SLOT_POINTER(segment) ((void SETUP_FAR *)((unsigned long)(segment)<<16))
#else
#include <stdint.h>
#define SETUP_SLOT_POINTER(segment) ((void *)(uintptr_t)((unsigned long)(segment)<<16))
#endif
/* All input bits above bit3 are ignored; pair selection is unconditional. */

#include "../include/resource.h"
#ifdef __BORLANDC__
#define SETUP_RESOURCE_ADDRESS(pointer) ((unsigned long)(pointer))
#define SETUP_RESOURCE_POINTER(address) ((unsigned char SETUP_FAR *)(address))
#else
#include <stdint.h>
#define SETUP_RESOURCE_ADDRESS(pointer) ((uintptr_t)(pointer))
#define SETUP_RESOURCE_POINTER(address) ((unsigned char *)(uintptr_t)(address))
#endif
/* 0A74:000A: open failure and read result are delegated to the file layer. */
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
/* 0A74:004F */
long SETUP_FAR setup_resource_write_file(const char SETUP_FAR *name,
                                        const void SETUP_FAR *buffer,long size)
{
    register int handle;
    handle=setup_file_open(name,2);
    size=setup_file_write(handle,buffer,size);
    setup_file_close(handle);
    return size;
}
/* 0A74:0094: close always occurs, read occurs only on allocation success. */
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
/* 0A74:0104 */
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
/* 0A74:0244: unsupported format leaves result uninitialized in the original. */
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

/* Paired resource slots ignore index bits above bit 3. */
void SETUP_FAR * SETUP_FAR setup_resource_slot(unsigned int index)
{
    index &= 15;
    return SETUP_SLOT_POINTER(setup_resource_segments[index|1]);
}

void SETUP_FAR * SETUP_FAR setup_resource_slot_even(unsigned int index)
{
    index &= 15;
    return SETUP_SLOT_POINTER(setup_resource_segments[index&0xFFFE]);
}
