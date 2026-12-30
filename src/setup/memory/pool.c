/* The pool in extended memory: blocks allocated and released in memory above
 * 1 MB, and copies to and from it, through the XMS driver (HIMEM.SYS).
 *
 * Segment 059E, 0001..13A4; one original source file. The game has the same
 * unit with a few differences (src/dune2/engine/memory/xmspool.c).
 *
 * Main data
 *   setup_pool_handle     the one block of extended memory the program
 *                         gets from the driver
 *   setup_pools           its two parts: 0 for setup_memory_allocate, 1 for
 *                         the files that files.c holds in memory
 *   setup_pool_enabled    the entry point of the driver, 0 without one
 *   setup_pool_move       the parameter block of a copy by the driver
 *   struct setup_pool_block   the 16 byte header in front of each block, in
 *                         extended memory. The blocks of a part follow each
 *                         other without gaps; the free ones form a ring.
 *
 * Two kinds of numbers stand for a place in the pool. An address counts the
 * bytes from the start of the block of the driver; headers and routines of
 * this file use it. The rest of the program gets a token, which looks like a
 * far pointer: F0h plus the index of the part in the top byte, and in the low
 * 24 bits the distance from the start of the part. The memory cannot be
 * reached through it, and a sum with it must be worked out on all 32 bits.
 *
 * How the routines relate
 *   setup_pool_initialize sets up the parts, setup_pool_shutdown returns
 *   the memory. Allocate and release work on the headers with
 *   setup_pool_read_block_header and setup_pool_write_block_header. The
 *   three copy routines do the work of setup_memory_copy (memory/copy.asm).
 *   All copies go through setup_xms_0b (platform/hardware.asm); that file
 *   calls setup_pool_record_error when the driver reports an error.
 *
 * What SETUP uses of it: setup_pool_test_transfers, for the question about
 * extended memory. main asks for no extended memory at the start, so for the
 * rest of the time there is no pool. */
#include "../include/pool.h"
#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <dos.h>

/* [059E:0001] Look for the driver and ask it for the size of the largest free
 * block. Returns 0 without a driver or without memory, else that size less
 * 32, the headers of the two parts. */
unsigned long SETUP_FAR setup_pool_query_manager(void)
{
    memset(setup_pools,0,28);
    if(!setup_xms_init())return 0;
    setup_pool_capacity=(unsigned long)setup_xms_08(0)<<10;
    if(!setup_pool_capacity)return 0;
    return setup_pool_capacity-32;
}

/* [059E:005C] Get extended memory and set up the two parts, each as one free
 * block. Returns 1, or 0 if there is no driver or no memory.
 *
 *   requested   size of the first part. The second gets what the files to
 *               be held need, as far as there is memory for it.
 *
 * ORIGINAL: when the second part gets nothing, the first gets all the memory
 * there is, whatever was requested. That is always so in SETUP, because its
 * file catalogue is empty.
 * DEFECT: when `requested` leaves less than 16 bytes, `remaining` wraps round
 * to a large number and no longer limits the second part. The game tests for
 * that; here it does no harm, because that part stays empty. */
int SETUP_FAR setup_pool_initialize(unsigned long requested)
{
    unsigned long kilobytes;
    unsigned long remaining=0;
    struct setup_pool_descriptor SETUP_FAR *pool;
    struct setup_pool_block block;
    if(!setup_pool_enabled&&!setup_pool_query_manager())return 0;
    /* The sizes of the two parts, each with its header. */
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
    /* One block of the driver holds both. */
    kilobytes=(requested+remaining+1023)>>10;
    setup_pool_handle=setup_xms_09((unsigned int)kilobytes);
    if(!setup_pool_handle){setup_pool_enabled=0;return 0;}
    setup_pool_capacity=requested+remaining;
    /* The first part: one free block, alone in its ring. */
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

/* [059E:02BF] The size of the largest free block in part `index`. */
unsigned long SETUP_FAR setup_pool_largest_free(int index)
{return setup_pool_query_capacity(index,0);}

/* [059E:02D3] The size of all free blocks in part `index` together. Nothing
 * in the program calls it. */
unsigned long SETUP_FAR setup_pool_free_capacity(int index)
{return setup_pool_query_capacity(index,1);}

/* [059E:02E8] Take the high memory area, the first 64 KB above 1 MB, and open
 * address line A20 for it; 1 if that worked, else 0. Only setup_pool_test_a20
 * calls it. */
int SETUP_FAR setup_pool_enable_a20(void)
{
    if(!setup_xms_init())return 0;
    if(setup_xms_01()&&(setup_xms_07()||setup_xms_03()))setup_pool_a20_enabled=1;
    return setup_pool_a20_enabled;
}

/* [059E:0320] Undo setup_pool_enable_a20. */
void SETUP_FAR setup_pool_disable_a20(void)
{
    if(setup_pool_a20_enabled){setup_xms_04();setup_xms_02();setup_pool_a20_enabled=0;}
}

/* [059E:033C] Allocate a block in part `index`; returns a token for its data,
 * or 0.
 *
 * The first block in the ring that is large enough is taken. The new block is
 * cut off at its end; if no more than 64 bytes would remain, the whole block
 * is given out. */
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
        /* Take the block out of the ring. */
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
        /* Cut the new block off at the end; it is put into `other`. */
        block.size-=size+16;
        setup_pool_write_block_header(&block,position);
        other.size=size;
        other.previous_block=position;
        other.next=1;
        /* `previous` is not set: it has no meaning until the block is
         * released. */
        position+=block.size+16;
        setup_pool_write_block_header(&other,position);
        end=position+other.size+16;
        /* The block behind it has a new block in front of it. */
        if(pool->base+pool->size>end){
            setup_pool_read_block_header(&block,end);
            block.previous_block=position;
            setup_pool_write_block_header(&block,end);
        }
    }
    return setup_pool_encode_token(index,position+16);
}

