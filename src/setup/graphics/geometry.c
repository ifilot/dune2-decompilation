/* The text window printer: formatted text in the current window, with word
 * wrap, scrolling, a page prompt and control codes.
 *
 * Segments 0DB7 (000C..0A48) and 0E5B (0009..0079): the printer, and the two
 * routines at the end that keep the mouse pointer away. In the game they are
 * src/dune2/engine/text/window.c and engine/text/winclip.c.
 *
 * SETUP does not print with it: it needs the graphics driver. Of the routines
 * here only setup_geometry_select runs, for window 0.
 *
 * Main data
 *   setup_geometry_windows   the windows (layouts.h). setup_geometry_select
 *                   copies the current one to setup_geometry_x, _y,
 *                   setup_font_screen_width, ...
 *   the cursor      setup_geometry_cursor_x (pixels in the window), _column
 *                   and _cursor_y (text columns and rows)
 *   the pending text   setup_geometry_buffer: characters not drawn yet, with
 *                   their number and their width in pixels
 *
 * How the routines relate
 *   setup_geometry_print takes a format with %s and %d. It reads one
 *   character at a time with setup_geometry_next_character, which keeps one
 *   character of look-ahead over setup_geometry_decode_pair; that one takes
 *   bytes from the insertion or the format and expands a packed pair.
 *   Ordinary characters collect in the pending text until it is wider than
 *   the rest of the line or a control code arrives; then
 *   setup_geometry_flush draws it, breaking at a space, and calls
 *   setup_geometry_scroll at the bottom. With paging on, the scroll waits
 *   at each full page through the prompt callback, setup_geometry_wait.
 *
 * The control codes; "next" is the character behind the code, as a number
 *   1   wait at the prompt          2   next is the background colour
 *   6   next is the text colour     9   tab, to the next column 7, 15, ...
 *   12  clear the window            13  new line
 *   19  tab that clears its way     24  next is the column
 *   25  next is the row             27  next, plus 128, is a character
 *   29  next is a character, not a code */
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <stdarg.h>
#include "../include/geometry.h"

/* [0DB7:000C] Draw a prompt at the right end of the row above the cursor,
 * wait for a key and erase the prompt. The value of
 * setup_geometry_prompt_callback.
 *
 *   length   width of the prompt in characters, plus one
 *   a, b     colours of the text and behind it; 0 takes the other colour of
 *            the window, so the prompt is drawn reversed */
void SETUP_FAR setup_geometry_wait(const char SETUP_FAR *text,int length,int a,int b)
{
    int width=(setup_font_width+setup_width_base)*(length-1);
    int x=((setup_geometry_x+setup_font_screen_width)<<3)-width;
    int y=setup_geometry_y+(setup_font_height+setup_geometry_y_spacing)*(setup_geometry_cursor_y-1);
    setup_font_draw(text,x,y,a?a:setup_geometry_windows[setup_geometry_window_index].background,b?b:setup_geometry_windows[setup_geometry_window_index].foreground);
    if(!setup_geometry_enabled)setup_overlay_reset();
    setup_10d2_073d();setup_key_read();
    if(!setup_geometry_enabled)setup_overlay_window(setup_geometry_window_index);
    setup_geometry_fill(x,y,x+width-1,y+(setup_font_height+setup_geometry_y_spacing)-1,setup_geometry_background);
}

/* [0DB7:00DF] Set the text, length and colours of the page prompt; a null
 * text restores the default, "<MORE>" in reversed colours. Nothing in the
 * program calls it. */
void SETUP_FAR setup_geometry_prompt_set(const char SETUP_FAR *text,int length,int a,int b)
{
    if(text) {setup_geometry_prompt=text;setup_geometry_prompt_length=length;setup_geometry_prompt_a=a;setup_geometry_prompt_b=b;}
    else {setup_geometry_prompt=setup_geometry_default_prompt;setup_geometry_prompt_length=7;setup_geometry_prompt_a=setup_geometry_prompt_b=0;}
}

/* [0DB7:0125] Wait at each full page from now on. Nothing in the program
 * calls it. */
