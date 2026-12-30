#ifndef SETUP_PROJECT_DRIVER_H
#define SETUP_PROJECT_DRIVER_H
#include <stddef.h>

#include "resource.h"
#include "memory_ops.h"
/* Reconstructed driver contracts. Engine services consume handles; the
 * alternative backend uses PUSHF/CALL FAR and returns with IRET. */
typedef void (SETUP_FAR *setup_driver_entry)(void);
struct setup_driver_slot {
    int handle;
    void SETUP_FAR *buffer;
};
struct setup_driver_state {
    int handle;
    const char SETUP_FAR *name;
    char tag[4],identifier[4];
    setup_driver_entry entry;
    void SETUP_FAR *auxiliary;
    void SETUP_FAR *bank;
    char SETUP_FAR *bank_name;
    void SETUP_FAR *bank_owner;
    int bank_flags,timer;
};
extern int setup_driver_enabled_a,setup_driver_enabled_b; /* DS0F5C/0F5E */
extern int setup_driver_handle_a,setup_driver_handle_b,setup_driver_sample_handle; /* DS0A7A/0ABC/0AEC */
extern setup_driver_entry setup_driver_entry_a,setup_driver_entry_b; /* DS0A88/0ACA */
extern void SETUP_FAR *setup_driver_sample_buffer; /* DS0B02 */
extern int setup_driver_sample_owned,setup_driver_priority; /* DS0B0E/0B12 */
extern int setup_driver_timer; /* DS0B14 */
extern int setup_driver_selected_a,setup_driver_selected_b,setup_driver_selected_sample; /* DS09E3/09E1/09E5 */
extern char setup_driver_size_format[]; /* DS0C90 */
extern char setup_driver_extension[]; /* DS0CA1 */
extern int setup_driver_slot_index; /* DS0AA2 */
extern struct setup_driver_slot setup_driver_slots[]; /* DS0AA4 */
extern void SETUP_FAR *setup_driver_bank; /* DS0A90 */
int SETUP_FAR setup_driver_enable_a(int); /* 0B59:000D */
int SETUP_FAR setup_driver_enable_b(int); /* 0B59:006E; returns old A flag */
int SETUP_FAR setup_driver_query_b(void); /* 0B59:00CF */
void SETUP_FAR * SETUP_FAR setup_driver_sample_load(const char SETUP_FAR *,void SETUP_FAR *,unsigned long); /* 010A */
void SETUP_FAR setup_driver_sample_stop(void); /* 01AA */
int SETUP_FAR setup_driver_sample_active(void); /* 01EA */
void SETUP_FAR setup_driver_release(void SETUP_FAR *); /* 0212 */
void SETUP_FAR setup_driver_sample_play(void SETUP_FAR *); /* 022C */
void SETUP_FAR setup_driver_sample_priority(void SETUP_FAR *,int,int); /* 0247 */
int SETUP_FAR setup_driver_initialize(int,int,int); /* 039A */
void SETUP_FAR setup_driver_shutdown(void); /* 03FC */
void SETUP_FAR * SETUP_FAR setup_driver_file_load(const char SETUP_FAR *); /* 0420 */
void SETUP_FAR setup_driver_sequence_play(int); /* 0476 */
void SETUP_FAR setup_driver_sequence_volume(int,int); /* 0489 */
/* Later same-module functions, still separately reconstructed. */
void SETUP_FAR setup_driver_stop_sequences_a(void);
void SETUP_FAR setup_driver_stop_sequence_b(void);
void SETUP_FAR setup_driver_release_b(void);
void SETUP_FAR setup_driver_release_a(void);
void SETUP_FAR setup_driver_sample_cleanup(void);
int SETUP_FAR setup_driver_select_b(int);
int SETUP_FAR setup_driver_select_a(int);
int SETUP_FAR setup_driver_select_sample(int);
void SETUP_FAR setup_driver_load_requests(int SETUP_FAR *,int);
void SETUP_FAR setup_driver_call_sequence(int SETUP_FAR *,int,int);
/* External engine and allocation contracts inferred from stack traffic. */
unsigned long SETUP_FAR setup_pool_allocation_size(const void SETUP_FAR *);
void SETUP_FAR * SETUP_FAR setup_memory_file_load_aligned(const char SETUP_FAR *);
void SETUP_FAR setup_console_write_at(const char SETUP_FAR *,int,int,int);
void SETUP_FAR setup_subsystem_0e36(int,void SETUP_FAR *,int);
void SETUP_FAR setup_subsystem_0e48(int);
int SETUP_FAR setup_subsystem_0e3c(int);
void SETUP_FAR setup_subsystem_0e5a(int,int);
void SETUP_FAR setup_subsystem_0e30(int,void SETUP_FAR *,int);
void SETUP_FAR setup_subsystem_0e42(int);
void SETUP_FAR setup_subsystem_07e0(void);
int SETUP_FAR setup_subsystem_0a87();
void SETUP_FAR setup_subsystem_0b95(int,long);
void SETUP_FAR setup_subsystem_0a5f(int);
void SETUP_FAR setup_subsystem_082d(int);
void SETUP_FAR setup_subsystem_0eb4(int,int);
void SETUP_FAR setup_subsystem_0e7e(int,int);
int SETUP_FAR setup_subsystem_0e78(int,void SETUP_FAR *,int,void SETUP_FAR *,long);
void SETUP_FAR setup_subsystem_0eae(int,int);
void SETUP_FAR setup_subsystem_0ed2(int,int,int,int);
#ifndef __BORLANDC__
unsigned int setup_driver_invoke(setup_driver_entry,unsigned int,unsigned int);
#endif