/* [059E:05E5] Release a block and join it with the free blocks next to it.
 * Any pointer that is not a token, or whose block is free already, is
 * ignored.
 *
 *   before, after   the headers of the blocks on both sides. If there is
 *                   none, or it is in use, its `next` is 1.
 *   after_after     the header behind `after`; it has to be told when the
 *                   start of the block in front of it changes */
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
    /* The headers of the blocks in front of it and behind it. */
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
        /* Nothing to join: put the block into the ring in front of the
         * head. */
        if(pool->free_head==1){
            pool->free_head=position;
            block.next=block.previous=position;
        }else{
            block.next=pool->free_head;
            setup_pool_read_block_header(&after,block.next);
            block.previous=after.previous;
            after.previous=position;
            /* The ring has one block: it is before and after. */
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
        /* Join with the free block behind it and take its place in the
         * ring. */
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
        /* Join with the free block in front of it, which stays where it is in
         * the ring. */
        if(next!=1){after.previous_block=block.previous_block;setup_pool_write_block_header(&after,next);}
        before.size+=block.size+16;
        setup_pool_write_block_header(&before,block.previous_block);
    }else{
        /* Join all three into `before`. */
        before.size+=block.size+after.size+32;
        setup_pool_write_block_header(&before,block.previous_block);
        if(pool->free_head==next)pool->free_head=block.previous_block;
        if(next_next!=1){after_after.previous_block=block.previous_block;setup_pool_write_block_header(&after_after,next_next);}
        /* Take `after` out of the ring. */
        memcpy(&block,&after,16);
        setup_pool_read_block_header(&before,block.previous);
        before.next=block.next;
        setup_pool_write_block_header(&before,block.previous);
        setup_pool_read_block_header(&after,block.next);
        after.previous=block.previous;
        setup_pool_write_block_header(&after,block.next);
    }
}

/* [059E:0AE0] Give the memory back to the driver. After this
 * setup_pool_allocate returns 0. */
void SETUP_FAR setup_pool_shutdown(void)
{
    if(!setup_pool_enabled)return;
    if(setup_pool_handle){setup_xms_0a(setup_pool_handle);setup_pool_handle=0;}
    setup_pool_enabled=0;
}

/* [059E:0B13] The handle of the driver for a token. */
unsigned int SETUP_FAR setup_pool_token_handle(const void SETUP_FAR *p)
{return setup_pools[setup_pool_token_index(p)].handle;}

/* [059E:0B32] The address for a token. */
unsigned long SETUP_FAR setup_pool_token_address(const void SETUP_FAR *p)
{
    unsigned long address=(unsigned long)p+setup_pools[setup_pool_token_index(p)].base;
    ((unsigned int *)&address)[1]&=255;
    return address;
}

/* [059E:0B70] The size of the block that a token stands for, or 0. The token
 * must be the one that setup_pool_allocate gave. */
unsigned long SETUP_FAR setup_pool_allocation_size(const void SETUP_FAR *p)
{
    struct setup_pool_block block;
    if(!setup_pool_is_token(p))return 0;
    setup_pool_read_block_header(&block,setup_pool_token_address(p)-16);
    return block.size;
}

/* [059E:0BBA] Whether a pointer is a token: 1 or 0.
 *
 * DEFECT: part 2 is accepted, but there are only two; for it the words behind
 * the table are read. */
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