void SETUP_FAR setup_geometry_paging_enable(void) {setup_geometry_paging=1;setup_geometry_lines=0;}

/* [0DB7:0135] Do not wait at a full page. Nothing in the program calls it. */
void SETUP_FAR setup_geometry_paging_disable(void) {setup_geometry_paging=0;}

/* [0DB7:013F] Make a window the current one: copy its record to the variables
 * and work out the number of rows and columns. Returns the index of the
 * window that was current.
 *
 * ORIGINAL: the index is not checked, nor the divisions for a font of size
 * 0. */
int SETUP_FAR setup_geometry_select(int index)
{
    int old=setup_geometry_window_index;
    unsigned int SETUP_FAR *fields;
    setup_geometry_window_index=index;
    fields=(unsigned int SETUP_FAR *)&setup_geometry_windows[index];
    setup_geometry_x=*fields++;
    setup_geometry_y=*fields++;
    setup_font_screen_width=*fields++;
    setup_font_screen_height=*fields++;
    setup_geometry_foreground=*fields++;
    setup_geometry_background=*fields++;
    setup_geometry_cursor_x=*fields++;
    setup_geometry_cursor_y=*fields++;
    setup_geometry_lines=0;
    setup_geometry_column=setup_geometry_cursor_x/(setup_font_width+setup_width_base);
    setup_font_rows=(setup_font_screen_height-setup_geometry_y_spacing)/(setup_font_height+setup_geometry_y_spacing);
    setup_font_pixels=setup_font_screen_width<<3;
    setup_font_columns=setup_font_pixels/(setup_font_width+setup_width_base);
    return old;
}

/* [0DB7:0223] Make a window current and clear it. Returns the index of the
 * window that was current. Nothing in the program calls it. */
int SETUP_FAR setup_geometry_select_clear(int index) {int old=setup_geometry_select(index);setup_geometry_clear();return old;}

/* [0DB7:0242] Fill the current window with its background colour and put the
 * cursor at its top left. */
void SETUP_FAR setup_geometry_clear(void)
{
    int x=setup_geometry_x<<3;
    int y=setup_geometry_y;
    int right=(setup_geometry_x+setup_font_screen_width)<<3;
    int bottom=setup_geometry_y+setup_font_screen_height;
    setup_geometry_fill(x,y,right-1,bottom-1,setup_geometry_background);
    setup_geometry_cursor_x=setup_geometry_column=0;
    setup_geometry_cursor_y=0;setup_geometry_lines=0;
}

/* [0DB7:02A9] Print a number in the current window. Nothing in the program
 * calls it. */
void SETUP_FAR setup_geometry_number(int n) {setup_geometry_print(setup_geometry_decimal_format,n);}

/* [0DB7:02BE] Print formatted text in the current window.
 *
 *   format   text with %s (a far string), %d (an int) and the control codes;
 *            any other character after % is printed with the %
 *
 * The cursor is stored back in the record of the window. The colours that the
 * codes 6 and 2 change last for this call only: the old ones are put back at
 * the end.
 *
 * ORIGINAL: for a null string the two characters %s are printed.
 * ORIGINAL: a string whose last character is % is taken to have ended there,
 * so an s or d that follows %s in the format is read as a second insertion.
 * ORIGINAL: text and code 13 do not change the text column, only the codes
 * for a column or tab, the selection or clearing of a window and a new line
 * made by setup_geometry_flush. A tab counts from there and not from the text
 * in front of it, and from column 7, 15, ... it goes nowhere.
 * ORIGINAL: code 12 does not draw or drop the pending text in front of it;
 * that text appears in the cleared window. */
