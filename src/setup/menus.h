#ifndef SETUP_PROJECT_MENUS_H
#define SETUP_PROJECT_MENUS_H
#include "layouts.h"

#include "config.h"
#include "files.h"

/* The menus, the choice of devices and the texts (menus.c), and what they use
 * of other files. */

/* The numbers of the texts in the files SETUPxxx.DIP. Only those the program
 * uses are here; some texts occur twice. The numbers 14 to 19, the lines
 * about extended memory, stand in setup_ui_select_memory. */
enum setup_menu_text_id {
    SETUP_TEXT_MAIN_MENU_TITLE = 4,
    SETUP_TEXT_WRITE_ERROR_TITLE = 5,
    SETUP_TEXT_WRITE_ERROR_MESSAGE = 6,
    SETUP_TEXT_WRITE_ERROR_HINT = 7,
    SETUP_TEXT_SAVE_SUCCESS = 8,
    SETUP_TEXT_SAVE_CONTINUE = 9,
    SETUP_TEXT_NOT_SAVED = 10,
    SETUP_TEXT_NOT_SAVED_CONTINUE = 11,
    SETUP_TEXT_MEMORY_QUESTION = 21,
    SETUP_TEXT_MEMORY_UNAVAILABLE = 23,
    SETUP_TEXT_MUSIC_LABEL = 26,
    SETUP_TEXT_EFFECTS_LABEL = 27,
    SETUP_TEXT_DIGITIZED_LABEL = 28,
    SETUP_TEXT_MOUSE_LABEL = 29,
    SETUP_TEXT_SAVE_QUESTION = 30,
    SETUP_TEXT_RUN_HINT = 31,
    SETUP_TEXT_QUESTIONS_CHOICE = 32,
    SETUP_TEXT_EXIT_CHOICE = 33,
    SETUP_TEXT_MEMORY_LABEL = 34,
    SETUP_TEXT_MOUSE_YES_CHOICE = 35,
    SETUP_TEXT_MOUSE_NO_CHOICE = 36,
    SETUP_TEXT_MEMORY_YES_CHOICE = 37,
    SETUP_TEXT_MEMORY_NO_CHOICE = 38,
    SETUP_TEXT_YESNO_CHOICES = 39,
    SETUP_TEXT_YES_LABEL = 40,
    SETUP_TEXT_NO_LABEL = 41,
    SETUP_TEXT_MAIN_MENU_CHOICES = 42,
    SETUP_TEXT_DEVICE_CHOICES = 43,
    SETUP_TEXT_ABORT_MESSAGE = 46,
    SETUP_TEXT_WELCOME_TITLE = 48,
    SETUP_TEXT_SETUP_TITLE = 49,
    SETUP_TEXT_WARNING_CONTINUE = 50,
    SETUP_TEXT_WELCOME_MESSAGE = 51,
    SETUP_TEXT_WELCOME_CONTINUE = 52,
    SETUP_TEXT_WELCOME_ABORT = 53,
    SETUP_TEXT_WRITE_FAILURE_EXIT = 55,
    SETUP_TEXT_EXIT_CONTINUE = 56,
    SETUP_TEXT_WRITING_CONFIG = 57,
    SETUP_TEXT_MUSIC_QUESTION = 58,
    SETUP_TEXT_EFFECTS_QUESTION = 59,
    SETUP_TEXT_DIGITIZED_QUESTION = 60,
    SETUP_TEXT_MOUSE_QUESTION = 61,
    SETUP_TEXT_CONFIRM_TITLE = 63,
    SETUP_TEXT_MOUSE_DETECTION_NOTE = 65,
    SETUP_TEXT_MOUSE_WARNING_1 = 66,
    SETUP_TEXT_MOUSE_WARNING_2 = 67,
    SETUP_TEXT_MOUSE_WARNING_3 = 68
};

/* Keys as setup_key_read returns them. A key without a character gives 256
 * minus its BIOS code; the last two are the arrow keys. */
