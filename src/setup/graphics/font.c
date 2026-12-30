/* Font binding, character/string measurement and font allocation failures. */
#include "../include/font.h"
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

/* Returns the previous font even for a null input. Relative font pointers
 * update their 16-bit offsets; dimensions retain signed-byte interpretation. */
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

int SETUP_FAR setup_character_width(unsigned char character)
{
    int result;
    result=setup_width_table[character]+setup_width_base;
    return result;
}

/* The length is converted to signed 16-bit before the loop comparison. */
int SETUP_FAR setup_string_width(const char SETUP_FAR *text)
{
    int length;
    register int total=0;
    register int i;
    length=strlen(text);
    for(i=0;i<length;i++) total+=setup_character_width(*text++);
    return total;
}

/* Preserve the original unreachable return after exit, for native identity. */
int SETUP_FAR setup_width_memory_failure(void)
{
    setup_bios_mode_select(9);
    setup_dos_text_print(setup_width_memory_message);
    setup_key_read();
    setup_file_cleanup();
    exit(5);
    return 0;
}

int SETUP_FAR setup_application_retry_default(void)
{
    printf(setup_width_alloc_message);
    setup_file_cleanup();
    exit(5);
    return 0;
}
