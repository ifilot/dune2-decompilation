#ifndef DUNE2_SETUP_PREFIXED_RESOURCE_H
#define DUNE2_SETUP_PREFIXED_RESOURCE_H
#include "../files.h"
void SETUP_FAR setup_prefixed_resource_noop(void); /* 0AA4:0009 */
unsigned char SETUP_FAR * SETUP_FAR setup_prefixed_resource_load(const char SETUP_FAR *); /* 0AA4:000E */
#endif
