#ifndef DUNE2_SETUP_MEMORY_OPS_H
#define DUNE2_SETUP_MEMORY_OPS_H
#include "../config.h"
void SETUP_FAR setup_memory_copy(const void SETUP_FAR *source,
                             void SETUP_FAR *destination, long size);
const void SETUP_FAR * SETUP_FAR setup_memory_normalize_pointer(const void SETUP_FAR *pointer);
/* memory/copy.asm has one more entry, _setup_decoder_normalize_axdx, for
 * assembly only: the pointer is in DX:AX and comes back there. Both leave a
 * pointer with a segment of F000h or more as it is, because that is a place
 * in extended memory (memory/pool.c). */
#endif