void SETUP_FAR setup_geometry_print(const char SETUP_FAR *format,...)
{
    int old_x;
    char character;
    char number[10];
    int foreground,background;
    va_list arguments;
    int x,y;
    va_start(arguments,format);
    setup_geometry_wrapped=0;
    setup_geometry_buffer_length=setup_geometry_buffer_width=0;
    setup_geometry_buffer[0]=0;
    setup_geometry_current=setup_geometry_next=0;
    setup_geometry_format=format;
    setup_geometry_insert=0;
    foreground=setup_geometry_foreground;background=setup_geometry_background;
    if(!setup_geometry_enabled)setup_overlay_window(setup_geometry_window_index);
    while(1) {
        character=setup_geometry_next_character();
        if(!character)break;
        if(!setup_geometry_insert && character=='%') {
            switch(tolower(setup_geometry_current)) {
            case 's':
                setup_geometry_insert=va_arg(arguments,char SETUP_FAR *);
                if(setup_geometry_insert) {
                    setup_geometry_saved_second=setup_geometry_next;
                    setup_geometry_current=setup_geometry_next=0;
                    character=setup_geometry_next_character();
                }
                break;
            case 'd':
                setup_geometry_insert=number;
                sprintf(number,setup_geometry_decimal_format,va_arg(arguments,int));
                setup_geometry_saved_second=setup_geometry_next;
                setup_geometry_current=setup_geometry_next=0;
                character=setup_geometry_next_character();
                break;
            default:break;
            }
        }
        switch(character) {
        case 24:
            setup_geometry_flush();
            setup_geometry_column=setup_geometry_next_character();
            setup_geometry_column=setup_geometry_column<0?0:setup_geometry_column;
            setup_geometry_column=setup_font_columns-1<setup_geometry_column?setup_font_columns-1:setup_geometry_column;
column:
            setup_geometry_cursor_x=(setup_font_width+setup_width_base)*setup_geometry_column;
            break;
        case 25:
            setup_geometry_flush();setup_geometry_cursor_y=setup_geometry_next_character();
            setup_geometry_cursor_y=setup_font_rows-1<setup_geometry_cursor_y?setup_font_rows-1:setup_geometry_cursor_y;
            break;
        case 1:
            setup_geometry_flush();
            if(setup_geometry_prompt_callback) {
                if(!setup_geometry_enabled)setup_overlay_reset();
                setup_geometry_prompt_callback(setup_geometry_prompt,setup_geometry_prompt_length,setup_geometry_prompt_a,setup_geometry_prompt_b);
                if(!setup_geometry_enabled)setup_overlay_window(setup_geometry_window_index);
            }
            break;
        case 12:setup_geometry_clear();break;
        case 13:setup_geometry_flush();setup_geometry_lines++;setup_geometry_cursor_x=0;setup_geometry_cursor_y++;break;
        case 2:setup_geometry_flush();setup_geometry_background=setup_geometry_next_character();break;
        case 6:setup_geometry_flush();setup_geometry_foreground=setup_geometry_next_character();break;
        case 9:
            setup_geometry_flush();setup_geometry_column=((setup_geometry_column+8)&0xFFF8)-1;
            if(setup_geometry_column>=setup_font_columns)setup_geometry_column=0;
            goto column;
        case 19:
            setup_geometry_flush();old_x=setup_geometry_cursor_x;x=setup_geometry_x<<3;
            y=setup_geometry_y+(setup_font_height+setup_geometry_y_spacing)*setup_geometry_cursor_y;
            setup_geometry_column=((setup_geometry_column+8)&0xFFF8)-1;
            if(setup_geometry_column>=setup_font_columns) {
                setup_geometry_cursor_x=setup_geometry_column=0;
                setup_geometry_fill(x+old_x,y,x+setup_font_pixels-1,y+(setup_font_height+setup_geometry_y_spacing)-1,setup_geometry_background);
                setup_geometry_lines++;setup_geometry_cursor_y++;
            } else {
                setup_geometry_cursor_x=(setup_font_width+setup_width_base)*setup_geometry_column;
                setup_geometry_fill(x+old_x,y,x+setup_geometry_cursor_x-1,y+(setup_font_height+setup_geometry_y_spacing)-1,setup_geometry_background);
            }
            break;
        case 27:character=(char)128;
        case 29:
            if(character!=(char)128)character=0;
            character+=setup_geometry_next_character();
        default:
            setup_geometry_buffer_width+=setup_character_width(character);
            setup_geometry_buffer[setup_geometry_buffer_length]=character;
            setup_geometry_buffer_length++;
            setup_geometry_buffer[setup_geometry_buffer_length]=0;
            if(setup_geometry_cursor_x+setup_geometry_buffer_width>(unsigned int)setup_font_pixels)setup_geometry_flush();
            break;
        }
    }
    if(setup_geometry_buffer_length!=0)setup_geometry_flush();
    setup_geometry_windows[setup_geometry_window_index].cursor_x=setup_geometry_cursor_x;
    setup_geometry_windows[setup_geometry_window_index].cursor_y=setup_geometry_cursor_y;
#ifdef __BORLANDC__
    /* EXACT: put the two colours back, in the variables and in the record. In
     * C this would give other instructions. */
    asm {
        mov ax,foreground; mov setup_geometry_foreground,ax
        mov bx,setup_geometry_window_index; mov cl,4; shl bx,cl
        mov word ptr setup_geometry_windows[bx+8],ax
        mov ax,background; mov setup_geometry_background,ax
        mov bx,setup_geometry_window_index; mov cl,4; shl bx,cl
        mov word ptr setup_geometry_windows[bx+10],ax
    }
#else
    setup_geometry_foreground=foreground;setup_geometry_windows[setup_geometry_window_index].foreground=foreground;
    setup_geometry_background=background;setup_geometry_windows[setup_geometry_window_index].background=background;
#endif
    if(!setup_geometry_enabled)setup_overlay_reset();
}

