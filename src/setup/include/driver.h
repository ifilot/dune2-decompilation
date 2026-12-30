#ifndef SETUP_PROJECT_DRIVER_H
#define SETUP_PROJECT_DRIVER_H
#include <stddef.h>

#include "resource.h"
#include "memory_ops.h"
/* The sound drivers (drivers/driver.c, which describes the two kinds of
 * driver). A callable driver is entered at its first byte, with the flags
 * pushed as for an interrupt. */
typedef void (SETUP_FAR *setup_driver_entry)(void);

/* An effect that an engine driver plays: handle of the sequence, or -1, and
 * the working memory the driver needs for it. */
struct setup_driver_slot {
    int handle;
    void SETUP_FAR *buffer;
};

/* One of the three drivers, 38 bytes.
 *   handle       of an engine driver in the host, or -1
 *   name         the driver file
 *   tag          suffix of its sequence files
 *   identifier   suffix of its timbre files
 *   entry        the driver image; its first byte is the entry point of a
 *                callable driver
 *   auxiliary    memory for timbres, of an engine driver
 *   bank         the sequence data; for the sample driver its own copy of
 *                the sample
 *   bank_name    file name of the bank
 *   bank_owner   the index in front of the bank, of a callable driver
 *   bank_flags   1: the bank was allocated here and must be released
 *   timer        timer of a callable driver, or -1 */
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

/* Settings, and members of the three records under names of their own. The
 * letter a stands for the effects and b for the music, but in
 * setup_driver_selected_a and _b it is the other way round. */
extern int setup_driver_enabled_a,setup_driver_enabled_b; /* DS:0F5C, 0F5E */
extern int setup_driver_handle_a,setup_driver_handle_b,setup_driver_sample_handle; /* DS:0A7A, 0ABC, 0AEC */
extern setup_driver_entry setup_driver_entry_a,setup_driver_entry_b; /* DS:0A88, 0ACA */
extern void SETUP_FAR *setup_driver_sample_buffer; /* DS:0B02 */
extern int setup_driver_sample_owned,setup_driver_priority; /* DS:0B0E, 0B12 */
extern int setup_driver_timer; /* DS:0B14 */
extern int setup_driver_selected_a,setup_driver_selected_b,setup_driver_selected_sample; /* DS:09E3, 09E1, 09E5 */
extern char setup_driver_size_format[]; /* DS:0C90 */
extern char setup_driver_extension[]; /* DS:0CA1 */
extern int setup_driver_slot_index; /* DS:0AA2 */
extern struct setup_driver_slot setup_driver_slots[]; /* DS:0AA4 */
extern void SETUP_FAR *setup_driver_bank; /* DS:0A90 */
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
/* More routines of drivers/driver.c. */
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
/* Memory and the monochrome screen. */
unsigned long SETUP_FAR setup_pool_allocation_size(const void SETUP_FAR *);
void SETUP_FAR * SETUP_FAR setup_memory_file_load_aligned(const char SETUP_FAR *);
void SETUP_FAR setup_console_write_at(const char SETUP_FAR *,int,int,int);

/* The driver host, platform/subsystem.asm. Each name is the offset in segment
 * 0E62. The first argument is the handle of a driver, or a timer; the number
 * is the command that the driver gets.
 *   07e0  start the timers and the host     0a87  take a timer
 *   082d  release a timer                   0a5f  start a timer
 *   0b4f  stop a timer                      0b95  set its rate, in hertz
 *   0c11  description of a driver (64h)     0c37  register a driver
 *   0d18  forget a driver                   0d5f  is the device there (65h)
 *   0d65  start a driver (66h)              0955  end a driver (68h)
 * Samples
 *   0e30  select a VOC file (7Bh)           0e36  convert one (85h)
 *   0e3c  state, 2 = playing (7Ch)          0e42  start (7Dh)
 *   0e48  stop (7Eh)                        0e5a  volume, 0..127 (81h)
 * Sequences
 *   0e72  size of working memory (96h)      0e78  register (97h)
 *   0e7e  release (98h)                     0eae  start (AAh)
 *   0eb4  stop (ABh)                        0ec0  state, 1 = playing (AEh)
 *   0ed2  volume and time to reach it (B1h)
 * Timbres
 *   0e84  size of the memory for them (99h) 0e8a  set that memory (9Ah)
 *   0e90  the next one missing (9Bh)        0e96  install one (9Ch)
 * MIDI channels
 *   0f02  send a message (BAh)              0f20  lock a channel (BFh)
 *   0f2c  unlock a channel (C1h) */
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

