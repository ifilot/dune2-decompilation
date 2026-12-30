/* The sound drivers: loading and removing them, and the services to play
 * samples, sound effects and music.
 *
 * Segment 0B59, 000D..1ED7; one original source file. The game has the same
 * unit in src/dune2/sound/sounddrv.c, which says more about the drivers and
 * their files.
 *
 * SETUP does not use sound. main calls setup_driver_initialize with 0 for all
 * three drivers, so only the clock is started, and nothing below is reached
 * with a driver in place. The faults noted here do not show.
 *
 * Main data (include/driver.h)
 *   setup_driver_handle_a, ...   the driver of the effects ("a")
 *   setup_driver_handle_b, ...   the driver of the music ("b")
 *   setup_driver_sample_handle, ...   the driver of digitized samples
 *          Each is a record of 38 bytes, struct setup_driver_state; its
 *          members also have names of their own.
 *   setup_driver_slots           up to four effects playing at a time
 *   setup_driver_choices_a, _b, setup_driver_sample_names
 *          the driver files by the numbers used here, 0 to 13
 *
 * Two kinds of driver file
 *   An engine driver (.ADV, .COM) is registered with the driver host
 *   (platform/subsystem.asm) and used through its setup_subsystem_
 *   routines. Its handle is not -1.
 *   A callable driver (.DRV) is entered directly: the flags are pushed and
 *   its first byte is called, so that it can return with IRET. Its handle
 *   is -1 and its entry is not null. BX is the command:
 *      02h  after loading
 *      03h  before the driver is released
 *      04h  DX:AX = the sequence data of a bank
 *      06h  start sequence AX
 *      07h  AX = a channel, always 0 here; AX comes back nonzero while it
 *           plays
 *      09h  AX = byte DX of the data of sequence AX
 *      0Ah  byte DX of the data of sequence AX = CX
 *      0Bh  AX = the last mark that the music has set
 *      10h, 11h  switch off, switch on: AX = 1 effects, 2 music, 4 way of
 *           playing. Both return the flags as they were, so 10h with
 *           AX = 0 only reads them.
 *
 * EXACT: the empty branches, the jumps past an unused NOP and the blocks of
 * assembly are there for the bytes of the original. */
#include <dos.h>
#include <stdio.h>
#include <string.h>
#include "../include/driver.h"

/* [0B59:000D] Turn the effects on or off; returns the previous setting.
 * Turning them off stops those that play. A callable driver is told as well.
 * Nothing in the program calls it. */
int SETUP_FAR setup_driver_enable_a(int enabled)
{
    int previous=setup_driver_enabled_a;
    setup_driver_entry entry;
    setup_driver_enabled_a=enabled;
    if(!enabled)setup_driver_stop_sequences_a();
    if(setup_driver_handle_a==-1 && setup_driver_entry_a!=0) {
        entry=setup_driver_entry_a;
        if(setup_driver_enabled_a==0) {
#ifdef __BORLANDC__
            asm { mov ax,1; mov bx,10h; pushf; call dword ptr entry }
#else
            setup_driver_invoke(entry,1,16);
#endif
        } else {
#ifdef __BORLANDC__
            asm { mov ax,1; mov bx,11h; pushf; call dword ptr entry }
#else
            setup_driver_invoke(entry,1,17);
#endif
        }
    }
    return previous;
}

/* [0B59:006E] Turn the music on or off, as setup_driver_enable_a does for the
 * effects. Nothing in the program calls it.
 *
 * DEFECT: returns the previous setting of the effects, not of the music. */
int SETUP_FAR setup_driver_enable_b(int enabled)
{
    int previous=setup_driver_enabled_a;
    setup_driver_entry entry;
    setup_driver_enabled_b=enabled;
    if(!enabled)setup_driver_stop_sequence_b();
    if(setup_driver_handle_b==-1 && setup_driver_entry_b!=0) {
        entry=setup_driver_entry_b;
        if(setup_driver_enabled_b==0) {
#ifdef __BORLANDC__
            asm { mov ax,2; mov bx,10h; pushf; call dword ptr entry }
#else
            setup_driver_invoke(entry,2,16);
#endif
        } else {
#ifdef __BORLANDC__
            asm { mov ax,2; mov bx,11h; pushf; call dword ptr entry }
#else
            setup_driver_invoke(entry,2,17);
#endif
        }
    }
    return previous;
}

/* [0B59:00CF] The last mark that the music of a callable driver has set, or
 * 0. Nothing in the program calls it. */
int SETUP_FAR setup_driver_query_b(void)
{
    int result=0;
    setup_driver_entry entry;
    if(setup_driver_handle_b==-1 && setup_driver_entry_b!=0) {
        entry=setup_driver_entry_b;
#ifdef __BORLANDC__
        asm { mov bx,0bh; pushf; call dword ptr entry; mov result,ax }
#else
        result=setup_driver_invoke(entry,0,11);
#endif
    }
    return result;
}

/* [0B59:010A] Read a sample file and prepare it for the device. Nothing in
 * the program calls it.
 *
 *   buffer   where to put it, or null for a new block in extended memory
 *   size     the most bytes to read into the buffer
 *   returns  the buffer, or null without a sample driver or the file */
void SETUP_FAR * SETUP_FAR setup_driver_sample_load(const char SETUP_FAR *name,void SETUP_FAR *buffer,unsigned long size)
{
    if(name!=0) {
    if(setup_driver_sample_handle!=-1) {
    if(setup_file_find_drive(name)) {
        if(buffer==0) {
            buffer=setup_resource_load(name,64);
            size=setup_pool_allocation_size(buffer);
        } else size=setup_resource_read_file(name,buffer,size);
        setup_subsystem_0e36(setup_driver_sample_handle,buffer,-1);
        return buffer;
    } else { }
    }
    }
    return 0;
}

/* [0B59:01AA] Stop the sample and release the copy of it that was made
 * here. */