void SETUP_FAR setup_clock_tick(void);

extern void SETUP_FAR *setup_driver_bank_b; /* DS0AD2 */
extern void SETUP_FAR *setup_driver_bank_owner_a,*setup_driver_bank_owner_b; /* DS0A98/0ADA */
extern char SETUP_FAR *setup_driver_bank_name_a,*setup_driver_bank_name_b; /* DS0A94/0AD6 */
extern int setup_driver_bank_flags_a,setup_driver_bank_flags_b; /* DS0A9C/0ADE */
extern int setup_driver_sequence_b,setup_driver_secondary_sequence; /* DS0AE4/0AEA */
extern void SETUP_FAR *setup_driver_sequence_buffer_b; /* DS0AE6 */
long SETUP_FAR setup_driver_bank_load_a(const char SETUP_FAR *,void SETUP_FAR *,long); /* 05CF */
long SETUP_FAR setup_driver_bank_load_b(const char SETUP_FAR *,void SETUP_FAR *,long); /* 0718 */
int SETUP_FAR setup_driver_sequence_active_b(void); /* 0889 */
void SETUP_FAR setup_driver_sequence_b_play(int); /* 08ED */
void SETUP_FAR setup_driver_sequence_b_volume(int,int); /* 0900 */
/* Driver lifecycle and bank helpers. */
void SETUP_FAR setup_driver_stop_sequences_a(void); /* stop A sequences */
void SETUP_FAR setup_driver_stop_sequence_b(void); /* stop B sequence */
void SETUP_FAR setup_driver_fade_a(void); /* 0ACF */
void SETUP_FAR setup_driver_fade_b(void); /* 0B52 */
void SETUP_FAR setup_driver_bank_release(int SETUP_FAR *);
const char SETUP_FAR * SETUP_FAR setup_driver_make_bank_name(const char SETUP_FAR *,int SETUP_FAR *);
long SETUP_FAR setup_driver_bank_load(const char SETUP_FAR *,int SETUP_FAR *,void SETUP_FAR *,long);
int SETUP_FAR setup_subsystem_0ec0(int,int);
void SETUP_FAR setup_subsystem_0f2c(int,int);
struct setup_driver_record {
    signed char low,high;
    long offset;
};
extern struct setup_driver_record setup_driver_record_default,setup_driver_record_all; /* DS0B16/0B1C */
char SETUP_FAR * SETUP_FAR setup_driver_make_record_name(const char SETUP_FAR *,int SETUP_FAR *);
unsigned int SETUP_FAR setup_subsystem_0e90(int,int);
void SETUP_FAR setup_subsystem_0e96(int,int,int,void SETUP_FAR *);
int SETUP_FAR setup_driver_records_load(const char SETUP_FAR *,int SETUP_FAR *); /* 0D76 */

