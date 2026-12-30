#ifndef DUNE2_SETUP_RESOURCE_H
#define DUNE2_SETUP_RESOURCE_H
#include "../files.h"
#include "ui.h"

/* resources/load.c. The two tables have 16 entries each, one for each page
 * buffer. */
extern unsigned int setup_resource_segments[]; /* DS:08E9 */
extern unsigned long setup_resource_capacities[]; /* DS:0929 */
void SETUP_FAR * SETUP_FAR setup_resource_slot(unsigned int); /* 0A6A:000F */
unsigned int SETUP_FAR setup_resource_decode3(unsigned int,unsigned int); /* 1292:010E */
unsigned int SETUP_FAR setup_resource_decode4(const void SETUP_FAR *,void SETUP_FAR *,unsigned int); /* 1292:000E */
unsigned long SETUP_FAR setup_resource_read_file(const char SETUP_FAR *,void SETUP_FAR *,unsigned long); /* 0A74:000A */
long SETUP_FAR setup_resource_write_file(const char SETUP_FAR *,const void SETUP_FAR *,long); /* 0A74:004F */
unsigned long SETUP_FAR setup_resource_load_packed(const char SETUP_FAR *,unsigned int,unsigned int,void SETUP_FAR *); /* 0A74:0104 */
unsigned long SETUP_FAR setup_resource_unpack(const void SETUP_FAR *,void SETUP_FAR *); /* 0A74:0244 */
void SETUP_FAR * SETUP_FAR setup_resource_slot_even(unsigned int);
#endif
