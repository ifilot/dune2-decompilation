#ifndef DUNE2_SETUP_MEMORY_OPS_H
#define DUNE2_SETUP_MEMORY_OPS_H
#include "../config.h"
void SETUP_FAR setup_memory_copy(const void SETUP_FAR *source,
                             void SETUP_FAR *destination, long size);
const void SETUP_FAR * SETUP_FAR setup_memory_normalize_pointer(const void SETUP_FAR *pointer);
/* _setup_decoder_normalize_axdx (1201:00FA) is an assembly entry:
 * DX:AX pointer in/out, no stack arguments. Preserve every other register.
 * Segments >= F000 are special and retain their original offset.
 */
#endif