void SETUP_FAR setup_driver_sample_stop(void)
{
    if(setup_driver_sample_active())setup_subsystem_0e48(setup_driver_sample_handle);
    if(setup_driver_sample_owned) {
        setup_memory_free(setup_driver_sample_buffer);
        setup_driver_sample_owned=0;
    }
    setup_driver_sample_buffer=0;
}

/* [0B59:01EA] Is a sample playing? */
int SETUP_FAR setup_driver_sample_active(void)
{
    if(setup_driver_sample_handle!=-1)return setup_subsystem_0e3c(setup_driver_sample_handle)==2;
    return 0;
}

/* [0B59:0212] Release a block of memory; null is ignored. Nothing in the
 * program calls it. */
void SETUP_FAR setup_driver_release(void SETUP_FAR *buffer)
{
    if(buffer!=0)setup_memory_free(buffer);
}

/* [0B59:022C] Play a sample with full priority and volume. A null buffer
 * stops the sample that plays. Nothing in the program calls it. */
void SETUP_FAR setup_driver_sample_play(void SETUP_FAR *buffer)
{
    setup_driver_sample_priority(buffer,255,255);
}

/* [0B59:0247] Play a sample, unless one of a higher priority is playing.
 *
 *   buffer    the sample; null only stops the one that plays
 *   priority  values above 255 count as 255
 *   volume    0..255; the driver gets half of it
 *
 * A sample in extended memory is copied to conventional memory first, and
 * nothing is played when there is no room for it.
 *
 * ORIGINAL: this copy is reported with a line of text on the monochrome
 * screen (graphics/console.asm). */
void SETUP_FAR setup_driver_sample_priority(void SETUP_FAR *buffer,int priority,int volume)
{
    long size;
    if(!setup_driver_enabled_a)return;
    if(setup_driver_sample_handle==-1)return;
    if(buffer==0)priority=256;
    else priority=priority<255?priority:255;
    if(!setup_driver_sample_active())setup_driver_priority=-1;
    if(priority<setup_driver_priority)return;
    setup_driver_sample_stop();
    if(buffer==0)return;
    setup_driver_priority=priority;
    setup_subsystem_0e5a(setup_driver_sample_handle,volume>>1);
    if(setup_pool_is_token(buffer)) {
        sprintf(setup_ui_text_buffer,setup_driver_size_format,buffer);
        setup_console_write_at(setup_ui_text_buffer,0,1,2);
        size=setup_pool_allocation_size(buffer);
        if(setup_memory_largest_block()<size)return;
        setup_driver_sample_buffer=setup_memory_allocate(size,0);
        setup_driver_sample_owned=1;
        setup_memory_copy(buffer,setup_driver_sample_buffer,size);
        buffer=setup_driver_sample_buffer;
    }
    if(buffer!=0) {
        setup_subsystem_0e30(setup_driver_sample_handle,buffer,-1);
        setup_subsystem_0e42(setup_driver_sample_handle);
    }
}

/* [0B59:039A] Start the timers and the clock of the program, which runs 60
 * times a second, and install the three drivers. Always returns 1.
 *
 *   b        the driver of the effects, a row of setup_driver_choices_a
 *   a        the driver of the music, a row of setup_driver_choices_b
 *   sample   a row of setup_driver_sample_names; 0 is none in each
 *
 * The letters of the arguments, and those of setup_driver_selected_a and _b,
 * are crossed: here "a" is the music and "b" the effects. This is so in the
 * names only; the drivers end up in the right places. */
int SETUP_FAR setup_driver_initialize(int b,int a,int sample)
{
    setup_subsystem_07e0();
    setup_driver_timer=setup_subsystem_0a87(4,(unsigned int)FP_SEG(setup_clock_tick));
    setup_subsystem_0b95(setup_driver_timer,60L);
    setup_subsystem_0a5f(setup_driver_timer);
    setup_driver_selected_a=setup_driver_select_b(a);
    setup_driver_selected_b=setup_driver_select_a(b);
    setup_driver_selected_sample=setup_driver_select_sample(sample);
    return 1;
}

/* [0B59:03FC] Stop the clock and remove the three drivers. */
void SETUP_FAR setup_driver_shutdown(void)
{
    setup_subsystem_082d(setup_driver_timer);
    setup_driver_timer=-1;
    setup_driver_release_b();setup_driver_release_a();setup_driver_sample_cleanup();
}

/* [0B59:0420] Load a driver file at offset 0 of a segment and return its
 * address, or null when there is no such file. A .COM file is read by
 * memory/utilities.c, any other as a resource.
 *
 * DEFECT: the block of a .COM file comes from farmalloc and has no flags byte
 * in front of it, but setup_memory_free reads that byte to find the address
 * to free. */
void SETUP_FAR * SETUP_FAR setup_driver_file_load(const char SETUP_FAR *name)
{
    if(!setup_file_find_drive(name))return 0;
    if(strstr(name,setup_driver_extension)!=0)return setup_memory_file_load_aligned(name);
    return setup_resource_load(name,32);
}

/* [0B59:0476] Play an effect at full volume. Nothing in the program calls
 * it. */
void SETUP_FAR setup_driver_sequence_play(int sequence)
{
    setup_driver_sequence_volume(sequence,255);
}

/* [0B59:0489] Play an effect.
 *
 *   sequence  its number in the bank; others than 0..119 are ignored
 *   volume    0..255, which is 89 percent for the driver
 *
 * On an engine driver the effect takes the next of the four slots and ends
 * the effect that was there. With the effects turned off only the numbers 0
 * (stop) and 1 (fade out) pass. */