struct setup_driver_choice {
    const char SETUP_FAR *name;
    const char SETUP_FAR *tag;
    int period,flags;
};
#ifdef __BORLANDC__
typedef char setup_driver_slot_size[(sizeof(struct setup_driver_slot) == 6) ? 1 : -1];
typedef char setup_driver_state_size[(sizeof(struct setup_driver_state) == 38) ? 1 : -1];
typedef char setup_driver_choice_size[(sizeof(struct setup_driver_choice) == 12) ? 1 : -1];
typedef char setup_driver_record_size[(sizeof(struct setup_driver_record) == 6) ? 1 : -1];
typedef char setup_driver_bank_name_offset[(offsetof(struct setup_driver_state, bank_name) == 26) ? 1 : -1];
#endif
extern const char SETUP_FAR *setup_driver_sample_names[]; /* DS0B22 */
extern struct setup_driver_choice setup_driver_choices_b[],setup_driver_choices_a[]; /* DS0B3E/0BE6 */
extern const char SETUP_FAR *setup_driver_name_a,*setup_driver_name_b; /* DS0A7C/0ABE */
extern void SETUP_FAR *setup_driver_auxiliary_a,*setup_driver_auxiliary_b; /* DS0A8C/0ACE */
extern int setup_driver_timer_a,setup_driver_timer_b; /* DS0A9E/0AE0 */
extern char setup_driver_tag_b[4]; /* DS0AC2 */
extern int setup_driver_choice_flags_b,setup_driver_choice_flags_a; /* DS0AE2/0AA0 */
int SETUP_FAR setup_driver_load_context(const char SETUP_FAR *,int SETUP_FAR *,int);
void SETUP_FAR setup_driver_release_context(int SETUP_FAR *);
int SETUP_FAR setup_subsystem_0e72(int);
int SETUP_FAR setup_subsystem_0f20(int);
void SETUP_FAR setup_subsystem_0f02(int,int,int,int);
struct setup_driver_engine_info {
    char unknown0[4],identifier[4],unknown8[4];
    int port,irq,dma,irq_copy;
};
extern char setup_driver_filename_alfx[],setup_driver_tag_adl[],setup_driver_tag_snd[],setup_driver_tag_xmi[];
extern char setup_driver_filename_sbdig[],setup_driver_filename_sbpdig[],setup_driver_env_blaster[];
int SETUP_FAR setup_subsystem_0a87(); /* 0E62:0A87 */
int SETUP_FAR setup_subsystem_0c37(void SETUP_FAR *);
struct setup_driver_engine_info SETUP_FAR * SETUP_FAR setup_subsystem_0c11(int);
int SETUP_FAR setup_subsystem_0d5f(int,int,int,int,int);
void SETUP_FAR setup_subsystem_0d18(int);
void SETUP_FAR setup_subsystem_0d65(int,int,int,int,int);
int SETUP_FAR setup_subsystem_0e84(int);
void SETUP_FAR setup_subsystem_0e8a(int,void SETUP_FAR *,int);
void SETUP_FAR setup_subsystem_0b4f(int);
void SETUP_FAR setup_subsystem_0955(int,void SETUP_FAR *);
extern char setup_driver_derived_name[14],setup_driver_derived_records[14]; /* DS1CE0/1CEE */
extern char setup_driver_dot[],setup_driver_xmi_suffix[],setup_driver_default_prefix[];
extern char setup_driver_alfx_prefix[]; /* DS0D8A */
extern int setup_driver_callback_sequence,setup_driver_callback_level1,setup_driver_callback_level3; /* DS0C8E/1CFE/1CFC */
void SETUP_FAR setup_driver_callback_delay(int); /* 0875:0000 */

int SETUP_FAR fnsplit(const char SETUP_FAR *,char SETUP_FAR *,char SETUP_FAR *,char SETUP_FAR *,char SETUP_FAR *);

#endif
