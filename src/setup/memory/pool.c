#include "../include/pool.h"
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <dos.h>

/* Complete 059E:0001..13A5 unit; Borland byte proof covers all 5,028 bytes.
 * Token pointers carry a pool index in their top byte and a 24-bit offset.
 * The casts below preserve original packed additions and offset-only steps. */
unsigned long SETUP_FAR setup_pool_query_manager(void)
{
    memset(setup_pools,0,28);
    if(!setup_xms_init())return 0;
    setup_pool_capacity=(unsigned long)setup_xms_08(0)<<10;
    if(!setup_pool_capacity)return 0;
    return setup_pool_capacity-32;
}
int SETUP_FAR setup_pool_initialize(unsigned long requested)
{
    unsigned long kilobytes;
    unsigned long remaining=0;
    struct setup_pool_descriptor SETUP_FAR *pool;
    struct setup_pool_block block;
    if(!setup_pool_enabled&&!setup_pool_query_manager())return 0;
    requested=(requested+15)&0xfffffff0UL;
    requested+=16;
    if(requested>setup_pool_capacity)requested=setup_pool_capacity;
    else{
        remaining=setup_pool_capacity-(requested+16);
        remaining=setup_file_preload_capacity(remaining);
        remaining=(remaining+15)&0xfffffff0UL;
        if(remaining)remaining+=16;
    }
    if(!remaining)requested=setup_pool_capacity;
    kilobytes=(requested+remaining+1023)>>10;
    setup_pool_handle=setup_xms_09((unsigned int)kilobytes);
    if(!setup_pool_handle){setup_pool_enabled=0;return 0;}
    setup_pool_capacity=requested+remaining;
    if(requested){
        pool=&setup_pools[0];
        pool->handle=setup_pool_handle;
        pool->base=0;
        pool->size=requested;
        pool->free_head=0;
        block.size=requested-16;
        block.previous_block=1;
        block.next=0;
        block.previous=0;
        setup_pool_write_block_header(&block,pool->base);
    }
    if(remaining){
        pool=&setup_pools[1];
        pool->handle=setup_pool_handle;
        pool->base=requested;
        pool->size=remaining;
        pool->free_head=requested;
        block.size=remaining-16;
        block.previous_block=1;
        block.next=requested;
        block.previous=requested;
        setup_pool_write_block_header(&block,pool->base);
    }
    return 1;
}

unsigned long SETUP_FAR setup_pool_largest_free(int index)
{return setup_pool_query_capacity(index,0);}
unsigned long SETUP_FAR setup_pool_free_capacity(int index)
{return setup_pool_query_capacity(index,1);}
int SETUP_FAR setup_pool_enable_a20(void)
{
    if(!setup_xms_init())return 0;
    if(setup_xms_01()&&(setup_xms_07()||setup_xms_03()))setup_pool_a20_enabled=1;
    return setup_pool_a20_enabled;
}
void SETUP_FAR setup_pool_disable_a20(void)
{
    if(setup_pool_a20_enabled){setup_xms_04();setup_xms_02();setup_pool_a20_enabled=0;}
}
void SETUP_FAR * SETUP_FAR setup_pool_allocate(unsigned long size,register int index)
{
    struct setup_pool_descriptor SETUP_FAR *pool=&setup_pools[index];
    unsigned long start,position,end;
    struct setup_pool_block block,other;
    if(!setup_pool_enabled||!size||!pool->handle||pool->free_head==1)return NULL;
    size=(size+15)&0xfffffff0UL;
    start=position=pool->free_head;
    for(;;){
        setup_pool_read_block_header(&block,position);
        if(block.size>=size)break;
        position=block.next;
        if(start==position)return NULL;
    }
    if(size+64>=block.size)size=block.size;
    if(size==block.size){
        if(block.previous==position)pool->free_head=1;
        else{
            setup_pool_read_block_header(&other,block.previous);
            other.next=block.next;
            setup_pool_write_block_header(&other,block.previous);
            setup_pool_read_block_header(&other,block.next);
            other.previous=block.previous;
            setup_pool_write_block_header(&other,block.next);
            pool->free_head=block.next;
        }
        block.next=1;
        setup_pool_write_block_header(&block,position);
    }else{
        block.size-=size+16;
        setup_pool_write_block_header(&block,position);
        other.size=size;
        other.previous_block=position;
        other.next=1;
        /* Original allocated header leaves the unused free previous word pair
         * uninitialized; it is filled when this block becomes free. */
        position+=block.size+16;
        setup_pool_write_block_header(&other,position);
        end=position+other.size+16;
        if(pool->base+pool->size>end){
            setup_pool_read_block_header(&block,end);
            block.previous_block=position;
            setup_pool_write_block_header(&block,end);
        }
    }
    return setup_pool_encode_token(index,position+16);
}