extern void SETUP_FAR *setup_driver_bank_b; /* DS:0AD2 */
extern void SETUP_FAR *setup_driver_bank_owner_a,*setup_driver_bank_owner_b; /* DS:0A98, 0ADA */
extern char SETUP_FAR *setup_driver_bank_name_a,*setup_driver_bank_name_b; /* DS:0A94, 0AD6 */
extern int setup_driver_bank_flags_a,setup_driver_bank_flags_b; /* DS:0A9C, 0ADE */
extern int setup_driver_sequence_b,setup_driver_secondary_sequence; /* DS:0AE4, 0AEA */
extern void SETUP_FAR *setup_driver_sequence_buffer_b; /* DS:0AE6 */
long SETUP_FAR setup_driver_bank_load_a(const char SETUP_FAR *,void SETUP_FAR *,long); /* 05CF */
long SETUP_FAR setup_driver_bank_load_b(const char SETUP_FAR *,void SETUP_FAR *,long); /* 0718 */
int SETUP_FAR setup_driver_sequence_active_b(void); /* 0889 */
void SETUP_FAR setup_driver_sequence_b_play(int); /* 08ED */
void SETUP_FAR setup_driver_sequence_b_volume(int,int); /* 0900 */
/* Stop, fade, and the files of a bank. */
void SETUP_FAR setup_driver_stop_sequences_a(void); /* stop A sequences */
void SETUP_FAR setup_driver_stop_sequence_b(void); /* stop B sequence */
void SETUP_FAR setup_driver_fade_a(void); /* 0ACF */
void SETUP_FAR setup_driver_fade_b(void); /* 0B52 */
void SETUP_FAR setup_driver_bank_release(int SETUP_FAR *);
const char SETUP_FAR * SETUP_FAR setup_driver_make_bank_name(const char SETUP_FAR *,int SETUP_FAR *);
long SETUP_FAR setup_driver_bank_load(const char SETUP_FAR *,int SETUP_FAR *,void SETUP_FAR *,long);
int SETUP_FAR setup_subsystem_0ec0(int,int);
void SETUP_FAR setup_subsystem_0f2c(int,int);

/* A row of the directory of a timbre file: the two bytes that name a timbre,
 * and its place in the file. -1 in `high` ends the directory. */
struct setup_driver_record {
    signed char low,high;
    long offset;
};
extern struct setup_driver_record setup_driver_record_default,setup_driver_record_all; /* DS:0B16, 0B1C */
char SETUP_FAR * SETUP_FAR setup_driver_make_record_name(const char SETUP_FAR *,int SETUP_FAR *);
unsigned int SETUP_FAR setup_subsystem_0e90(int,int);
void SETUP_FAR setup_subsystem_0e96(int,int,int,void SETUP_FAR *);
int SETUP_FAR setup_driver_records_load(const char SETUP_FAR *,int SETUP_FAR *); /* 0D76 */

/* A driver that can be chosen: its file, the suffix of its sequence files,
 * the calls of its timer routine in a second (0 for an engine driver), and
 * flags: 1 means that setup_driver_call_sequence sends the way of playing
 * first. */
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
extern const char SETUP_FAR *setup_driver_sample_names[]; /* DS:0B22 */
extern struct setup_driver_choice setup_driver_choices_b[],setup_driver_choices_a[]; /* DS:0B3E, 0BE6 */
extern const char SETUP_FAR *setup_driver_name_a,*setup_driver_name_b; /* DS:0A7C, 0ABE */
extern void SETUP_FAR *setup_driver_auxiliary_a,*setup_driver_auxiliary_b; /* DS:0A8C, 0ACE */
extern int setup_driver_timer_a,setup_driver_timer_b; /* DS:0A9E, 0AE0 */
extern char setup_driver_tag_b[4]; /* DS:0AC2 */
extern int setup_driver_choice_flags_b,setup_driver_choice_flags_a; /* DS:0AE2, 0AA0 */
int SETUP_FAR setup_driver_load_context(const char SETUP_FAR *,int SETUP_FAR *,int);
void SETUP_FAR setup_driver_release_context(int SETUP_FAR *);
int SETUP_FAR setup_subsystem_0e72(int);
int SETUP_FAR setup_subsystem_0f20(int);
void SETUP_FAR setup_subsystem_0f02(int,int,int,int);

/* The description that an engine driver gives of itself: at 4 the suffix of
 * its timbre files, at 12 the usual settings of the device. The other members
 * are not used here. */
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
extern char setup_driver_derived_name[14],setup_driver_derived_records[14]; /* DS:1CE0, 1CEE */
extern char setup_driver_dot[],setup_driver_xmi_suffix[],setup_driver_default_prefix[];
extern char setup_driver_alfx_prefix[]; /* DS:0D8A */
extern int setup_driver_callback_sequence,setup_driver_callback_level1,setup_driver_callback_level3; /* DS:0C8E, 1CFE, 1CFC */
void SETUP_FAR setup_driver_callback_delay(int); /* 0875:0000 */

int SETUP_FAR fnsplit(const char SETUP_FAR *,char SETUP_FAR *,char SETUP_FAR *,char SETUP_FAR *,char SETUP_FAR *);

#endif