void SETUP_FAR setup_driver_sequence_volume(int sequence,int volume)
{
    if(sequence<0 || sequence>=120)return;
    if(!setup_driver_enabled_a && sequence>1)return;
    if(setup_driver_handle_a!=-1) {
        if(setup_driver_slots[setup_driver_slot_index].handle!=-1) {
            setup_subsystem_0eb4(setup_driver_handle_a,setup_driver_slots[setup_driver_slot_index].handle);
            setup_subsystem_0e7e(setup_driver_handle_a,setup_driver_slots[setup_driver_slot_index].handle);
            setup_driver_slots[setup_driver_slot_index].handle=-1;
        }
        setup_driver_slots[setup_driver_slot_index].handle=setup_subsystem_0e78(setup_driver_handle_a,setup_driver_bank,sequence,setup_driver_slots[setup_driver_slot_index].buffer,0L);
        setup_driver_load_requests(&setup_driver_handle_a,setup_driver_slots[setup_driver_slot_index].handle);
        setup_subsystem_0eae(setup_driver_handle_a,setup_driver_slots[setup_driver_slot_index].handle);
        setup_subsystem_0ed2(setup_driver_handle_a,setup_driver_slots[setup_driver_slot_index].handle,((volume&255)*90)>>8,0);
        setup_driver_slot_index++;
        if(setup_driver_slot_index>=4)setup_driver_slot_index=0;
    } else setup_driver_call_sequence(&setup_driver_handle_a,sequence,volume);
}

#include <string.h>
#include "../include/driver.h"

/* [0B59:05CF] Load the bank of the effects, a file of sequences. When the
 * music has the same file loaded, its bank is shared. Nothing in the program
 * calls it.
 *
 *   name     base name of the file; null only releases the old bank
 *   buffer   where to put the bank, or null to allocate the memory
 *   size     the size of the buffer
 *   returns  the bytes loaded, 0 for a shared bank or a failure
 *
 * DEFECT: for a null name or a missing file the comparison with the name of
 * the music bank gets a null pointer. */
long SETUP_FAR setup_driver_bank_load_a(const char SETUP_FAR *name,void SETUP_FAR *buffer,long size)
{
    long loaded;
    long total=0;
    setup_driver_entry entry;
    void SETUP_FAR *bank;
    setup_driver_stop_sequences_a();
    if(setup_driver_handle_a==-1 && setup_driver_entry_a==0)goto done;
    if(setup_driver_bank==setup_driver_bank_b) {
        setup_driver_bank=0;setup_driver_bank_owner_a=0;
        setup_driver_bank_name_a=0;setup_driver_bank_flags_a=0;
    } else setup_driver_bank_release(&setup_driver_handle_a);
    if(setup_driver_bank_name_b!=0) {
        if(stricmp(setup_driver_make_bank_name(name,&setup_driver_handle_a),setup_driver_bank_name_b)!=0) {
            goto load;
#ifdef __BORLANDC__
            asm nop; /* EXACT: never reached, but there in the original. */
#endif
        }
            setup_driver_bank=setup_driver_bank_b;
            setup_driver_bank_owner_a=setup_driver_bank_owner_b;
            setup_driver_bank_name_a=setup_driver_bank_name_b;
            setup_driver_bank_flags_a=setup_driver_bank_flags_b;
            if(setup_driver_handle_a==-1) {
                entry=setup_driver_entry_a;bank=setup_driver_bank;
#ifdef __BORLANDC__
                asm { push es; les ax,bank; mov dx,es; pop es; mov bx,4; pushf; call dword ptr entry }
#endif
            }
            return total;
    }
load:
    loaded=setup_driver_bank_load(name,&setup_driver_handle_a,buffer,size);
    total+=loaded;
done:
    return total;
}

/* [0B59:0718] The same as setup_driver_bank_load_a for the music. Nothing in
 * the program calls it. */
long SETUP_FAR setup_driver_bank_load_b(const char SETUP_FAR *name,void SETUP_FAR *buffer,long size)
{
    long loaded;
    long total=0;
    setup_driver_entry entry;
    void SETUP_FAR *bank;
    setup_driver_stop_sequence_b();
    if(setup_driver_handle_b==-1 && setup_driver_entry_b==0)goto done;
    if(setup_driver_bank_b==setup_driver_bank) {
        setup_driver_bank_b=0;setup_driver_bank_owner_b=0;
        setup_driver_bank_name_b=0;setup_driver_bank_flags_b=0;
    } else setup_driver_bank_release(&setup_driver_handle_b);
    if(setup_driver_bank_name_a!=0) {
        if(stricmp(setup_driver_make_bank_name(name,&setup_driver_handle_b),setup_driver_bank_name_a)!=0) {
            goto load;
#ifdef __BORLANDC__
            asm nop; /* EXACT: never reached, but there in the original. */
#endif
        }
            setup_driver_bank_b=setup_driver_bank;
            setup_driver_bank_owner_b=setup_driver_bank_owner_a;
            setup_driver_bank_name_b=setup_driver_bank_name_a;
            setup_driver_bank_flags_b=setup_driver_bank_flags_a;
            if(setup_driver_handle_b==-1) {
                entry=setup_driver_entry_b;bank=setup_driver_bank_b;
#ifdef __BORLANDC__
                asm { push es; les ax,bank; mov dx,es; pop es; mov bx,4; pushf; call dword ptr entry }
#endif
            }
            return total;
    }
load:
    loaded=setup_driver_bank_load(name,&setup_driver_handle_b,buffer,size);
    total+=loaded;
    /* ORIGINAL: this changes the arguments only, to no effect. */
    if(buffer!=0) {
        buffer=(void SETUP_FAR *)((long)buffer+(int)loaded);
        size-=loaded;
    }
done:
    return total;
}

/* [0B59:0889] Is music playing? Nothing in the program calls it. */
int SETUP_FAR setup_driver_sequence_active_b(void)
{
    int result=0;
    setup_driver_entry entry;
    if(setup_driver_handle_b!=-1) {
        if(setup_driver_sequence_b!=-1)return setup_subsystem_0ec0(setup_driver_handle_b,setup_driver_sequence_b)==1;
    } else if(setup_driver_entry_b!=0) {
        entry=setup_driver_entry_b;
#ifdef __BORLANDC__
        asm { mov ax,0; mov bx,7; pushf; call dword ptr entry; mov result,ax }
#endif
    }
    return result;
}

/* [0B59:08ED] Play a piece of music at full volume. Nothing in the program
 * calls it. */