enum setup_menu_key {
    SETUP_KEY_ENTER = 13,
    SETUP_KEY_ESCAPE = 27,
    SETUP_KEY_NAV_RIGHT = 179,
    SETUP_KEY_NAV_LEFT = 181
};

/* The argument of setup_ui_terminate. */
enum setup_exit_presentation {
    SETUP_EXIT_WRITE_FAILURE = 0,
    SETUP_EXIT_MENU = 1,
    SETUP_EXIT_WELCOME_ABORT = 2
};

/* Variables; the data itself is in globals/ui.asm and globals/bss.asm. */
extern unsigned char setup_ui_config[SETUP_CONFIG_SIZE];
extern unsigned char setup_device_text_attribute;
extern struct setup_device setup_devices_digitized[];
extern struct setup_device setup_devices_music[];
extern struct setup_device setup_devices_effects[];
extern int setup_device_index_digitized;
extern int setup_device_index_music;
extern int setup_device_index_effects;
extern char setup_device_prefix_format[];
extern char setup_menu_read_name[];
extern char setup_menu_write_name[];
extern char setup_questions_marker[];
extern char setup_questions_answer[2];
extern char setup_ui_language_codes[5][4];
extern char setup_ui_filename_format[];
extern char setup_ui_text_buffer[];
extern char SETUP_FAR *setup_ui_resource;
extern union setup_termination_regs setup_termination_registers;

void SETUP_FAR setup_menu_main(int, char SETUP_FAR * SETUP_FAR *);
int SETUP_FAR setup_ui_questions(void);
int SETUP_FAR setup_ui_select_memory(void);
int SETUP_FAR setup_ui_select_mouse(void);
int SETUP_FAR setup_ui_select_music(void);
int SETUP_FAR setup_ui_select_effects(void);
int SETUP_FAR setup_ui_select_digitized(void);
int SETUP_FAR setup_ui_confirm(void);
int SETUP_FAR setup_ui_yesno(const char SETUP_FAR *);
int SETUP_FAR setup_device_select(const char SETUP_FAR *,
                                const struct setup_device SETUP_FAR *,
                                int SETUP_FAR *);
int SETUP_FAR setup_ui_load_language(const char SETUP_FAR *);
char SETUP_FAR * SETUP_FAR setup_ui_text(unsigned int);
/* The argument is one of SETUP_EXIT_...; the exit code of the program is 0
 * for each. */
void SETUP_FAR setup_ui_terminate(int presentation);

/* Screen (graphics/screen.c, platform/video.asm), keys (input/keyboard.asm),
 * mouse (platform/mouse.asm), and texts and files (resources). */
void SETUP_FAR setup_video_mode3(void);
void SETUP_FAR setup_screen_attribute(unsigned char);
void SETUP_FAR setup_screen_box(int, int, int, const char SETUP_FAR *);
void SETUP_FAR setup_screen_print(const char SETUP_FAR *);
void SETUP_FAR setup_screen_print_attribute(const char SETUP_FAR *, unsigned char);
void SETUP_FAR setup_screen_clear_row(int);
void SETUP_FAR setup_screen_clear(int, int, int);
void SETUP_FAR setup_screen_beep(void);
void SETUP_FAR setup_screen_flush_keyboard(void);
void SETUP_FAR setup_screen_fill_background(void);
int SETUP_FAR setup_key_read(void);
signed char SETUP_FAR setup_questions_mouse_probe(void);
const char SETUP_FAR *setup_text_at(const char SETUP_FAR *, unsigned int);
int setup_text_decode(const char SETUP_FAR *, char SETUP_FAR *);
signed char setup_ascii_upper(signed char);
char SETUP_FAR * SETUP_FAR setup_resource_load(const char SETUP_FAR *, unsigned int);
#ifndef __BORLANDC__
void SETUP_FAR delay(unsigned int);
int SETUP_FAR int86(int, union setup_termination_regs SETUP_FAR *,
                   union setup_termination_regs SETUP_FAR *);
#endif

/* Extended memory (memory/pool.c). */
void SETUP_FAR setup_pool_shutdown(void);
int SETUP_FAR setup_pool_test_transfers(void);

#endif