void SETUP_FAR setup_pool_release(void SETUP_FAR *pointer)
{
    struct setup_pool_descriptor SETUP_FAR *pool;
    unsigned long position,next,next_next;
    struct setup_pool_block block,after,before,after_after;
    if(!setup_pool_is_token(pointer))return;
    position=setup_pool_token_address(pointer)-16;
    pool=&setup_pools[setup_pool_token_index(pointer)];
    setup_pool_read_block_header(&block,position);
    if(block.next!=1)return;
    if(block.previous_block==1)before.next=1;
    else setup_pool_read_block_header(&before,block.previous_block);
    next=position+block.size+16;
    if(pool->base+pool->size<=next){
        after.next=1;
        next=1;
        next_next=1;
    }else{
        setup_pool_read_block_header(&after,next);
        next_next=next+after.size+16;
        if(pool->base+pool->size>next_next)setup_pool_read_block_header(&after_after,next_next);
        else next_next=1;
    }
    if(before.next==1&&after.next==1){
        if(pool->free_head==1){
            pool->free_head=position;
            block.next=block.previous=position;
        }else{
            block.next=pool->free_head;
            setup_pool_read_block_header(&after,block.next);
            block.previous=after.previous;
            after.previous=position;
            if(pool->free_head==after.next)memcpy(&before,&after,16);
            else{
                setup_pool_write_block_header(&after,block.next);
                setup_pool_read_block_header(&before,block.previous);
            }
            before.next=position;
            setup_pool_write_block_header(&before,block.previous);
        }
        setup_pool_write_block_header(&block,position);
    }else if(before.next==1){
        block.size+=after.size+16;
        if(after.next==next)block.next=block.previous=position;
        else{
            block.next=after.next;
            block.previous=after.previous;
            setup_pool_read_block_header(&after,block.next);
            after.previous=position;
            setup_pool_write_block_header(&after,block.next);
            setup_pool_read_block_header(&before,block.previous);
            before.next=position;
            setup_pool_write_block_header(&before,block.previous);
        }
        setup_pool_write_block_header(&block,position);
        if(pool->free_head==next)pool->free_head=position;
        if(next_next!=1){after_after.previous_block=position;setup_pool_write_block_header(&after_after,next_next);}
    }else if(after.next==1){
        if(next!=1){after.previous_block=block.previous_block;setup_pool_write_block_header(&after,next);}
        before.size+=block.size+16;
        setup_pool_write_block_header(&before,block.previous_block);
    }else{
        before.size+=block.size+after.size+32;
        setup_pool_write_block_header(&before,block.previous_block);
        if(pool->free_head==next)pool->free_head=block.previous_block;
        if(next_next!=1){after_after.previous_block=block.previous_block;setup_pool_write_block_header(&after_after,next_next);}
        memcpy(&block,&after,16);
        setup_pool_read_block_header(&before,block.previous);
        before.next=block.next;
        setup_pool_write_block_header(&before,block.previous);
        setup_pool_read_block_header(&after,block.next);
        after.previous=block.previous;
        setup_pool_write_block_header(&after,block.next);
    }
}
void SETUP_FAR setup_pool_shutdown(void)
{
    if(!setup_pool_enabled)return;
    if(setup_pool_handle){setup_xms_0a(setup_pool_handle);setup_pool_handle=0;}
    setup_pool_enabled=0;
}
unsigned int SETUP_FAR setup_pool_token_handle(const void SETUP_FAR *p)
{return setup_pools[setup_pool_token_index(p)].handle;}
unsigned long SETUP_FAR setup_pool_token_address(const void SETUP_FAR *p)
{
    unsigned long address=(unsigned long)p+setup_pools[setup_pool_token_index(p)].base;
    ((unsigned int *)&address)[1]&=255;
    return address;
}
unsigned long SETUP_FAR setup_pool_allocation_size(const void SETUP_FAR *p)
{
    struct setup_pool_block block;
    if(!setup_pool_is_token(p))return 0;
    setup_pool_read_block_header(&block,setup_pool_token_address(p)-16);
    return block.size;
}
int SETUP_FAR setup_pool_is_token(const void SETUP_FAR *p)
{
    union setup_pool_pointer address;
    int index;
    address.pointer=(void SETUP_FAR *)p;
    if(address.words[1]<0xf000)return 0;
    index=address.bytes[3]&15;
    if(index>2)return 0;
    address.words[1]&=255;
    if(address.value>=setup_pools[index].size)return 0;
    return 1;
}
int SETUP_FAR setup_pool_copy_to_extended(const void SETUP_FAR *source,void SETUP_FAR *destination,unsigned long size)
{
    unsigned char pair[2];
    unsigned char SETUP_FAR *last;
    if(size&1){
        size--;
        if(setup_pool_token_address(destination)&1){
            setup_pool_copy_from_extended((unsigned char SETUP_FAR *)destination-1,pair,2);
            pair[1]=*(const unsigned char SETUP_FAR *)source;
            setup_pool_copy_to_extended(pair,(unsigned char SETUP_FAR *)destination-1,2);
            (*(const unsigned char SETUP_FAR **)&source)++;
            (*(unsigned long *)&destination)+=1;
        }else{
            setup_pool_copy_from_extended((void SETUP_FAR *)((unsigned long)destination+size),pair,2);
            last=setup_pool_advance_far_pointer((void SETUP_FAR *)source,size);
            pair[0]=*last;
            setup_pool_copy_to_extended(pair,(void SETUP_FAR *)((unsigned long)destination+size),2);
        }
    }
    setup_pool_move.size=size;
    setup_pool_move.source_handle=0;
    setup_pool_move.source=(unsigned long)source;
    setup_pool_move.destination_handle=setup_pool_token_handle(destination);
    setup_pool_move.destination=setup_pool_token_address(destination);
    return setup_xms_0b();
}
int SETUP_FAR setup_pool_copy_from_extended(const void SETUP_FAR *source,void SETUP_FAR *destination,unsigned long size)
{
    unsigned char pair[2];
    unsigned char SETUP_FAR *last;
    if(size&1){
        size--;
        if(setup_pool_token_address(source)&1){
            setup_pool_copy_from_extended((const unsigned char SETUP_FAR *)source-1,pair,2);
            *(unsigned char SETUP_FAR *)destination=pair[1];
            (*(unsigned char SETUP_FAR **)&destination)++;
            (*(unsigned long *)&source)+=1;
        }else{
            setup_pool_copy_from_extended((void SETUP_FAR *)((unsigned long)source+size),pair,2);
            last=setup_pool_advance_far_pointer(destination,size);
            *last=pair[0];
        }
    }
    setup_pool_move.size=size;
    setup_pool_move.source_handle=setup_pool_token_handle(source);
    setup_pool_move.source=setup_pool_token_address(source);
    setup_pool_move.destination_handle=0;
    setup_pool_move.destination=(unsigned long)destination;
    return setup_xms_0b();
}
int SETUP_FAR setup_pool_copy_extended(const void SETUP_FAR *source,void SETUP_FAR *destination,unsigned long size)
{
    setup_pool_move.size=size;
    setup_pool_move.source_handle=setup_pool_token_handle(source);
    setup_pool_move.source=setup_pool_token_address(source);
    setup_pool_move.destination_handle=setup_pool_token_handle(destination);
    setup_pool_move.destination=setup_pool_token_address(destination);
    return setup_xms_0b();
}
void SETUP_FAR * SETUP_FAR setup_pool_advance_far_pointer(void SETUP_FAR *p,long offset)
{return MK_FP(FP_SEG(p)+(unsigned int)(offset>>4),FP_OFF(p)+((unsigned int)offset&15));}
int SETUP_FAR setup_pool_write_block_header(const struct setup_pool_block SETUP_FAR *block,unsigned long address)
{
    setup_pool_move.size=16;
    setup_pool_move.source_handle=0;
    setup_pool_move.source=(unsigned long)block;
    setup_pool_move.destination_handle=setup_pool_handle;
    setup_pool_move.destination=address;
    return setup_xms_0b();
}
int SETUP_FAR setup_pool_read_block_header(struct setup_pool_block SETUP_FAR *block,unsigned long address)
{
    setup_pool_move.size=16;
    setup_pool_move.source_handle=setup_pool_handle;
    setup_pool_move.source=address;
    setup_pool_move.destination_handle=0;
    setup_pool_move.destination=(unsigned long)block;
    return setup_xms_0b();
}
void SETUP_FAR * SETUP_FAR setup_pool_encode_token(int index,unsigned long address)
{
    union setup_pool_pointer p;
    p.value=address-setup_pools[index].base;
    p.bytes[3]|=0xf0|(unsigned char)index;
    return p.pointer;
}
int SETUP_FAR setup_pool_token_index(const void SETUP_FAR *pointer)
{
    union setup_pool_pointer p;
    p.pointer=(void SETUP_FAR *)pointer;
    return p.bytes[3]&15;
}
unsigned long SETUP_FAR setup_pool_query_capacity(register int index,int total)
{
    struct setup_pool_descriptor SETUP_FAR *pool=&setup_pools[index];
    unsigned long capacity,position,start;
    struct setup_pool_block block;
    if(!setup_pool_enabled||!pool->handle||index>=2||pool->free_head==1)return 0;
    start=position=pool->free_head;
    capacity=0;
    do{
        setup_pool_read_block_header(&block,position);
        position=block.next;
        if(!total){if(capacity<block.size)capacity=block.size;}
        else capacity+=block.size;
    }while(start!=position);
    return capacity;
}
void SETUP_FAR setup_pool_record_error(register int error)
{
    const char SETUP_FAR *message;
    if(error<0x80||error==0xa0)return;
    message=setup_pool_error_message;
    if(setup_pool_fatal_errors){setup_file_cleanup();printf(setup_pool_error_format,error,message);exit(1);}
    else if(!setup_pool_error)setup_pool_error=error;
}
void SETUP_FAR setup_pool_set_fatal_errors(int fatal){setup_pool_fatal_errors=fatal;}
int SETUP_FAR setup_pool_take_error(void)
{int error=setup_pool_error;setup_pool_error=0;return error;}
int SETUP_FAR setup_pool_test_transfers(void)
{
    unsigned long available;
    union setup_pool_pointer buffer,saved;
    unsigned char SETUP_FAR *cursor;
    int size,i;
    unsigned char scratch[256];
    setup_pool_error=0;
    if(setup_pool_enabled)return 1;
    available=setup_pool_query_manager();
    if(!available)return 0;
    else if(available>=256)size=256;
    else size=(int)available;
    if(!setup_pool_initialize(size))return 0;
    buffer.pointer=setup_pool_allocate(size,0);
    cursor=scratch;
    for(i=0;i<size;i++){*cursor=(unsigned char)i;cursor++;}
    setup_pool_copy_to_extended(scratch,buffer.pointer,size);
    memset(scratch,0,size);
    setup_pool_copy_from_extended(buffer.pointer,scratch,size);
    cursor=scratch;
    for(i=0;i<size;i++)if(*cursor++!=(unsigned char)i){setup_pool_shutdown();return 0;}
    setup_pool_release(buffer.pointer);
    if(size>=15){
        saved.pointer=buffer.pointer=setup_pool_allocate(15,0);
        for(size=1;size<=5;size++){
            for(i=0;i<size;i++)scratch[i]=(unsigned char)size;
            setup_pool_copy_to_extended(scratch,buffer.pointer,size);
            buffer.pointer=(void SETUP_FAR *)((unsigned long)buffer.pointer+size);
        }
        buffer.pointer=saved.pointer;
        for(size=1;size<=5;size++){
            setup_pool_copy_from_extended(buffer.pointer,scratch,size);
            for(i=0;i<size;i++)if(scratch[i]!=(unsigned char)size){setup_pool_shutdown();return 0;}
            buffer.pointer=(void SETUP_FAR *)((unsigned long)buffer.pointer+size);
        }
    }
    setup_pool_shutdown();
    return !setup_pool_error;
}
int SETUP_FAR setup_pool_test_a20(void)
{
    unsigned char SETUP_FAR *cursor;
    unsigned int i;
    setup_pool_error=0;
    if(!setup_pool_enable_a20())return 0;
    cursor=MK_FP(0xffff,16);
    for(i=0;i<0xffef;i++){*cursor=(unsigned char)i;cursor++;}
    cursor=MK_FP(0xffff,16);
    for(i=0;i<0xffef;i++){
        if(*cursor!=(unsigned char)i){setup_pool_disable_a20();return 0;}
        cursor++;
    }
    setup_pool_disable_a20();
    setup_pool_shutdown();
    return !setup_pool_error;
}
