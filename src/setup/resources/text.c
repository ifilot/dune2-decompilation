/* The text codec, which packs frequent pairs of letters into one byte, and
 * the lookup of a string in a table of strings.
 *
 * Segment 0879, 000E..0146. The game has it in
 * src/dune2/engine/text/textcode.c.
 *
 * A byte with the top bit set holds in bits 3..6 the number of a first letter
 * in setup_text_first and in bits 0..2 the number of its follower among the
 * eight of that letter in setup_text_second. */
#include "../include/text.h"
extern char setup_text_first[16];
extern char setup_text_second[128];

/* [0879:000E] Pack a string: each pair of letters that the tables have
 * becomes one byte. A byte above 127 is written as 27 and the byte less 128.
 * Returns the length of the result. Nothing in the program calls it.
 *
 * ORIGINAL: the searches go on after a match; no follower occurs twice for a
 * letter, so nothing changes by that. */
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

/* [0879:00B1] Expand a packed string; the other bytes are copied. Returns the
 * length of the result.
 *
 * ORIGINAL: a byte 27 is copied like any other, so the escape of
 * setup_text_encode is not undone here. */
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

/* [0879:011C] String number `index` of a table of strings. The table starts
 * with one 16-bit offset for each string, counted from its start. */
const char SETUP_FAR *setup_text_at(const char SETUP_FAR *resource, unsigned int index)
{
    const unsigned short SETUP_FAR *offsets = (const unsigned short SETUP_FAR *)resource;
    return resource + offsets[index];
}

