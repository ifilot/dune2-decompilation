/* The one-pixel border of a rectangle.
 *
 * Segment 088D, 0007..0075. The game has it in
 * src/dune2/engine/video/border.c. */
#include "../include/border.h"

/* [088D:0007] Draw the top, bottom, left and right edge of a rectangle,
 * through the graphics driver. The corners are pixels of the border. The
 * registers x and y are copies of the first two arguments. */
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
