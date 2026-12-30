#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <stdarg.h>
#include "../include/geometry.h"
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
void SETUP_FAR setup_geometry_prompt_set(const char SETUP_FAR *text,int length,int a,int b)
{
    if(text) {setup_geometry_prompt=text;setup_geometry_prompt_length=length;setup_geometry_prompt_a=a;setup_geometry_prompt_b=b;}
    else {setup_geometry_prompt=setup_geometry_default_prompt;setup_geometry_prompt_length=7;setup_geometry_prompt_a=setup_geometry_prompt_b=0;}
}
void SETUP_FAR setup_geometry_paging_enable(void) {setup_geometry_paging=1;setup_geometry_lines=0;}
void SETUP_FAR setup_geometry_paging_disable(void) {setup_geometry_paging=0;}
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
int SETUP_FAR setup_geometry_select_clear(int index) {int old=setup_geometry_select(index);setup_geometry_clear();return old;}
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
void SETUP_FAR setup_geometry_number(int n) {setup_geometry_print(setup_geometry_decimal_format,n);}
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
    /* Preserve AX across each global assignment and indexed record update. */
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
void SETUP_FAR setup_overlay_reset(void)
{
    setup_overlay_1235_028c();
}