/* [0DB7:06AF] Scroll the current window up by one text line and clear the
 * last line. With paging on, a full page first waits at the prompt
 * callback. */
void SETUP_FAR setup_geometry_scroll(void)
{
    int bottom;
    if(setup_geometry_lines>=(int)setup_font_rows-1 && setup_geometry_paging) {
        setup_geometry_lines=0;
        if(setup_geometry_prompt_callback) {
            if(!setup_geometry_enabled)setup_overlay_reset();
            setup_geometry_prompt_callback(setup_geometry_prompt,setup_geometry_prompt_length,setup_geometry_prompt_a,setup_geometry_prompt_b);
            if(!setup_geometry_enabled)setup_overlay_window(setup_geometry_window_index);
        }
    }
    bottom=(setup_font_screen_height/(setup_font_height+setup_geometry_y_spacing)-1)*(setup_font_height+setup_geometry_y_spacing);
    setup_pointer_blit_clipped(setup_geometry_x,setup_geometry_y+(setup_font_height+setup_geometry_y_spacing),setup_geometry_x,setup_geometry_y,setup_font_screen_width,setup_font_screen_height-(setup_font_height+setup_geometry_y_spacing),setup_geometry_enabled,setup_geometry_enabled);
    setup_geometry_fill(setup_geometry_x<<3,setup_geometry_y+bottom,((setup_geometry_x+setup_font_screen_width)<<3)-1,setup_geometry_y+setup_font_screen_height-1,setup_geometry_background);
}

/* [0DB7:07A8] Draw the pending text at the cursor. Text that does not fit the
 * line (less the room of the prompt on the last line of a page) is cut at its
 * last space that fits; without a space the whole text moves to the next line
 * once, and is cut where it fits after that. The rest stays pending and is
 * drawn on the next line by a call of the routine to itself. */
