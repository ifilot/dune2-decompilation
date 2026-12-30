#include "../include/screen.h"
#ifdef __BORLANDC__
#include <conio.h>
#include <bios.h>
#else
void gotoxy(int,int);
int wherey(void),wherex(void),kbhit(void),getch(void);
void sound(unsigned int),delay(unsigned int),nosound(void),clreol(void),textattr(int);
int int86(int,union REGS *,union REGS *);
long biostime(int,long);
#endif
#include <string.h>

/* 06D8:0005 */
void SETUP_FAR setup_screen_fill_background(void)
{
    gotoxy(1,1);
    setup_screen_repeat(0xB0,setup_device_text_attribute,4000);
}
/* 06D8:002C */
void SETUP_FAR setup_screen_print(const char SETUP_FAR *text)
{
    gotoxy((82-strlen(text))>>1,wherey());
    setup_screen_print_attribute(text,setup_device_text_attribute);
}
/* 06D8:0065 */
void SETUP_FAR setup_screen_beep(void)
{
    sound(800);
    delay(200);
    nosound();
}
/* 06D8:0083 */
void SETUP_FAR setup_screen_clear_row(int row)
{
    gotoxy(1,row);
    clreol();
}
/* 06D8:009B */
void SETUP_FAR setup_screen_raw_box(int top, register int width, int height,
                                   const char SETUP_FAR *title)
{
    int i;
    register int left;
    setup_screen_box_registers.h.cl=255;
    setup_screen_box_registers.h.ch=255;
    setup_screen_box_registers.h.ah=1;
    int86(0x10,&setup_screen_box_registers,&setup_screen_box_registers);
    left=(82-width)/2;
    gotoxy(left,top);
    setup_screen_put(0xC9,setup_device_text_attribute);
    setup_screen_repeat(0xCD,setup_device_text_attribute,width-2);
    gotoxy(left+width-1,top);
    setup_screen_put(0xBB,setup_device_text_attribute);
    if(title!=0) {
        gotoxy(left,wherey()+1);
        setup_screen_box_row(width);
        setup_screen_print(title);
        gotoxy(left,wherey()+1);
        setup_screen_put(0xCC,setup_device_text_attribute);
        setup_screen_repeat(0xCD,setup_device_text_attribute,width-2);
        gotoxy(left+width-1,wherey());
        setup_screen_put(0xB9,setup_device_text_attribute);
        height-=2;
    }
    height--;
    if(height!=0) {
        for(i=0;i<height;i++) {
            gotoxy(left,wherey()+1);
            setup_screen_box_row(width);
        }
    } else {}
    gotoxy(left,wherey());
    setup_screen_put(0xC8,setup_device_text_attribute);
    setup_screen_repeat(0xCD,setup_device_text_attribute,width-2);
    gotoxy(left+width-1,wherey());
    setup_screen_put(0xBC,setup_device_text_attribute);
    gotoxy(left,top);
}
/* 06D8:023A */
void SETUP_FAR setup_screen_box_row(int width)
{
    setup_screen_put(0xBA,setup_device_text_attribute);
    setup_screen_repeat(' ',setup_device_text_attribute,width-1);
    gotoxy(wherex()+width-2,wherey());
    setup_screen_put(0xBA,setup_device_text_attribute);
}
/* 06D8:028B: the attribute byte is sign-extended for textattr. */
void SETUP_FAR setup_screen_attribute(unsigned char attribute)
{
    setup_device_text_attribute=attribute;
    textattr((signed char)attribute);
}
/* 06D8:02A1 */
void SETUP_FAR setup_screen_print_attribute(const char SETUP_FAR *text,
                                           unsigned char attribute)
{
    while(*text) setup_screen_put(*text++,attribute);
}
/* 06D8:02C6 */
void SETUP_FAR setup_screen_cursor(void)
{
    setup_screen_cursor_registers.h.ah=2;
    setup_screen_cursor_registers.x.dx=0x1900;
    setup_screen_cursor_registers.h.bh=0;
    int86(0x10,&setup_screen_cursor_registers,&setup_screen_cursor_registers);
}
/* 06D8:02F1 */
void SETUP_FAR setup_screen_box(int top,int width,int height,
                               const char SETUP_FAR *title)
{
    int minimum,current_width,current_height,current_top,steps,i;
    long start,target;
    minimum=width<height?width:height;
    if(minimum<3) {
        setup_screen_raw_box(top,width,height,title);
        setup_screen_shadow(top,width,height);
    } else {
        steps=(minimum-1)/2;
        current_top=top+steps;
        if(minimum==height) {
            current_height=height-(steps*2+1)+1;
            current_width=width-steps*2;
        } else {
            current_width=width-(steps*2+1)+1;
            current_height=height-steps*2;
        }
        for(i=0;i<steps;i++) {
            start=biostime(0,0L);
            target=start+1;
            setup_screen_raw_box(current_top,current_width,current_height,0);
            current_top--;
            current_width+=2;
            current_height+=2;
            while(biostime(0,0L)<target) {}
        }
        setup_screen_raw_box(current_top,current_width,current_height,title);
        setup_screen_shadow(current_top,current_width,current_height);
    }
}
/* 06D8:0424 */
void SETUP_FAR setup_screen_shadow(int top,int width,int height)
{
    int i;
    register int row=top;
    register int column;
    row+=height;
    column=(82-width)/2+1;
    setup_screen_attribute(7);
    gotoxy(column+1,row);
    setup_screen_repeat(0xB0,7,width);
    row=row-height+1;
    column+=width-1;
    for(i=0;i<height-1;i++) {
        gotoxy(column,row);
        setup_screen_put(0xB0,7);
        setup_screen_put(0xB0,7);
        row++;
    }
    setup_screen_attribute(31);
}
/* 06D8:04B8 */
void SETUP_FAR setup_screen_flush_keyboard(void)
{
    while(kbhit()) getch();
}
/* 06D8:04CD */
void SETUP_FAR setup_screen_clear(int top,int width,int height)
{
    int left;
    register int row=top;
    register int i;
    left=(82-width)/2;
    setup_screen_attribute(31);
    for(i=0;i<=height+1;i++) {
        gotoxy(left,row);
        setup_screen_repeat(0xB0,setup_device_text_attribute,width+2);
        row++;
    }
}
