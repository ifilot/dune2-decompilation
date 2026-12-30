#include "../include/prefixed_resource.h"
void SETUP_FAR setup_prefixed_resource_noop(void)
{
}
/* Prefix and signature checks are literal. Short-prefix failure leaks its
 * opened handle; bad signature leaks its allocation. Allocation is unchecked. */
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
