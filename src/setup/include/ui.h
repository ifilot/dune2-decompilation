#ifndef DUNE2_SETUP_UI_H
#define DUNE2_SETUP_UI_H
#include "../config.h"

/* Address-assigned names; definitions and complete link layout still pending. */
extern unsigned char setup_ui_config[10]; /* DS:1AD6 */
extern char setup_ui_language_codes[5][4]; /* DS:09CD */
extern char setup_ui_filename_format[]; /* DS:0274: SETUP%s.DIP */
extern char setup_ui_text_buffer[]; /* DS:1C21, shared transient buffer */
extern char SETUP_FAR *setup_ui_resource; /* far pointer stored at DS:1A8C */

int SETUP_FAR setup_ui_select_music(void); /* 0450:0AEB */
int SETUP_FAR setup_ui_select_memory(void); /* 0450:05D5 */
int SETUP_FAR setup_ui_select_mouse(void); /* 0450:0BBD */
int SETUP_FAR setup_ui_confirm(void); /* 0450:0E87 */
/* 0A74:0094; second parameter's meaning remains unproven. */
char SETUP_FAR * SETUP_FAR setup_resource_load(const char SETUP_FAR *, unsigned int);
int SETUP_FAR setup_ui_questions(void); /* 0450:059E */
int SETUP_FAR setup_ui_load_language(const char SETUP_FAR *language); /* 0450:12BF */
char SETUP_FAR * SETUP_FAR setup_ui_text(unsigned int index); /* 0450:132E */
#endif
