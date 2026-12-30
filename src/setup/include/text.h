#ifndef DUNE2_SETUP_TEXT_H
#define DUNE2_SETUP_TEXT_H
#include "../config.h"
extern char setup_text_first[16];
extern char setup_text_second[128];
/* Caller supplies room for up to twice the source length plus NUL.
 * These preserve the original codec, including its unusual escape handling. */
int setup_text_encode(const unsigned char SETUP_FAR *source,
                      unsigned char SETUP_FAR *destination);
int setup_text_decode(const char SETUP_FAR *source, char SETUP_FAR *destination);
const char SETUP_FAR *setup_text_at(const char SETUP_FAR *resource, unsigned int index);
signed char setup_ascii_upper(signed char character);
#endif