void SETUP_FAR setup_driver_sequence_b_play(int sequence)
{
    setup_driver_sequence_b_volume(sequence,255);
}

/* [0B59:0900] Play a piece of music in place of the one that plays.
 *
 *   sequence  its number in the bank
 *   volume    0..255, which is 89 percent for the driver
 *
 * DEFECT: number 120 passes, but the index of a bank has the numbers
 * 0..119. */
void SETUP_FAR setup_driver_sequence_b_volume(int sequence,int volume)
{
    if(sequence<0 || sequence>120 || !setup_driver_enabled_b)return;
    if(setup_driver_handle_b!=-1) {
        if(setup_driver_sequence_b!=-1) {
            setup_subsystem_0eb4(setup_driver_handle_b,setup_driver_sequence_b);
            setup_subsystem_0e7e(setup_driver_handle_b,setup_driver_sequence_b);
            setup_driver_sequence_b=-1;
        }
        setup_driver_sequence_b=setup_subsystem_0e78(setup_driver_handle_b,setup_driver_bank_b,sequence,setup_driver_sequence_buffer_b,0L);
        setup_driver_load_requests(&setup_driver_handle_b,setup_driver_sequence_b);
        setup_subsystem_0eae(setup_driver_handle_b,setup_driver_sequence_b);
        setup_subsystem_0ed2(setup_driver_handle_b,setup_driver_sequence_b,((volume&255)*90)>>8,0);
    } else if(setup_driver_entry_b!=0)setup_driver_call_sequence(&setup_driver_handle_b,sequence,volume);
}

/* [0B59:09D9] Stop all effects. */
void SETUP_FAR setup_driver_stop_sequences_a(void)
{
    int i;
    if(setup_driver_handle_a!=-1) {
        for(i=0;i<4;i++)if(setup_driver_slots[i].handle!=-1) {
            setup_subsystem_0eb4(setup_driver_handle_a,setup_driver_slots[i].handle);
            setup_subsystem_0e7e(setup_driver_handle_a,setup_driver_slots[i].handle);
            setup_driver_slots[i].handle=-1;
        }
    } else if(setup_driver_entry_a!=0) {
        if(setup_driver_secondary_sequence!=-1) {
            setup_subsystem_0f2c(setup_driver_handle_b,setup_driver_secondary_sequence);
            setup_driver_secondary_sequence=-1;
        }
        setup_driver_call_sequence(&setup_driver_handle_a,0,0);
    }
}

/* [0B59:0A7A] Stop the music. */
void SETUP_FAR setup_driver_stop_sequence_b(void)
{
    if(setup_driver_handle_b!=-1) {
        if(setup_driver_sequence_b!=-1) {
            setup_subsystem_0eb4(setup_driver_handle_b,setup_driver_sequence_b);
            setup_subsystem_0e7e(setup_driver_handle_b,setup_driver_sequence_b);
            setup_driver_sequence_b=-1;
        }
    } else if(setup_driver_entry_b!=0)setup_driver_call_sequence(&setup_driver_handle_b,0,0);
}

/* [0B59:0ACF] Fade all effects out: in two seconds on an engine driver, with
 * sequence 1 on a callable one. Nothing in the program calls it. */
void SETUP_FAR setup_driver_fade_a(void)
{
    int i;
    if(setup_driver_handle_a!=-1) {
        for(i=0;i<4;i++)if(setup_driver_slots[i].handle!=-1)
            setup_subsystem_0ed2(setup_driver_handle_a,setup_driver_slots[i].handle,0,2000);
    } else if(setup_driver_entry_a!=0) {
        if(setup_driver_secondary_sequence!=-1) {
            setup_subsystem_0f2c(setup_driver_handle_b,setup_driver_secondary_sequence);
            setup_driver_secondary_sequence=-1;
        }
        setup_driver_call_sequence(&setup_driver_handle_a,1,0);
    }
}

/* [0B59:0B52] Fade the music out, as setup_driver_fade_a does. Nothing in the
 * program calls it. */
void SETUP_FAR setup_driver_fade_b(void)
{
    if(setup_driver_handle_b!=-1) {
        if(setup_driver_sequence_b!=-1)setup_subsystem_0ed2(setup_driver_handle_b,setup_driver_sequence_b,0,2000);
    } else if(setup_driver_entry_b!=0)setup_driver_call_sequence(&setup_driver_handle_b,1,0);
}

/* [0B59:0B9B] Install the timbres (instrument data) that a registered
 * sequence still needs from the timbre file of the bank.
 *
 *   context   the record of an engine driver
 *   sequence  the handle of the sequence, or -1
 *
 * The driver asks for one timbre after the other, by a word that names it,
 * until it returns 65535. The timbre file starts with a directory of rows of
 * six bytes, struct setup_driver_record; each timbre begins with its own
 * length in a word.
 *
 * DEFECT: a timbre that is not in the file ends the routine; the others that
 * the sequence needs are not looked for.
 * DEFECT: the bytes of the file are compared with their sign extended, so
 * values above 7Fh never match. */
void SETUP_FAR setup_driver_load_requests(int SETUP_FAR *context,int sequence)
{
    register int descriptor=-1;
    char SETUP_FAR *name;
    long position;
    int length;
    struct setup_driver_record record=setup_driver_record_default;
    char SETUP_FAR *payload;
    register unsigned int request;
    if(context==0 || *context==-1 || sequence==-1)return;
    goto next;
again:
    {
        if(descriptor==-1) {
            name=setup_driver_make_record_name(((struct setup_driver_state SETUP_FAR *)context)->bank_name,context);
            if(name==0)return;
            if(!setup_file_find_drive(name))return;
            descriptor=setup_file_open(name,1);
        }
        /* Look for the timbre in the directory and install it. */
        position=0;
        while(record.high!=-1) {
            setup_file_seek(descriptor,position,0);
            setup_file_read(descriptor,&record,6L);
            position+=6;
            if(record.high==-1)continue;
            if(record.high!=(request>>8))continue;
            if(record.low!=(request&255))continue;
            setup_file_seek(descriptor,record.offset,0);
            setup_file_read(descriptor,&length,2L);
            payload=setup_memory_allocate((long)length,0);
            *(int SETUP_FAR *)payload=length;
            length=length-2U;
            if(setup_file_read(descriptor,payload+2,(long)length)==(long)length)
                setup_subsystem_0e96(*context,record.high,record.low,payload);
            setup_memory_free(payload);
            break;
        }
        if(record.high==-1)goto finish;
    }
next:
    request=setup_subsystem_0e90(*context,sequence);
    if(request!=65535U)goto again;
finish:
    if(descriptor!=-1)setup_file_close(descriptor);
}

