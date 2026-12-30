#ifndef DUNE2_SETUP_OVERLAY_H
#define DUNE2_SETUP_OVERLAY_H
#include "../config.h"

/* drivers/overlay.c. setup_overlay_setting is the page that is drawn to, 0
 * for the screen. The two flags belong to the mouse (input/mouse.asm):
 * setup_overlay_input_flag is 1 when a mouse driver was found,
 * setup_overlay_loaded_flag is not 0 while the pointer is switched off. */
int SETUP_FAR setup_file_find_drive(const char SETUP_FAR *name);
extern int setup_overlay_setting;             /* DS:08E7 */
extern unsigned char setup_overlay_input_flag; /* DS:0FE6 */
extern unsigned char setup_overlay_loaded_flag;/* DS:0FE7 */
int SETUP_FAR setup_overlay_set_setting(int value);
int SETUP_FAR setup_overlay_load(const char SETUP_FAR *name, const void SETUP_FAR *argument);
#endif
