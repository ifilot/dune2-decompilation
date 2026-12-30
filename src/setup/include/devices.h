#ifndef DUNE2_SETUP_DEVICES_H
#define DUNE2_SETUP_DEVICES_H
#include "../layouts.h"
#include "ui.h"

/* The menus of devices and the line chosen in each. */
extern struct setup_device setup_devices_digitized[]; /* DS:0094 */
extern struct setup_device setup_devices_music[]; /* DS:00B2 */
extern struct setup_device setup_devices_effects[]; /* DS:00EE */
extern int setup_device_index_digitized; /* DS:1A90 */
extern int setup_device_index_music; /* DS:1A92 */
extern int setup_device_index_effects; /* DS:1A94 */
extern char setup_device_prefix_format[]; /* DS:026D: %c. */
extern unsigned char setup_device_text_attribute; /* DS:1AE0 */

/* The routines for the screen (graphics/screen.c) and the menu (menus.c). */
void SETUP_FAR setup_screen_attribute(unsigned char); /* 06D8:028B */
void SETUP_FAR setup_screen_box(int, int, int, const char SETUP_FAR *); /* 06D8:02F1 */
void SETUP_FAR setup_screen_print(const char SETUP_FAR *); /* 06D8:002C */
void SETUP_FAR setup_screen_print_attribute(const char SETUP_FAR *, unsigned char); /* 06D8:02A1 */
void SETUP_FAR setup_screen_clear_row(int); /* 06D8:0083 */
void SETUP_FAR setup_screen_clear(int, int, int); /* 06D8:04CD */
int SETUP_FAR setup_key_read(void); /* 10D2:07F8 */
int SETUP_FAR setup_device_select(const char SETUP_FAR *,
                                const struct setup_device SETUP_FAR *,
                                int SETUP_FAR *);
int SETUP_FAR setup_ui_select_effects(void); /* 0450:0B6B */
int SETUP_FAR setup_ui_select_digitized(void); /* 0450:0B94 */
#endif