/* [0B59:0D76] Install all timbres of a timbre file. Returns 1, or 0 when
 * there is no engine driver, no such file or a timbre could not be read in
 * full; that ends the reading. */
int SETUP_FAR setup_driver_records_load(const char SETUP_FAR *filename,int SETUP_FAR *context)
{
    char SETUP_FAR *payload;
    unsigned int length;
    long position=0;
    char SETUP_FAR *name;
    int result=1;
    struct setup_driver_record record=setup_driver_record_all;
    int descriptor;
    if(filename==0 || *context==-1)return 0;
    name=setup_driver_make_record_name(filename,context);
    if(name==0)return 0;
    descriptor=setup_file_open(name,1);
    while(record.high!=-1) {
        setup_file_seek(descriptor,position,0);
        setup_file_read(descriptor,&record,6L);
        position+=6;
        if(record.high==-1)continue;
        setup_file_seek(descriptor,record.offset,0);
        setup_file_read(descriptor,&length,2L);
        payload=setup_memory_allocate((unsigned long)length,0);
        *(unsigned int SETUP_FAR *)payload=length;
        length-=2;
        if(setup_file_read(descriptor,payload+2,(unsigned long)length)==(unsigned long)length)
            setup_subsystem_0e96(*context,record.high,record.low,payload);
        else {
            result=0;
            record.high=-1;
        }
        setup_memory_free(payload);
    }
    setup_file_close(descriptor);
    return result;
}

#include <string.h>
#include "../include/driver.h"

/* [0B59:0EE1] Install a sample driver. Returns its row in
 * setup_driver_sample_names, or 0 when it could not be installed. */
int SETUP_FAR setup_driver_select_sample(int index)
{
    const char SETUP_FAR *name=setup_driver_sample_names[index];
    if(name!=0) {
        if(!setup_driver_load_context(name,&setup_driver_sample_handle,0))index=0;
    }
    return index;
}

/* [0B59:0F2C] Remove the sample driver. */
void SETUP_FAR setup_driver_sample_cleanup(void)
{
    setup_driver_release_context(&setup_driver_sample_handle);
}

/* [0B59:0F3D] Install a music driver, or share that of the effects when it is
 * the same file. Returns its row in setup_driver_choices_b, or 0 when it
 * could not be installed.
 *
 * DEFECT: without an effects driver the comparison gets a null pointer.
 * setup_driver_initialize installs the music first, so that would be so at
 * every start with music. */
int SETUP_FAR setup_driver_select_b(int index)
{
    const char SETUP_FAR *name;
    int flags=setup_driver_choices_b[index].flags;
    int period=setup_driver_choices_b[index].period;
    int size;
    name=setup_driver_choices_b[index].name;
    if(name!=0) {
        if(stricmp(name,setup_driver_name_a)==0)memcpy(&setup_driver_handle_b,&setup_driver_handle_a,38);
        else {
            if(!setup_driver_load_context(name,&setup_driver_handle_b,period))index=0;
            else {
                setup_driver_choice_flags_b=flags;
                if(period==0) {
                    size=setup_subsystem_0e72(setup_driver_handle_b);
                    setup_driver_sequence_buffer_b=setup_memory_allocate((long)size,16);
                    setup_driver_sequence_b=-1;
                }
            }
        }
        memcpy(setup_driver_tag_b,setup_driver_choices_b[index].tag,4);
    }
    return index;
}

/* [0B59:1037] Remove the music driver. One that the effects share is only
 * forgotten here; setup_driver_release_a removes it. */
void SETUP_FAR setup_driver_release_b(void)
{
    if(setup_driver_handle_b!=-1) {
        if(setup_driver_sequence_b!=-1) {
            setup_subsystem_0eb4(setup_driver_handle_b,setup_driver_sequence_b);
            setup_subsystem_0e7e(setup_driver_handle_b,setup_driver_sequence_b);
            setup_driver_sequence_b=-1;
        }
        setup_memory_free(setup_driver_sequence_buffer_b);
        setup_driver_sequence_buffer_b=0;
    }
    if(setup_driver_entry_b==setup_driver_entry_a) {
        setup_driver_entry_b=0;setup_driver_auxiliary_b=0;setup_driver_name_b=0;setup_driver_timer_b=-1;
    } else setup_driver_release_context(&setup_driver_handle_b);
}

/* [0B59:10D4] Install an effects driver, or share that of the music when it
 * is the same file, and make the four slots of an engine driver. Returns its
 * row in setup_driver_choices_a, or 0 when it could not be installed.
 *
 * DEFECT: without a music driver the comparison gets a null pointer.
 * DEFECT: the suffix of the sequence files is stored at the end in the record
 * of the music, setup_driver_tag_b. That of the effects keeps what
 * setup_driver_load_context has put there. */
