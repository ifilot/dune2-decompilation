#include "../include/text.h"
extern char setup_text_first[16];
extern char setup_text_second[128];
/* 0879:000E. The searches deliberately continue after a match. */
int setup_text_encode(const unsigned char SETUP_FAR *source,
                      unsigned char SETUP_FAR *destination)
{
    register int length = 0;
    register unsigned char current;
    unsigned char next;
    int first, second;
    while ((current = *source, source++, next = *source, current) != 0) {
        if (current > 127) {
            *destination++ = 27;
            length++;
            current += 128;
        } else {
            for (first = 0; first < 16; first++) {
                if ((unsigned char)setup_text_first[first] == current) {
                    for (second = 0; second < 8; second++) {
                        if ((unsigned char)setup_text_second[(first << 3) + second] == next) {
                            current = (first << 3) | second | 128;
                            source++;
                        }
                    }
                }
            }
        }
        *destination++ = current;
        length++;
    }
    *destination = 0;
    return length;
}

/* 0879:00B1. High-bit bytes expand to pairs. ESC remains a literal ESC;
 * this routine does not undo the encoder's high-byte escape operation. */
int setup_text_decode(const char SETUP_FAR *source, char SETUP_FAR *destination)
{
    register int length = 0;
    register int first;
    register int current;
    while ((current = *source, source++, current) != 0) {
        if (current & 128) {
            current &= 127;
            first = (current & 120) >> 3;
            *destination++ = setup_text_first[first];
            length++;
            current = setup_text_second[(first << 3) + (current & 7)];
        }
        *destination++ = current;
        length++;
    }
    *destination++ = 0;
    return length;
}

/* 0879:011C. Offsets are little-endian 16-bit resource-relative offsets.
 * DOS far pointer arithmetic intentionally retains the source segment. */
const char SETUP_FAR *setup_text_at(const char SETUP_FAR *resource, unsigned int index)
{
    const unsigned short SETUP_FAR *offsets = (const unsigned short SETUP_FAR *)resource;
    return resource + offsets[index];
}

