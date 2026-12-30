/* Driver loading, bank/sequence dispatch and driver cleanup.
 * Direct hardware/driver entry calls retain explicit register assembly.
 * The native build preserves local far-call padding through symbolic
 * compiler assembly; this C file is the authoritative implementation.
 */
#include <dos.h>
#include <stdio.h>
#include <string.h>
#include "../include/driver.h"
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
void SETUP_FAR setup_driver_sample_stop(void)
{
    if(setup_driver_sample_active())setup_subsystem_0e48(setup_driver_sample_handle);
    if(setup_driver_sample_owned) {
        setup_memory_free(setup_driver_sample_buffer);
        setup_driver_sample_owned=0;
    }
    setup_driver_sample_buffer=0;
}
int SETUP_FAR setup_driver_sample_active(void)
{
    if(setup_driver_sample_handle!=-1)return setup_subsystem_0e3c(setup_driver_sample_handle)==2;
    return 0;
}
void SETUP_FAR setup_driver_release(void SETUP_FAR *buffer)
{
    if(buffer!=0)setup_memory_free(buffer);
}
void SETUP_FAR setup_driver_sample_play(void SETUP_FAR *buffer)
{
    setup_driver_sample_priority(buffer,255,255);
}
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
void SETUP_FAR setup_driver_shutdown(void)
{
    setup_subsystem_082d(setup_driver_timer);
    setup_driver_timer=-1;
    setup_driver_release_b();setup_driver_release_a();setup_driver_sample_cleanup();
}
void SETUP_FAR * SETUP_FAR setup_driver_file_load(const char SETUP_FAR *name)
{
    if(!setup_file_find_drive(name))return 0;
    if(strstr(name,setup_driver_extension)!=0)return setup_memory_file_load_aligned(name);
    return setup_resource_load(name,32);
}
void SETUP_FAR setup_driver_sequence_play(int sequence)
{
    setup_driver_sequence_volume(sequence,255);
}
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
            asm nop; /* Unreachable byte retained in the original branch. */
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
            asm nop; /* Unreachable byte retained in the original branch. */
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
    if(buffer!=0) {
        buffer=(void SETUP_FAR *)((long)buffer+(int)loaded);
        size-=loaded;
    }
done:
    return total;
}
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
void SETUP_FAR setup_driver_sequence_b_play(int sequence)
{
    setup_driver_sequence_b_volume(sequence,255);
}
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
void SETUP_FAR setup_driver_fade_b(void)
{
    if(setup_driver_handle_b!=-1) {
        if(setup_driver_sequence_b!=-1)setup_subsystem_0ed2(setup_driver_handle_b,setup_driver_sequence_b,0,2000);
    } else if(setup_driver_entry_b!=0)setup_driver_call_sequence(&setup_driver_handle_b,1,0);
}
/* Six-byte file record: two signed selector bytes and a 32-bit file offset. */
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
int SETUP_FAR setup_driver_select_sample(int index)
{
    const char SETUP_FAR *name=setup_driver_sample_names[index];
    if(name!=0) {
        if(!setup_driver_load_context(name,&setup_driver_sample_handle,0))index=0;
    }
    return index;
}
void SETUP_FAR setup_driver_sample_cleanup(void)
{
    setup_driver_release_context(&setup_driver_sample_handle);
}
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
void SETUP_FAR setup_driver_release_a(void)
{
    int i;
    if(setup_driver_handle_a!=-1) {
        i=0;
        goto check;
#ifdef __BORLANDC__
        asm nop; /* Original unreachable relaxation byte. */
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
#define STATE ((struct setup_driver_state SETUP_FAR *)context)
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
        if(!setup_subsystem_0d5f(STATE->handle,info->port,info->irq,info->dma,info->irq_copy)) {
            setup_subsystem_0d18(STATE->handle);
            goto failure;
        }
        setup_subsystem_0d65(STATE->handle,info->port,info->irq,info->dma,info->irq_copy);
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
        do {
#ifdef __BORLANDC__
            asm { db 033h,0c0h; mov bx,10h; pushf; call dword ptr entry; mov status,ax }
#endif
        } while(status&8);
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