int SETUP_FAR setup_driver_select_a(int index)
{
    const char SETUP_FAR *name;
    int period;
    int i;
    int size;
    int flags;
    int channel;
    flags=setup_driver_choices_a[index].flags;
    period=setup_driver_choices_a[index].period;
    name=setup_driver_choices_a[index].name;
    if(name!=0) {
        if(stricmp(name,setup_driver_name_b)==0)memcpy(&setup_driver_handle_a,&setup_driver_handle_b,38);
        else {
            if(!setup_driver_load_context(name,&setup_driver_handle_a,period))index=0;
            else {
                if(period==0) {
                    size=setup_subsystem_0e72(setup_driver_handle_a);
                    for(i=0;i<4;i++) {
                        setup_driver_slots[i].buffer=setup_memory_allocate((long)size,16);
                        setup_driver_slots[i].handle=-1;
                    }
                    setup_driver_slot_index=0;
                } else {
                    /* A callable effects driver next to an engine driver for
                     * music on an FM card (rows 8 and 11 to 13). Three
                     * channels are taken from the music, and controllers 79h
                     * and 70h are sent to each.
                     * GUESS: this keeps three voices free for the effects.
                     * The game does not have this part. */
                    switch(setup_driver_selected_a) {
                    case 8:case 11:case 12:case 13:
                        channel=setup_subsystem_0f20(setup_driver_handle_b);
                        setup_subsystem_0f02(setup_driver_handle_b,0xB0|(channel-1),0x79,8);
                        setup_subsystem_0f02(setup_driver_handle_b,0xB0|(channel-1),0x70,64);
                        channel=setup_subsystem_0f20(setup_driver_handle_b);
                        setup_subsystem_0f02(setup_driver_handle_b,0xB0|(channel-1),0x79,7);
                        setup_subsystem_0f02(setup_driver_handle_b,0xB0|(channel-1),0x70,64);
                        channel=setup_subsystem_0f20(setup_driver_handle_b);
                        setup_subsystem_0f02(setup_driver_handle_b,0xB0|(channel-1),0x79,6);
                        setup_subsystem_0f02(setup_driver_handle_b,0xB0|(channel-1),0x70,64);
                        break;
                    default:break;
                    }
                }
                if(flags!=0)setup_driver_choice_flags_a=1;
            }
        }
        memcpy(setup_driver_tag_b,setup_driver_choices_a[index].tag,4);
    }
    return index;
}

/* [0B59:1307] Remove the effects driver and its slots. One that the music
 * still has is only forgotten. */
void SETUP_FAR setup_driver_release_a(void)
{
    int i;
    if(setup_driver_handle_a!=-1) {
        i=0;
        goto check;
#ifdef __BORLANDC__
        asm nop; /* EXACT: never reached, but there in the original. */
#endif
loop:
        {
            if(setup_driver_slots[i].handle!=-1) {
                setup_subsystem_0eb4(setup_driver_handle_a,setup_driver_slots[i].handle);
                setup_subsystem_0e7e(setup_driver_handle_a,setup_driver_slots[i].handle);
                setup_driver_slots[i].handle=-1;
            }
            setup_memory_free(setup_driver_slots[i].buffer);
            setup_driver_slots[i].buffer=0;
            i++;
        }
check:
        if(i<4)goto loop;
    }
    if(setup_driver_entry_b==setup_driver_entry_a) {
        setup_driver_entry_a=0;setup_driver_auxiliary_a=0;setup_driver_name_a=0;setup_driver_timer_a=-1;
    } else setup_driver_release_context(&setup_driver_handle_a);
}
#include <stdlib.h>

/* The record of a driver behind the pointer that the routines take. */
#define STATE ((struct setup_driver_state SETUP_FAR *)context)

/* [0B59:13ED] Load a driver file and start the driver.
 *
 *   context  the record to fill; another driver in it is removed first,
 *            and the same driver stays as it is
 *   period   how often a second the timer calls a callable driver. The
 *            sign is dropped; a negative number also sends command 10h
 *            with AX = 4 (no row of the tables has one). 0 for an engine
 *            driver
 *   returns  1, or 0 when the driver could not be installed
 *
 * For the two Sound Blaster sample drivers the settings A, I and D of the
 * environment variable BLASTER replace port, interrupt and DMA channel.
 *
 * DEFECT: when the device is not found the handle stays in the record
 * although the driver is no longer registered. */
int SETUP_FAR setup_driver_load_context(const char SETUP_FAR *name,int SETUP_FAR *context,int period)
{
    setup_driver_entry entry;
    struct setup_driver_engine_info SETUP_FAR *info;
    char SETUP_FAR *environment;
    char SETUP_FAR *value;
    int auxiliary_size;
    if(name==0)return 0;
    if(!setup_file_find_drive(name))return 0;
    if(STATE->entry!=0) {
        if(stricmp(STATE->name,name)==0)goto success;
        setup_driver_release_context(context);
    }
    entry=STATE->entry=(setup_driver_entry)setup_driver_file_load(name);
    if(STATE->entry==0)return 0;
    /* A callable driver: start it and give its timer routine, at offset 3 of
     * the image, a timer. */
    if(period!=0) {
#ifdef __BORLANDC__
        asm { mov bx,2; pushf; call dword ptr entry }
#endif
        if(period<0) {
#ifdef __BORLANDC__
            asm { mov ax,4; mov bx,10h; pushf; call dword ptr entry }
#endif
        }
        STATE->timer=setup_subsystem_0a87((char SETUP_FAR *)STATE->entry+3);
        if(STATE->timer==-1) {
failure:
            setup_memory_free((void SETUP_FAR *)STATE->entry);
            STATE->entry=0;
            return 0;
        }
        setup_subsystem_0b95(STATE->timer,(long)(period<0?-period:period));
        setup_subsystem_0a5f(STATE->timer);
        strcpy(STATE->tag,stricmp(name,setup_driver_filename_alfx)==0?setup_driver_tag_adl:setup_driver_tag_snd);
    } else {
        /* An engine driver: register it, and take the usual settings from its
         * own description. */
        STATE->handle=setup_subsystem_0c37((void SETUP_FAR *)STATE->entry);
        if(STATE->handle==-1)goto failure;
        info=setup_subsystem_0c11(STATE->handle);
        memcpy(STATE->identifier,info->identifier,4);
        strcpy(STATE->tag,setup_driver_tag_xmi);
        if(stricmp(name,setup_driver_filename_sbdig)==0 || stricmp(name,setup_driver_filename_sbpdig)==0) {
            if((environment=getenv(setup_driver_env_blaster))!=0) {
                if((value=strchr(environment,'A'))!=0) {value++;info->port=strtol(value,0,16);}
                if((value=strchr(environment,'I'))!=0) {value++;info->irq=info->irq_copy=strtol(value,0,10);}
                if((value=strchr(environment,'D'))!=0) {value++;info->dma=strtol(value,0,10);}
            }
        }
        /* Look for the device, and start the driver if it is there. */
        if(!setup_subsystem_0d5f(STATE->handle,info->port,info->irq,info->dma,info->irq_copy)) {
            setup_subsystem_0d18(STATE->handle);
            goto failure;
        }
        setup_subsystem_0d65(STATE->handle,info->port,info->irq,info->dma,info->irq_copy);
        /* Memory for the timbres, if the driver wants any. */
        auxiliary_size=setup_subsystem_0e84(STATE->handle);
        if(auxiliary_size!=0) {
            STATE->auxiliary=setup_memory_allocate((long)auxiliary_size,0);
            setup_subsystem_0e8a(STATE->handle,STATE->auxiliary,auxiliary_size);
        }
    }
    STATE->name=name;
success:
    return 1;
}