/* [059E:0C15] Copy from conventional memory to the pool; returns the result
 * of setup_xms_0b, 0 for an error.
 *
 * The driver copies an even number of bytes only. For an odd number one byte
 * is copied first, by reading a pair of bytes from the pool, changing one and
 * writing the pair back: the first byte if the destination has an odd
 * address, else the last. */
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

/* [059E:0D4C] Copy from the pool to conventional memory. An odd byte is
 * copied first, as in setup_pool_copy_to_extended. */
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

/* [059E:0E45] Copy inside the pool. The number of bytes must be even. */
int SETUP_FAR setup_pool_copy_extended(const void SETUP_FAR *source,void SETUP_FAR *destination,unsigned long size)
{
    setup_pool_move.size=size;
    setup_pool_move.source_handle=setup_pool_token_handle(source);
    setup_pool_move.source=setup_pool_token_address(source);
    setup_pool_move.destination_handle=setup_pool_token_handle(destination);
    setup_pool_move.destination=setup_pool_token_address(destination);
    return setup_xms_0b();
}

/* [059E:0EA2] An ordinary far pointer moved by any number of bytes. */
void SETUP_FAR * SETUP_FAR setup_pool_advance_far_pointer(void SETUP_FAR *p,long offset)
{return MK_FP(FP_SEG(p)+(unsigned int)(offset>>4),FP_OFF(p)+((unsigned int)offset&15));}

/* [059E:0ECA] Write a header to the pool. */
int SETUP_FAR setup_pool_write_block_header(const struct setup_pool_block SETUP_FAR *block,unsigned long address)
{
    setup_pool_move.size=16;
    setup_pool_move.source_handle=0;
    setup_pool_move.source=(unsigned long)block;
    setup_pool_move.destination_handle=setup_pool_handle;
    setup_pool_move.destination=address;
    return setup_xms_0b();
}

/* [059E:0F08] Read a header from the pool. */
int SETUP_FAR setup_pool_read_block_header(struct setup_pool_block SETUP_FAR *block,unsigned long address)
{
    setup_pool_move.size=16;
    setup_pool_move.source_handle=setup_pool_handle;
    setup_pool_move.source=address;
    setup_pool_move.destination_handle=0;
    setup_pool_move.destination=(unsigned long)block;
    return setup_xms_0b();
}

/* [059E:0F46] The token for an address in part `index`. */
void SETUP_FAR * SETUP_FAR setup_pool_encode_token(int index,unsigned long address)
{
    union setup_pool_pointer p;
    p.value=address-setup_pools[index].base;
    p.bytes[3]|=0xf0|(unsigned char)index;
    return p.pointer;
}

/* [059E:0F7E] The part that a token belongs to. */
int SETUP_FAR setup_pool_token_index(const void SETUP_FAR *pointer)
{
    union setup_pool_pointer p;
    p.pointer=(void SETUP_FAR *)pointer;
    return p.bytes[3]&15;
}

/* [059E:0F9E] Go once round the ring of free blocks in part `index`.
 *
 *   total    0 for the size of the largest block, else of all together */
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

/* [059E:1076] Note an error of the driver. Codes below 80h are no errors, and
 * A0h, all memory in use, is passed over. With setup_pool_fatal_errors set
 * the program cleans up, prints the code with a hint and ends; else the first
 * error is kept for setup_pool_take_error. In the game this routine shows the
 * error on the monochrome screen instead. */
void SETUP_FAR setup_pool_record_error(register int error)
{
    const char SETUP_FAR *message;
    if(error<0x80||error==0xa0)return;
    message=setup_pool_error_message;
    if(setup_pool_fatal_errors){setup_file_cleanup();printf(setup_pool_error_format,error,message);exit(1);}
    else if(!setup_pool_error)setup_pool_error=error;
}

/* [059E:10D2] Choose whether an error of the driver ends the program. Nothing
 * in the program calls it. */
void SETUP_FAR setup_pool_set_fatal_errors(int fatal){setup_pool_fatal_errors=fatal;}

/* [059E:10DD] The error kept by setup_pool_record_error, 0 for none; it is
 * forgotten. Nothing in the program calls it. */
int SETUP_FAR setup_pool_take_error(void)
{int error=setup_pool_error;setup_pool_error=0;return error;}

/* [059E:10F8] Whether extended memory works: 1 or 0. menus.c calls it when
 * the user wants to use this memory. Without a pool it sets one up, copies up
 * to 256 bytes there and back, does the same with pieces of 1 to 5 bytes,
 * which tests odd sizes and addresses, and gives the memory back. With a pool
 * already in use it returns 1 without a test.
 *
 * DEFECT: the results of setup_pool_allocate are not tested. */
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

/* [059E:1323] Whether the high memory area works: fill it with a pattern and
 * read it back; 1 or 0. Only in SETUP, and nothing in the program calls it. */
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