void SETUP_FAR setup_geometry_flush(void)
{
    int fit,width,maximum,x,y;
    char character;
    int length,scan;
    while(setup_geometry_cursor_y>=setup_font_rows) {
        setup_geometry_scroll();
        if(setup_geometry_cursor_y>=setup_font_rows)setup_geometry_cursor_y--;
    }
    x=(setup_geometry_x<<3)+setup_geometry_cursor_x;
    y=setup_geometry_y+(setup_font_height+setup_geometry_y_spacing)*setup_geometry_cursor_y;
    maximum=setup_font_pixels;
    if(setup_geometry_lines>=(int)setup_font_rows-1 && setup_geometry_paging)maximum-=(setup_font_width+setup_width_base)*setup_geometry_prompt_length;
    length=setup_geometry_buffer_length;
    width=setup_geometry_buffer_width;
    if(setup_geometry_cursor_x+width>(unsigned int)maximum) {
        maximum-=setup_geometry_cursor_x;
        fit=0;
        for(scan=length-1;scan>0;scan--) {
            character=setup_geometry_buffer[scan];
            width-=setup_character_width(character);
            if(fit==0 && width<=maximum)fit=scan;
            if(fit!=0 && character==' ') {length=scan;setup_geometry_wrapped=0;break;}
        }
        if(scan==0) {
            if(setup_geometry_cursor_x!=0 && !setup_geometry_wrapped) {length=width=0;setup_geometry_wrapped=1;}
            else length=fit;
        }
    }
    character=setup_geometry_buffer[length];setup_geometry_buffer[length]=0;
    setup_font_draw(setup_geometry_buffer,x,y,setup_geometry_foreground,setup_geometry_background);
    setup_geometry_cursor_x+=width;
    setup_geometry_buffer[length]=character;
    if(character==' ')length++;
    if(setup_geometry_buffer[length]==' ')length++;
    strcpy(setup_geometry_buffer,setup_geometry_buffer+length);
    setup_geometry_buffer_length=strlen(setup_geometry_buffer);
    setup_geometry_buffer_width=setup_string_width(setup_geometry_buffer);
    if(setup_geometry_buffer_length!=0 || setup_geometry_cursor_x>=(unsigned int)setup_font_pixels) {
        setup_geometry_cursor_x=setup_geometry_column=0;
        setup_geometry_cursor_y++;
        setup_geometry_flush();setup_geometry_lines++;
    }
}

/* [0DB7:0943] Fetch the next character and, for a packed pair, the one that
 * follows it. `destination` is two bytes: the character and its follower or
 * 0.
 *
 * The byte comes from the insertion while one is active (then the character
 * saved when it began), else from the format; 0 at the end. A byte with bit 7
 * set is a pair (resources/text.c). */
void SETUP_FAR setup_geometry_decode_pair(char SETUP_FAR *destination)
{
    char extra;
    register char character=extra=0;
    if(setup_geometry_insert!=0) {
        if(*setup_geometry_insert==0) {setup_geometry_insert=0;character=setup_geometry_saved_second;}
        else character=*setup_geometry_insert++;
    }
    if(!character && setup_geometry_format!=0) {
        if(*setup_geometry_format==0)setup_geometry_format=0;
        else character=*setup_geometry_format++;
    }
    if(character&128) {
        character&=127;
        extra=character&7;
        character=(character&120)>>3;
        extra=setup_text_second[(character<<3)+extra];
        character=setup_text_first[character];
    }
    *destination=character;destination++;*destination=extra;
}

/* [0DB7:0A03] The next character of the text, 0 at the end. One character is
 * read ahead, so setup_geometry_current holds the one that follows the
 * result. */
char SETUP_FAR setup_geometry_next_character(void)
{
    char character;
    if(!setup_geometry_current)setup_geometry_decode_pair(&setup_geometry_current);
    character=setup_geometry_current;
    setup_geometry_current=setup_geometry_next;
    setup_geometry_next=0;
    if(!setup_geometry_current)setup_geometry_decode_pair(&setup_geometry_current);
    return character;
}

/* [0E5B:0009] Hide the mouse pointer if it meets the area of a window, until
 * setup_overlay_reset. */
void SETUP_FAR setup_overlay_window(int index)
{
    int x;
    int y,width,height;
    x=setup_geometry_windows[index].x<<3;
    y=setup_geometry_windows[index].y;
    width=setup_geometry_windows[index].width<<3;
    height=setup_geometry_windows[index].height;
    setup_overlay_1235_0191(x,y,x+width-1,y+height-1);
}

/* [0E5B:0070] End what setup_overlay_window began. */
void SETUP_FAR setup_overlay_reset(void)
{
    setup_overlay_1235_028c();
}
