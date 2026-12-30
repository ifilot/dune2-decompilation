/* The current font, the width of text, and what the program does when
 * conventional memory is exhausted.
 *
 * Segments 0A5E (000D..0071), 0A65 (0002..005E) and 0B4F (000B..00AC): width
 * of text, memory errors, and the choice of a font, three original files. In
 * the game they are engine/text/fontsize.c, engine/memory/memfail.c and
 * engine/text/fontbind.c. */
#include "../include/font.h"
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

/* [0B4F:000B] Make a font the current one: take its sizes and its width
 * table, tell the graphics driver and work out how many text rows and columns
 * the selected window holds. Returns the font that was current before, also
 * for a null pointer, which changes nothing else.
 *
 * The header of a font holds at offset 4 the offset of a block of sizes
 * (height at its byte 4, width at byte 5) and at offset 8 the offset of the
 * width table.
 *
 * ORIGINAL: these offsets are added to the offset part of the pointer only. */
unsigned char SETUP_FAR * SETUP_FAR setup_font_bind(unsigned char SETUP_FAR *font)
{
    unsigned char SETUP_FAR *previous=setup_font_current;
    unsigned char SETUP_FAR *metadata;
    if(font!=0) {
        setup_font_current=font;
        setup_width_table=font+*(unsigned int SETUP_FAR *)(font+8);
        metadata=font+*(unsigned int SETUP_FAR *)(font+4);
        setup_font_height=(signed char)metadata[4];
        setup_font_width=(signed char)metadata[5];
        setup_font_callback();
        setup_font_rows=setup_font_screen_height/setup_font_height;
        setup_font_pixels=setup_font_screen_width<<3;
        setup_font_columns=setup_font_pixels/setup_font_width;
    }
    return previous;
}

/* [0A5E:000D] The width in pixels that a character takes. */
int SETUP_FAR setup_character_width(unsigned char character)
{
    int result;
    result=setup_width_table[character]+setup_width_base;
    return result;
}

/* [0A5E:0033] The width in pixels of a string: the sum of the widths of its
 * characters. */
int SETUP_FAR setup_string_width(const char SETUP_FAR *text)
{
    int length;
    register int total=0;
    register int i;
    length=strlen(text);
    for(i=0;i<length;i++) total+=setup_character_width(*text++);
    return total;
}

/* [0A65:0002] For a program with graphics: restore the video mode, show the
 * message, wait for a key and end the program. Nothing in the program calls
 * it.
 * EXACT: the return after exit, here and in the next routine. */
int SETUP_FAR setup_width_memory_failure(void)
{
    setup_bios_mode_select(9);
    setup_dos_text_print(setup_width_memory_message);
    setup_key_read();
    setup_file_cleanup();
    exit(5);
    return 0;
}

/* [0A65:0038] Print the message and end the program with exit code 5. This is
 * the value of setup_memory_retry, so setup_memory_allocate never tries again
 * and never returns 0 for conventional memory. */
int SETUP_FAR setup_application_retry_default(void)
{
    printf(setup_width_alloc_message);
    setup_file_cleanup();
    exit(5);
    return 0;
}