/* [0B59:1789] Stop a driver and release it, its timer and its timbre memory.
 * The bank stays. */
void SETUP_FAR setup_driver_release_context(int SETUP_FAR *context)
{
    setup_driver_entry entry;
    if(context!=0) {
        if(STATE->timer!=-1) {
            setup_subsystem_0b4f(STATE->timer);
            setup_subsystem_082d(STATE->timer);
            STATE->timer=-1;
        }
        if(STATE->handle==-1) {
            entry=STATE->entry;
            if(entry!=0) {
#ifdef __BORLANDC__
                asm { mov bx,3; pushf; call dword ptr entry }
#endif
            }
        } else {
            setup_subsystem_0955(STATE->handle,0);
            setup_subsystem_0d18(STATE->handle);
            STATE->handle=-1;
        }
        setup_memory_free((void SETUP_FAR *)STATE->entry);
        setup_memory_free(STATE->auxiliary);
        STATE->auxiliary=0;
        STATE->entry=0;
        STATE->name=0;
    }
}
#undef STATE
#define STATE ((struct setup_driver_state SETUP_FAR *)context)

/* [0B59:186F] Make the name of a sequence file from the base name and the
 * suffix of the driver; an engine driver also takes a .XMI file. Returns
 * the name in setup_driver_derived_name, or null without a driver or such
 * a file. */
const char SETUP_FAR * SETUP_FAR setup_driver_make_bank_name(const char SETUP_FAR *name,int SETUP_FAR *context)
{
    if(name==0 || context==0 || (STATE->handle==-1 && STATE->entry==0))return 0;
    fnsplit(name,0,0,setup_driver_derived_name,0);
    strcat(setup_driver_derived_name,setup_driver_dot);
    strcat(setup_driver_derived_name,STATE->tag);
    if(!setup_file_find_drive(setup_driver_derived_name)) {
        if(STATE->handle!=-1) {
            fnsplit(name,0,0,setup_driver_derived_name,0);
            strcat(setup_driver_derived_name,setup_driver_xmi_suffix);
            if(!setup_file_find_drive(setup_driver_derived_name))return 0;
        } else return 0;
    }
    return setup_driver_derived_name;
}

/* [0B59:195F] Make the name of a timbre file: the base name, or else a
 * default name, with the suffix that the engine driver has given. Returns the
 * name in setup_driver_derived_records, or null without a driver or such a
 * file. */
char SETUP_FAR * SETUP_FAR setup_driver_make_record_name(const char SETUP_FAR *name,int SETUP_FAR *context)
{
    if(name==0 || context==0 || (STATE->handle==-1 && STATE->entry==0))return 0;
    fnsplit(name,0,0,setup_driver_derived_records,0);
    strcat(setup_driver_derived_records,setup_driver_dot);
    strcat(setup_driver_derived_records,STATE->identifier);
    if(!setup_file_find_drive(setup_driver_derived_records)) {
        strcpy(setup_driver_derived_records,setup_driver_default_prefix);
        strcat(setup_driver_derived_records,STATE->identifier);
        if(!setup_file_find_drive(setup_driver_derived_records))return 0;
    }
    return setup_driver_derived_records;
}

/* [0B59:1A33] Load a file of sequences and give it to the driver. The old
 * bank is released once the file is found. The file of a callable driver
 * begins with an index of 120 bytes: for each sequence the number the driver
 * knows it by. For an engine driver all timbres of the bank are installed.
 *
 *   buffer    where to put the bank, or null to allocate the memory
 *   capacity  the size of the buffer
 *   returns   the bytes used, or 0 when there is no such file or not
 *             enough room */
long SETUP_FAR setup_driver_bank_load(const char SETUP_FAR *name,int SETUP_FAR *context,void SETUP_FAR *buffer,long capacity)
{
    long size;
    long total=0;
    const char SETUP_FAR *derived;
    setup_driver_entry entry;
    void SETUP_FAR *bank;
    int descriptor;
    derived=setup_driver_make_bank_name(name,context);
    if(derived==0)return 0;
    setup_driver_bank_release(context);
    STATE->bank_name=setup_memory_allocate((unsigned long)(strlen(derived)+1),0);
    strcpy(STATE->bank_name,derived);
    descriptor=setup_file_open(derived,1);
    size=(long)setup_file_length(descriptor);
    if(buffer!=0) {
        if(size>capacity) {
failed:
            setup_file_close(descriptor);
            setup_memory_free(STATE->bank_name);
            STATE->bank_name=0;
            return 0;
        }
    } else if(setup_memory_largest_block()<size+16L)goto failed;
    if(STATE->handle!=-1) {
        #ifdef __BORLANDC__
        asm { jmp short bank_data; nop }
#else
        goto bank_data;
#endif
    }
    if(buffer!=0) {
        STATE->bank_owner=buffer;
        buffer=(void SETUP_FAR *)((long)buffer+120L);
    } else {
        STATE->bank_owner=setup_memory_allocate(120L,0);
        STATE->bank_flags=1;
    }
    total+=120L;
    size-=120L;
    setup_file_read(descriptor,STATE->bank_owner,120L);
bank_data:
    if(buffer!=0) {
        STATE->bank=buffer;
        buffer=(void SETUP_FAR *)((long)buffer+(int)size);
    } else {
        STATE->bank=setup_memory_allocate(size,32);
        STATE->bank_flags=1;
    }
    total+=size;
    setup_file_read(descriptor,STATE->bank,size);
    setup_file_close(descriptor);
    if(STATE->handle==-1) {
        entry=STATE->entry;
        bank=STATE->bank;
#ifdef __BORLANDC__
        asm { push es; les ax,bank; mov dx,es; pop es; mov bx,4; pushf; call dword ptr entry }
#endif
    } else setup_driver_records_load(name,context);
    return total;
}

