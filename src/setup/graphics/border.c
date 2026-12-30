#include "../include/border.h"

void SETUP_FAR setup_border_draw(int original_x, int original_y,
                               int right, int bottom, int color)
{
    register int x = original_x;
    register int y = original_y;
    setup_border_line(x,y,right,y,color);
    setup_border_line(x,bottom,right,bottom,color);
    setup_border_line(x,y,x,bottom,color);
    setup_border_line(right,y,right,bottom,color);
}
