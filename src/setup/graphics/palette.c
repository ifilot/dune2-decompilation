/* The palette: setting it, changing one colour, fading and reading it from a
 * file. A palette is 256 colours of 3 bytes: red, green, blue.
 *
 * Segment 0ADE, 000D..0274. The game has the same unit in
 * src/dune2/engine/video/palette.c. SETUP works in text mode and uses none of
 * it.
 *
 * setup_palette_current holds the colours the hardware has now. All uploads
 * go through setup_126e_0000 (graphics/palette.asm). */
#include "../include/palette.h"
#include <string.h>

/* [0ADE:000D] Fade from the colours now on the screen to the target palette
 * in about duration ticks. Nothing in the program calls it. */
void SETUP_FAR setup_palette_fade_default(const unsigned char SETUP_FAR *target,int duration)
{setup_palette_fade(setup_palette_current,target,duration);}

/* [0ADE:0028] Set the 16 entries of the colour table for the drawing of text:
 * the screen colour of each pixel value of a character. Not a palette, in
 * spite of the name. Nothing in the program calls it. */
void SETUP_FAR setup_palette_apply16(const unsigned char SETUP_FAR *palette)
{setup_palette_callback16(palette,0,15);}

/* [0ADE:0047] Upload a whole palette. */
void SETUP_FAR setup_palette_apply256(const unsigned char SETUP_FAR *palette)
{setup_126e_0000(palette,0,255);}

/* [0ADE:0061] Put one colour into a palette and upload that entry only. A
 * null palette changes nothing. Nothing in the program calls it.
 *
 * ORIGINAL: the index is not checked. */
void SETUP_FAR setup_palette_set_color(unsigned char SETUP_FAR *palette,int index,const unsigned char SETUP_FAR *color)
{
    unsigned char SETUP_FAR *buffer;
    if (!palette) return;
    buffer=palette;
    memcpy(buffer+index*3,color,3);
    setup_126e_0000(palette,index,index);
}

/* [0ADE:00B8] Fade the screen from one palette to another. A copy of `source`
 * is moved towards `target` in steps and each state is uploaded.
 *
 *   duration  in timer ticks, for the component that differs most
 *
 * For another kind of display than 3 the target is uploaded at once. The time
 * for one step of 1 is duration / largest difference, in 1/256 of a tick.
 * Where that is under 2 ticks the step is made larger until the uploads are 2
 * ticks apart.
 *
 * ORIGINAL: the times are signed 16-bit numbers, so a duration of 128 ticks
 * or more does not fit. */
void SETUP_FAR setup_palette_fade(const unsigned char SETUP_FAR *source,const unsigned char SETUP_FAR *target,int duration)
{
    int changed,step,increment,current;
    unsigned long deadline;
    int maximum,ticks,fraction;
    unsigned char buffer[768];
    register int index,value;
    if (!target || !source) return;
    memcpy(buffer,source,768);
    if(setup_palette_video_mode!=3){setup_palette_apply256(target);return;}
    maximum=0;
    for(index=0;index<768;index++){
        value=target[index];current=buffer[index];{register int difference;difference=value-current;difference=difference<0?-difference:difference;
        if(difference>maximum)maximum=difference;}
    }
    ticks=duration<<8;
    if(maximum)ticks/=maximum;
    increment=ticks;
    for(step=1;step<=maximum && ticks<512;step++)ticks+=increment;
    fraction=0;
    deadline=setup_palette_ticks;
    do{
        changed=0;
        fraction+=ticks;
        deadline+=fraction>>8;
        fraction&=255;
        for(index=0;index<768;index++){
            value=target[index];current=buffer[index];
            if(value==current)continue;
            if(current<value){current+=step;current=current<value?current:value;changed=1;}
            if(current>value){current-=step;current=current>value?current:value;changed=1;}
            buffer[index]=current;
        }
        if(changed){setup_palette_apply256(buffer);while(setup_palette_ticks<deadline);}
    }while(changed);
}

/* [0ADE:0255] Read a palette from a file. Nothing in the program calls it. */
void SETUP_FAR setup_palette_load(const char SETUP_FAR *name,unsigned char SETUP_FAR *palette)
{setup_resource_read_file(name,palette,768L);}
