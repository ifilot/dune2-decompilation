#ifndef DUNE2_SETUP_BORDER_H
#define DUNE2_SETUP_BORDER_H
#include "../config.h"
extern void (SETUP_FAR * SETUP_FAR setup_border_line)(int,int,int,int,int); /* DS:0EC0 */
void SETUP_FAR setup_border_draw(int x,int y,int right,int bottom,int color); /* 088D:0007 */
#endif
