#include "../include/palette.h"
#include <string.h>

/* Complete 0ADE:000D..0275 unit: all 616 bytes verified after symbolic linking.
 * Hardware output and resource loading remain explicit dependencies. */
void SETUP_FAR setup_palette_fade_default(const unsigned char SETUP_FAR *target,int duration)
{setup_palette_fade(setup_palette_current,target,duration);}
void SETUP_FAR setup_palette_apply16(const unsigned char SETUP_FAR *palette)
{setup_palette_callback16(palette,0,15);}
void SETUP_FAR setup_palette_apply256(const unsigned char SETUP_FAR *palette)
{setup_126e_0000(palette,0,255);}
void SETUP_FAR setup_palette_set_color(unsigned char SETUP_FAR *palette,int index,const unsigned char SETUP_FAR *color)
{
    unsigned char SETUP_FAR *buffer;
    if (!palette) return;
    buffer=palette;
    memcpy(buffer+index*3,color,3);
    setup_126e_0000(palette,index,index);
}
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
void SETUP_FAR setup_palette_load(const char SETUP_FAR *name,unsigned char SETUP_FAR *palette)
{setup_resource_read_file(name,palette,768L);}