/* [0B59:1CA7] Release a bank and its name. */
void SETUP_FAR setup_driver_bank_release(int SETUP_FAR *context)
{
    if(STATE->bank!=0 && STATE->bank_flags!=0) {
        setup_memory_free(STATE->bank);
        setup_memory_free(STATE->bank_owner);
    }
    setup_memory_free(STATE->bank_name);
    STATE->bank_flags=0;STATE->bank_name=0;STATE->bank=0;STATE->bank_owner=0;
}
#undef STATE
#define STATE ((struct setup_driver_state SETUP_FAR *)context)

/* [0B59:1D2F] Start a sequence on a callable driver.
 *
 *   sequence  its number in the bank. The index gives the number the
 *             driver knows it by, a signed byte; -1 is no sequence
 *   volume    0..255, or -1 to leave the sequence alone
 *
 * ALFX.DRV has no volume. Instead bytes 1 and 3 of the sequence are changed
 * in place: byte 1, its priority, and byte 3, an attenuation of 0 to 63. They
 * are put back before the next start. Byte 0 is the channel. Music begins on
 * channel 9, which has no voice; its byte 3 is no attenuation, so it is left
 * as it is.
 *
 * For another driver a negative number is made positive. If the row of the
 * effects driver has flags, the sign also selects the way of playing; the
 * test is the same for the music. */
void SETUP_FAR setup_driver_call_sequence(int SETUP_FAR *context,int sequence,int volume)
{
    int result;
    setup_driver_entry entry=STATE->entry;
    int status;
    if(sequence==-1)return;
    if(entry==0)return;
    if(STATE->bank==0)return;
    sequence=((signed char SETUP_FAR *)STATE->bank_owner)[sequence];
    if(sequence==-1)return;
    if(memcmp(STATE->name,setup_driver_alfx_prefix,4)==0) {
        sequence&=255;
        /* Wait until bit 3 of the flags of the driver is clear. */
        do {
#ifdef __BORLANDC__
            asm { db 033h,0c0h; mov bx,10h; pushf; call dword ptr entry; mov status,ax }
#endif
        } while(status&8);
        /* Put back the two bytes the last start has changed. */
        if(setup_driver_callback_sequence!=-1) {
#ifdef __BORLANDC__
            asm {
                mov cx,setup_driver_callback_level1; mov dx,1
                mov ax,setup_driver_callback_sequence; mov bx,0ah
                pushf; call dword ptr entry
                mov cx,setup_driver_callback_level3; mov dx,3
                mov ax,setup_driver_callback_sequence; mov bx,0ah
                pushf; call dword ptr entry
            }
#endif
            setup_driver_callback_sequence=-1;
        }
#ifdef __BORLANDC__
        asm { mov dx,0; mov ax,sequence; mov bx,9; pushf; call dword ptr entry; mov result,ax }
#endif
        setup_driver_callback_sequence=-1;
        /* `result` is the channel, byte 0 of the sequence. */
        if(volume==-1) {
            goto play;
#ifdef __BORLANDC__
            asm nop;
#endif
        }
        if(result==9) {
            goto play;
#ifdef __BORLANDC__
            asm nop;
#endif
        }
        /* Keep bytes 1 and 3, and scale them by the volume:
         * byte 3 = 63 - (((63 - attenuation) * volume) >> 8)
         * byte 1 = (priority * volume) >> 8 */
        setup_driver_callback_sequence=sequence;
#ifdef __BORLANDC__
        asm {
            mov dx,1; mov ax,sequence; mov bx,9; pushf; call dword ptr entry
            mov setup_driver_callback_level1,ax
            mov dx,3; mov ax,sequence; mov bx,9; pushf; call dword ptr entry
            mov setup_driver_callback_level3,ax
            mov ax,setup_driver_callback_level3; neg ax; add ax,3fh
            mul byte ptr volume; xchg ah,al; db 032h,0e4h; neg ax; add ax,3fh
            db 08bh,0c8h; mov dx,3; mov ax,sequence; mov bx,0ah
            pushf; call dword ptr entry
            mov ax,setup_driver_callback_level1; mov dx,volume; mul dl
            db 08ah,0cch; db 032h,0edh; mov dx,1; mov ax,sequence; mov bx,0ah
            pushf; call dword ptr entry
        }
#endif
play:
#ifdef __BORLANDC__
        asm { mov ax,sequence; mov bx,6; pushf; call dword ptr entry }
#endif
        /* Give the timer routine of the driver the time to stop. */
        if(sequence==0)setup_driver_callback_delay(5);
    } else {
        if(setup_driver_choice_flags_a==1) {
            if(sequence<0) {
#ifdef __BORLANDC__
                asm { mov ax,4; mov bx,11h; pushf; call dword ptr entry }
#endif
            } else {
#ifdef __BORLANDC__
                asm { mov ax,4; mov bx,10h; pushf; call dword ptr entry }
#endif
            }
        }
        sequence=sequence<0?-sequence:sequence;
#ifdef __BORLANDC__
        asm { mov ax,sequence; mov bx,6; pushf; call dword ptr entry }
#endif
    }
}
#undef STATE
