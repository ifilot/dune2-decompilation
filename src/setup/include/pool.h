#ifndef DUNE2_SETUP_POOL_H
#define DUNE2_SETUP_POOL_H
#include "../config.h"
struct setup_pool_descriptor {
    unsigned int handle;
    unsigned long base,size,free_head;
};
struct setup_pool_block {
    unsigned long size,previous_block,next,previous;
};
struct setup_pool_move {
    unsigned long size;
    unsigned int source_handle;
    unsigned long source;
    unsigned int destination_handle;
    unsigned long destination;
};
union setup_pool_pointer {
    void SETUP_FAR *pointer;
    unsigned long value;
    unsigned int words[2];
    unsigned char bytes[4];
};
#ifdef __BORLANDC__
/* Exact packed layouts used by descriptor indexing and the XMS move packet. */
typedef char setup_pool_descriptor_size[(sizeof(struct setup_pool_descriptor) == 14) ? 1 : -1];
typedef char setup_pool_block_size[(sizeof(struct setup_pool_block) == 16) ? 1 : -1];
typedef char setup_pool_move_size[(sizeof(struct setup_pool_move) == 16) ? 1 : -1];
typedef char setup_pool_pointer_size[(sizeof(union setup_pool_pointer) == 4) ? 1 : -1];
#endif
extern struct setup_pool_descriptor setup_pools[]; /* DS:1AA0; initializer clears two records */
extern struct setup_pool_move setup_pool_move; /* DS:1AC6 */
extern unsigned long setup_pool_enabled; /* DS:0290 */
extern unsigned long setup_pool_capacity; /* DS:1ABE */
extern unsigned int setup_pool_handle; /* DS:1ABC */
extern int setup_pool_a20_enabled; /* DS:028E */
extern int setup_pool_fatal_errors,setup_pool_error; /* DS:0298/029A */
extern char setup_pool_error_message[],setup_pool_error_format[]; /* DS:029C/02C4 */
unsigned long SETUP_FAR setup_pool_query_manager(void);
int SETUP_FAR setup_pool_initialize(unsigned long);
unsigned long SETUP_FAR setup_pool_largest_free(int);
unsigned long SETUP_FAR setup_pool_free_capacity(int);
int SETUP_FAR setup_pool_enable_a20(void);
void SETUP_FAR setup_pool_disable_a20(void);
void SETUP_FAR * SETUP_FAR setup_pool_allocate(unsigned long,int);
void SETUP_FAR setup_pool_release(void SETUP_FAR *);
void SETUP_FAR setup_pool_shutdown(void);
unsigned int SETUP_FAR setup_pool_token_handle(const void SETUP_FAR *);
unsigned long SETUP_FAR setup_pool_token_address(const void SETUP_FAR *);
unsigned long SETUP_FAR setup_pool_allocation_size(const void SETUP_FAR *);
int SETUP_FAR setup_pool_is_token(const void SETUP_FAR *);
int SETUP_FAR setup_pool_copy_to_extended(const void SETUP_FAR *,void SETUP_FAR *,unsigned long);
int SETUP_FAR setup_pool_copy_from_extended(const void SETUP_FAR *,void SETUP_FAR *,unsigned long);
int SETUP_FAR setup_pool_copy_extended(const void SETUP_FAR *,void SETUP_FAR *,unsigned long);
void SETUP_FAR * SETUP_FAR setup_pool_advance_far_pointer(void SETUP_FAR *,long);
int SETUP_FAR setup_pool_write_block_header(const struct setup_pool_block SETUP_FAR *,unsigned long);
int SETUP_FAR setup_pool_read_block_header(struct setup_pool_block SETUP_FAR *,unsigned long);
void SETUP_FAR * SETUP_FAR setup_pool_encode_token(int,unsigned long);
int SETUP_FAR setup_pool_token_index(const void SETUP_FAR *);
unsigned long SETUP_FAR setup_pool_query_capacity(int,int);
void SETUP_FAR setup_pool_record_error(int);
void SETUP_FAR setup_pool_set_fatal_errors(int);
int SETUP_FAR setup_pool_take_error(void);
int SETUP_FAR setup_pool_test_transfers(void);
int SETUP_FAR setup_pool_test_a20(void);
/* Assembly XMS manager entry points; register-level effects remain external. */
void SETUP_FAR * SETUP_FAR setup_xms_init(void);
unsigned int SETUP_FAR setup_xms_08(int);
unsigned int SETUP_FAR setup_xms_09(unsigned int);
int SETUP_FAR setup_xms_0b(void);
int SETUP_FAR setup_xms_0a(unsigned int);
int SETUP_FAR setup_xms_01(void);
int SETUP_FAR setup_xms_02(void);
int SETUP_FAR setup_xms_03(void);
int SETUP_FAR setup_xms_04(void);
int SETUP_FAR setup_xms_07(void);
unsigned long SETUP_FAR setup_file_preload_capacity(unsigned long);
void SETUP_FAR setup_file_cleanup(void);
#endif
