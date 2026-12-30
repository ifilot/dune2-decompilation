/* The menus: the welcome screen, the main menu, the questions, the
 * confirmation and the end of the program, and the texts in the language of
 * the user.
 *
 * Segment 0450, 0006..136A, with the routines in the order of the original.
 *
 * Main data
 *   setup_ui_config       the ten bytes of DUNE.CFG (config.h)
 *   setup_devices_...     the cards in each menu: number and name
 *   setup_device_index_...   the line that was chosen in each
 *   setup_ui_resource     the texts, from the file SETUPxxx.DIP; the
 *                         numbers of the texts are in menus.h
 *   setup_ui_text_buffer  the last text that was asked for
 *
 * How the routines relate
 *   setup_menu_main shows the main menu. setup_ui_questions asks for the
 *   sound card, extended memory and the mouse, and ends with
 *   setup_ui_confirm. All output goes through graphics/screen.c, on lines
 *   1 to 25; lines 24 and 25 hold the help text. The colours are
 *   attributes of text mode: 30 and 31 on blue, 79 on red for warnings.
 *
 * The keys for the choices are the first letters of their texts, so they
 * change with the language. */
#include "menus.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <conio.h>

/* [0450:0006] Show the welcome screen, then the main menu until the user
 * leaves it. The first argument of the program is the language: ENG, FRE,
 * GER, ITA or SPA. Does not return.
 *
 * DUNE.CFG is read anew each time the main menu is shown. If it is missing or
 * damaged, all options start as 0. */
void SETUP_FAR setup_menu_main(int argc, char SETUP_FAR * SETUP_FAR *argv)
{
    signed char key, questions_key, exit_key, language;
    register int done;
    register int result;
    setup_file_set_search_drives(0);
    setup_pool_shutdown();
    setup_screen_flush_keyboard();
    delay(0);
    setup_screen_attribute(31);
    setup_video_mode3();
    textmode(3);
    setup_screen_fill_background();
    setup_screen_clear_row(25);
    language = setup_ui_load_language(argv[1]);
    setup_screen_attribute(30);
    setup_screen_box(1, 74, 3, setup_ui_text(SETUP_TEXT_WELCOME_TITLE));
    setup_screen_attribute(31);
    setup_screen_box(7, 74, 9, 0);
    gotoxy(1, 9);
    setup_screen_print(setup_ui_text(SETUP_TEXT_WELCOME_MESSAGE));
    gotoxy(1, wherey() + 2);
    setup_screen_print(setup_ui_text(SETUP_TEXT_WELCOME_CONTINUE));
    gotoxy(1, wherey() + 2);
    setup_screen_print(setup_ui_text(SETUP_TEXT_WELCOME_ABORT));
    setup_screen_clear_row(24);
    setup_screen_clear_row(25);
    setup_screen_flush_keyboard();
    if (setup_key_read() == SETUP_KEY_ESCAPE) setup_ui_terminate(SETUP_EXIT_WELCOME_ABORT);
    setup_screen_attribute(30);
    setup_screen_box(1, 74, 3, setup_ui_text(SETUP_TEXT_SETUP_TITLE));
    setup_screen_attribute(31);
    setup_screen_clear(7, 74, 9);
    setup_screen_clear_row(25);
    setup_screen_clear_row(24);
    setup_screen_attribute(31);
    done = 0;
    while (!done) {
        /* The main menu: the questions or the end. */
        if (!setup_config_read(setup_menu_read_name, setup_ui_config))
            memset(setup_ui_config, 0, SETUP_CONFIG_SIZE);
        setup_screen_attribute(31);
        setup_screen_box(6, 55, 9, setup_ui_text(SETUP_TEXT_MAIN_MENU_TITLE));
        gotoxy(20, 10);
        setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_QUESTIONS_CHOICE), setup_device_text_attribute);
        questions_key = *setup_ui_text(SETUP_TEXT_QUESTIONS_CHOICE);
        gotoxy(20, 12);
        setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_EXIT_CHOICE), setup_device_text_attribute);
        exit_key = *setup_ui_text(SETUP_TEXT_EXIT_CHOICE);
        setup_screen_clear_row(24);
        setup_screen_clear_row(25);
        setup_screen_print(setup_ui_text(SETUP_TEXT_MAIN_MENU_CHOICES));
        while (1) {
            key = setup_ascii_upper(setup_key_read());
            if (key == questions_key) {
                setup_screen_clear(6, 55, 11);
                setup_screen_clear_row(24);
                setup_screen_clear_row(25);
                result = setup_ui_questions();
            } else if (key == exit_key || key == SETUP_KEY_ESCAPE) {
                setup_screen_clear_row(24);
                setup_screen_clear_row(25);
                setup_screen_clear(6, 55, 11);
                done = 1;
            } else continue;
            setup_screen_clear_row(25);
            setup_screen_clear_row(24);
            /* After the questions: save the answers, or say that nothing was
             * saved. */
            if (!done) {
                if (result) {
                    setup_screen_box(11, 30, 3, 0);
                    gotoxy(25, 12);
                    setup_screen_print(setup_ui_text(SETUP_TEXT_WRITING_CONFIG));
                    result = setup_config_write(setup_menu_write_name, setup_ui_config);
                    setup_screen_clear(7, 74, 9);
                    if (!result) {
                        setup_screen_attribute(79);
                        setup_screen_box(9, 60, 6, 0);
                        setup_screen_attribute(79);
                        gotoxy(1, 9);
                        setup_screen_print(setup_ui_text(SETUP_TEXT_WRITE_ERROR_TITLE));
                        gotoxy(1, wherey() + 2);
                        setup_screen_print(setup_ui_text(SETUP_TEXT_WRITE_ERROR_MESSAGE));
                        gotoxy(1, wherey() + 1);
                        setup_screen_print(setup_ui_text(SETUP_TEXT_WRITE_ERROR_HINT));
                        setup_key_read();
                        setup_screen_clear(9, 60, 6);
                        setup_ui_terminate(SETUP_EXIT_WRITE_FAILURE);
                    }
                    setup_screen_box(11, 30, 3, 0);
                    gotoxy(25, 12);
                    setup_screen_print(setup_ui_text(SETUP_TEXT_SAVE_SUCCESS));
                    setup_screen_attribute(31);
                    setup_screen_clear_row(24);
                    setup_screen_print(setup_ui_text(SETUP_TEXT_SAVE_CONTINUE));
                    setup_key_read();
                    setup_screen_clear(7, 74, 9);
                } else {
                    setup_screen_box(11, 30, 3, 0);
                    gotoxy(25, 12);
                    setup_screen_print(setup_ui_text(SETUP_TEXT_NOT_SAVED));
                    setup_screen_attribute(31);
                    setup_screen_clear_row(24);
                    setup_screen_print(setup_ui_text(SETUP_TEXT_NOT_SAVED_CONTINUE));
                    setup_key_read();
                }
            }
            break;
        }
    }
    setup_screen_clear_row(24);
    setup_screen_clear_row(25);
    setup_screen_clear(11, 30, 4);
    setup_ui_terminate(SETUP_EXIT_MENU);
#ifndef __BORLANDC__
    (void)argc;
    (void)language;
#endif
}

/* [0450:059E] Ask the three questions and for confirmation; 1 if the answers
 * are to be saved, else 0. Escape in any question gives 0.
 *
 * The user chooses one card for music. The devices for sound effects and
 * digitized sound follow from it (setup_ui_select_music). The menus that
 * would ask for them are still in the program, but are not used. */
int SETUP_FAR setup_ui_questions(void)
{
    setup_ui_config[SETUP_CONFIG_OFFSET_SETUP_CONSTANT] = SETUP_CONFIG_SETUP_CONSTANT_VALUE;
    if (setup_ui_select_music() == SETUP_KEY_ESCAPE) return 0;
    if (setup_ui_select_memory() == SETUP_KEY_ESCAPE) return 0;
    if (setup_ui_select_mouse() == SETUP_KEY_ESCAPE) return 0;
    return setup_ui_confirm();
}

/* [0450:05D5] Ask whether the game may use extended memory. Returns 1 or 0,
 * the answer stored, or 27 for Escape. For yes the memory is tested
 * (setup_pool_test_transfers).
 *
 * DEFECT: when the test fails only a message is shown; the option stays on. */
int SETUP_FAR setup_ui_select_memory(void)
{
    signed char yes, no, key;
    char buffer[80];
    setup_screen_attribute(31);
    setup_screen_box(6, 48, 6, setup_ui_text(SETUP_TEXT_MEMORY_QUESTION));
    gotoxy(20, 9);
    setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_MEMORY_YES_CHOICE), setup_device_text_attribute);
    yes = *setup_ui_text(SETUP_TEXT_MEMORY_YES_CHOICE);
    gotoxy(20, 10);
    setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_MEMORY_NO_CHOICE), setup_device_text_attribute);
    no = *setup_ui_text(SETUP_TEXT_MEMORY_NO_CHOICE);
    setup_screen_attribute(79);
    setup_screen_box(14, 74, 8, 0);
    setup_screen_attribute(79);
    gotoxy(1, 15);
    /* Six lines that explain the choice. */
    setup_screen_print(setup_ui_text(14));
    gotoxy(1, wherey() + 1);
    setup_screen_print(setup_ui_text(15));
    gotoxy(1, wherey() + 1);
    setup_screen_print(setup_ui_text(16));
    gotoxy(1, wherey() + 1);
    setup_screen_print(setup_ui_text(17));
    gotoxy(1, wherey() + 1);
    setup_screen_print(setup_ui_text(18));
    gotoxy(1, wherey() + 1);
    setup_screen_print(setup_ui_text(19));
    setup_screen_attribute(31);
    setup_screen_clear_row(24);
    setup_screen_clear_row(25);
    sprintf(buffer, setup_ui_text(SETUP_TEXT_YESNO_CHOICES), yes, no);
    setup_screen_print(buffer);
    while (1) {
        key = setup_ascii_upper(setup_key_read());
        if (key == SETUP_KEY_ESCAPE) {
            setup_screen_clear(6, 48, 11);
            setup_screen_clear(14, 74, 8);
            return SETUP_KEY_ESCAPE;
        } else if (key == yes) setup_ui_config[SETUP_CONFIG_OFFSET_MEMORY_OPTION] = SETUP_CONFIG_OPTION_ENABLED;
        else if (key == no) setup_ui_config[SETUP_CONFIG_OFFSET_MEMORY_OPTION] = SETUP_CONFIG_OPTION_DISABLED;
        else continue;
        break;
    }
    if (setup_ui_config[SETUP_CONFIG_OFFSET_MEMORY_OPTION]) {
        if (!setup_pool_test_transfers()) {
            setup_screen_clear(6, 48, 11);
            setup_screen_clear(14, 74, 8);
            setup_screen_box(11, 50, 3, 0);
            gotoxy(25, 12);
            setup_screen_print(setup_ui_text(SETUP_TEXT_MEMORY_UNAVAILABLE));
            setup_key_read();
            setup_screen_clear(11, 50, 3);
        } else {
            setup_screen_clear(6, 48, 11);
            setup_screen_clear(14, 74, 8);
        }
    } else {
        setup_screen_clear(6, 48, 11);
        setup_screen_clear(14, 74, 8);
    }
    return setup_ui_config[SETUP_CONFIG_OFFSET_MEMORY_OPTION];
}

/* [0450:091D] Show a menu of devices and wait for a digit or Escape.
 *
 *   title      the question above the menu
 *   devices    the lines; one with an empty text ends the table
 *   selected   receives the line chosen, from 0; 0 for Escape
 *   returns    the number for DUNE.CFG, or 27 for Escape
 *
 * There can be nine lines, as the keys are 1 to 9. */
int SETUP_FAR setup_device_select(const char SETUP_FAR *title,
                                const struct setup_device SETUP_FAR *devices,
                                int SETUP_FAR *selected)
{
    int row, column, width, count;
    const struct setup_device SETUP_FAR *entry;
    char buffer[82];
    register int key;
    register int option;
    /* Count the lines and find the widest. */
    count = 0;
    setup_screen_attribute(31);
    entry = devices;
    width = strlen(title);
    while (*entry->label) {
        count++;
        if (strlen(entry->label) > (unsigned int)width) width = strlen(entry->label);
        entry++;
    }
    column = (80 - width) >> 1;
    setup_screen_box(6, width + 8, count + 4, title);
    row = 9;
    entry = devices;
    option = '0';
    while (*entry->label) {
        gotoxy(column, row++);
        sprintf(buffer, setup_device_prefix_format, ++option);
        setup_screen_print_attribute(buffer, setup_device_text_attribute);
        setup_screen_print_attribute(entry->label, setup_device_text_attribute);
        entry++;
    }
    setup_screen_attribute(31);
    setup_screen_clear_row(24);
    setup_screen_clear_row(25);
    sprintf(buffer, setup_ui_text(SETUP_TEXT_DEVICE_CHOICES), option);
    setup_screen_print(buffer);
    for (;;) {
        key = setup_ascii_upper(setup_key_read());
        if (key == SETUP_KEY_ESCAPE) {
            *selected = 0;
            break;
        } else if (key >= '1' && key <= option) {
            *selected = key - '1';
            break;
        }
    }
    setup_screen_clear(5, 55, count + 4);
    if (key == SETUP_KEY_ESCAPE) return SETUP_KEY_ESCAPE;
    else return devices[*selected].value;
}

/* [0450:0AEB] Ask for the sound card. It is used for music and effects; the
 * two Sound Blasters and the Adlib Gold also play digitized sound, each with
 * its own number. Returns the number of the music device, or 27 for Escape.
 *
 * ORIGINAL: after Escape the bytes for music and effects hold 27. That does
 * no harm: nothing is saved, and the main menu reads the file again. */
int SETUP_FAR setup_ui_select_music(void)
{
    setup_ui_config[SETUP_CONFIG_OFFSET_MUSIC_DEVICE] =
        setup_device_select(setup_ui_text(SETUP_TEXT_MUSIC_QUESTION),
                            setup_devices_music, &setup_device_index_music);
    setup_ui_config[SETUP_CONFIG_OFFSET_EFFECTS_DEVICE] =
        setup_ui_config[SETUP_CONFIG_OFFSET_MUSIC_DEVICE];
    setup_device_index_effects = setup_device_index_music;
    setup_ui_config[SETUP_CONFIG_OFFSET_DIGITIZED_DEVICE] = SETUP_SOUND_NONE;
    switch (setup_device_index_music) {
    case 1:
        setup_ui_config[SETUP_CONFIG_OFFSET_DIGITIZED_DEVICE] = SETUP_DIGITIZED_SB;
        setup_device_index_digitized = 1;
        break;
    case 2:
        setup_ui_config[SETUP_CONFIG_OFFSET_DIGITIZED_DEVICE] = SETUP_DIGITIZED_SB_PRO;
        setup_device_index_digitized = 2;
        break;
    case 3:
        setup_ui_config[SETUP_CONFIG_OFFSET_DIGITIZED_DEVICE] = SETUP_DIGITIZED_ADLIB_GOLD;
        setup_device_index_digitized = 3;
        break;
    default: setup_device_index_digitized = 0; break;
    }
    return setup_ui_config[SETUP_CONFIG_OFFSET_MUSIC_DEVICE];
}

/* [0450:0B6B] Ask for the device for sound effects. Nothing in the program
 * calls it. */
int SETUP_FAR setup_ui_select_effects(void)
{
    return setup_ui_config[SETUP_CONFIG_OFFSET_EFFECTS_DEVICE] =
        setup_device_select(setup_ui_text(SETUP_TEXT_EFFECTS_QUESTION),
                            setup_devices_effects, &setup_device_index_effects);
}

/* [0450:0B94] Ask for the device for digitized sound. Nothing in the program
 * calls it. */
int SETUP_FAR setup_ui_select_digitized(void)
{
    return setup_ui_config[SETUP_CONFIG_OFFSET_DIGITIZED_DEVICE] =
        setup_device_select(setup_ui_text(SETUP_TEXT_DIGITIZED_QUESTION),
                            setup_devices_digitized, &setup_device_index_digitized);
}

/* [0450:0BBD] Ask whether the game shall use the mouse. A mark stands in
 * front of the answer that fits: yes if a mouse driver was found. If the user
 * wants a mouse but there is no driver, a warning is shown; the answer is
 * kept. Returns 1, or 27 for Escape.
 *
 * DEFECT: Enter is meant to take the marked answer, but only sets `key`. The
 * option keeps the value it had in DUNE.CFG. */
int SETUP_FAR setup_ui_select_mouse(void)
{
    int wait;
    signed char yes, no;
    char buffer[80];
    register int key;
    register int detected;
    wait = 1;
    detected = setup_questions_mouse_probe();
    setup_screen_attribute(31);
    setup_screen_box(5, 55, 9, setup_ui_text(SETUP_TEXT_MOUSE_QUESTION));
    gotoxy(18, detected ? 9 : 11);
    setup_screen_print_attribute(setup_questions_marker, setup_device_text_attribute);
    gotoxy(20, 9);
    setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_MOUSE_YES_CHOICE), setup_device_text_attribute);
    yes = *setup_ui_text(SETUP_TEXT_MOUSE_YES_CHOICE);
    gotoxy(20, 11);
    setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_MOUSE_NO_CHOICE), setup_device_text_attribute);
    no = *setup_ui_text(SETUP_TEXT_MOUSE_NO_CHOICE);
    setup_screen_attribute(31);
    while (wait) {
        setup_screen_clear_row(24);
        setup_screen_print(setup_ui_text(SETUP_TEXT_MOUSE_DETECTION_NOTE));
        setup_screen_clear_row(25);
        sprintf(buffer, setup_ui_text(SETUP_TEXT_YESNO_CHOICES), yes, no);
        setup_screen_print(buffer);
        key = setup_ascii_upper(setup_key_read());
        /* See DEFECT above: `key` is not used after this. */
        if (key == SETUP_KEY_ENTER) {
            if (detected) key = 'Y';
            else key = 'N';
        }
        else if (key == SETUP_KEY_ESCAPE) {
            setup_screen_clear(5, 55, 12);
            return SETUP_KEY_ESCAPE;
        } else if (key == yes) setup_ui_config[SETUP_CONFIG_OFFSET_MOUSE_OPTION] = SETUP_CONFIG_OPTION_ENABLED;
        else if (key == no) setup_ui_config[SETUP_CONFIG_OFFSET_MOUSE_OPTION] = SETUP_CONFIG_OPTION_DISABLED;
        else continue;
        wait = 0;
    }
    /* A mouse is wanted, but there is no driver. */
    if (setup_ui_config[SETUP_CONFIG_OFFSET_MOUSE_OPTION] == SETUP_CONFIG_OPTION_ENABLED && !detected) {
        setup_screen_attribute(79);
        setup_screen_box(13, 60, 5, 0);
        setup_screen_attribute(79);
        gotoxy(16, 14);
        setup_screen_print(setup_ui_text(SETUP_TEXT_MOUSE_WARNING_1));
        gotoxy(16, 15);
        setup_screen_print(setup_ui_text(SETUP_TEXT_MOUSE_WARNING_2));
        gotoxy(16, 16);
        setup_screen_print(setup_ui_text(SETUP_TEXT_MOUSE_WARNING_3));
        setup_screen_clear_row(24);
        setup_screen_clear_row(25);
        setup_screen_attribute(31);
        setup_screen_print(setup_ui_text(SETUP_TEXT_WARNING_CONTINUE));
        setup_screen_beep();
        setup_key_read();
        setup_screen_clear(13, 60, 5);
    }
    setup_screen_attribute(31);
    setup_screen_clear(5, 55, 12);
    return 1;
}

/* [0450:0E87] Show all answers and ask whether to save them; 1 for yes, 0 for
 * no. */
int SETUP_FAR setup_ui_confirm(void)
{
    int result;
    register int row;
    setup_screen_box(5, 55, 15, setup_ui_text(SETUP_TEXT_CONFIRM_TITLE));
    row = 9;
    gotoxy(16, row);
    gotoxy(16, row);
    setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_MUSIC_LABEL), setup_device_text_attribute);
    setup_screen_print_attribute(setup_devices_music[setup_device_index_music].label,
                                setup_device_text_attribute);
    row += 2;
    gotoxy(16, row);
    setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_EFFECTS_LABEL), setup_device_text_attribute);
    setup_screen_print_attribute(setup_devices_effects[setup_device_index_effects].label,
                                setup_device_text_attribute);
    row += 2;
    gotoxy(16, row);
    setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_DIGITIZED_LABEL), setup_device_text_attribute);
    setup_screen_print_attribute(setup_devices_digitized[setup_device_index_digitized].label,
                                setup_device_text_attribute);
    row += 2;
    gotoxy(16, row);
    setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_MEMORY_LABEL), setup_device_text_attribute);
    if (setup_ui_config[SETUP_CONFIG_OFFSET_MEMORY_OPTION])
        setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_YES_LABEL), setup_device_text_attribute);
    else setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_NO_LABEL), setup_device_text_attribute);
    row += 2;
    gotoxy(16, row);
    setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_MOUSE_LABEL), setup_device_text_attribute);
    if (setup_ui_config[SETUP_CONFIG_OFFSET_MOUSE_OPTION])
        setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_YES_LABEL), setup_device_text_attribute);
    else setup_screen_print_attribute(setup_ui_text(SETUP_TEXT_NO_LABEL), setup_device_text_attribute);
    result = setup_ui_yesno(setup_ui_text(SETUP_TEXT_SAVE_QUESTION));
    setup_screen_clear(5, 55, 14);
    setup_screen_clear_row(24);
    setup_screen_clear_row(25);
    return result;
}

/* [0450:106F] Ask a question on line 24 and return 1 for yes, 0 for no or
 * Escape. Line 25 shows the answer that Enter would take, at first Y; the
 * left and right arrow keys change it.
 *
 * ORIGINAL: the keys are Y and N in every language. */
int SETUP_FAR setup_ui_yesno(const char SETUP_FAR *prompt)
{
    register int result;
    register int key = 'Y';
    setup_screen_attribute(31);
    setup_questions_answer[0] = 'Y';
    setup_questions_answer[1] = 0;
    while (1) {
        setup_screen_clear_row(24);
        setup_screen_attribute(31);
        setup_screen_print(prompt);
        setup_screen_clear_row(25);
        setup_screen_attribute(241);
        setup_screen_print(setup_questions_answer);
        key = setup_key_read();
        setup_screen_attribute(31);
        switch (key) {
        case SETUP_KEY_ENTER:
            setup_screen_clear_row(25);
            result = setup_questions_answer[0] == 'N' ? 0 : 1;
            break;
        case 'Y': case 'y':
            setup_screen_clear_row(25);
            result = 1;
            break;
        case SETUP_KEY_NAV_RIGHT: case SETUP_KEY_NAV_LEFT:
            setup_questions_answer[0] = setup_questions_answer[0] == 'N' ? 'Y' : 'N';
            gotoxy(20, 24);
            setup_screen_attribute(31);
            setup_screen_print_attribute(setup_questions_answer, setup_device_text_attribute);
            continue;
        case SETUP_KEY_ESCAPE: case 'N': case 'n':
            setup_screen_clear_row(25);
            result = 0;
            break;
        default:
            setup_screen_beep();
            continue;
        }
        break;
    }
    return result;
}

/* [0450:11A2] End the program.
 *
 *   presentation   SETUP_EXIT_...: what to show before. A message for the
 *                  user who left the welcome screen or whose file could
 *                  not be written, or the hint how to start the game
 *
 * The cursor gets its normal shape back. The exit code is 0 in all cases. */
void SETUP_FAR setup_ui_terminate(int presentation)
{
    register int mode = presentation;
    switch (mode) {
    case SETUP_EXIT_WELCOME_ABORT:
        setup_screen_clear_row(25);
        setup_screen_clear_row(24);
        setup_screen_attribute(0x4F);
        setup_screen_print(setup_ui_text(SETUP_TEXT_ABORT_MESSAGE));
        gotoxy(1, 25);
        setup_screen_print(setup_ui_text(SETUP_TEXT_EXIT_CONTINUE));
        setup_key_read();
        break;
    case SETUP_EXIT_MENU:
        break;
    case SETUP_EXIT_WRITE_FAILURE:
        setup_screen_clear_row(25);
        setup_screen_clear_row(24);
        setup_screen_attribute(0x4F);
        setup_screen_print(setup_ui_text(SETUP_TEXT_WRITE_FAILURE_EXIT));
        gotoxy(1, 25);
        setup_screen_print(setup_ui_text(SETUP_TEXT_EXIT_CONTINUE));
        setup_key_read();
        break;
    default:
        break;
    }
    setup_screen_attribute(0x0F);
    lowvideo();
    setup_termination_registers.h.cl = 12;
    setup_termination_registers.h.ch = 11;
    setup_termination_registers.h.ah = 1;
    int86(0x10, &setup_termination_registers, &setup_termination_registers);
    clrscr();
    setup_file_cleanup();
    if (mode == SETUP_EXIT_MENU) printf(setup_ui_text(SETUP_TEXT_RUN_HINT));
    exit(0);
    return;
}

/* [0450:129D] A letter from a to z as a capital, any other character as it
 * is. */
signed char setup_ascii_upper(register signed char character)
{
    if (character >= 'a' && character <= 'z') {
        character = character - 'a';
        character = character + 'A';
    }
    return character;
}

/* [0450:12BF] Load the texts of a language, English for any other name than
 * the five. Returns the index of the language, 0 to 4.
 *
 * DEFECT: without an argument on the command line `language` is a null
 * pointer, and stricmp reads the bytes at 0000:0000. */
int SETUP_FAR setup_ui_load_language(const char SETUP_FAR *language)
{
    register int selected;
    for (selected = 0; selected < 5; selected++) {
        if (!stricmp(language, setup_ui_language_codes[selected])) break;
    }
    if (selected >= 5) selected = 0;
    sprintf(setup_ui_text_buffer, setup_ui_filename_format,
            setup_ui_language_codes[selected]);
    setup_ui_resource = setup_resource_load(setup_ui_text_buffer, 0);
    return selected;
}

/* [0450:132E] Text number `index`, unpacked (resources/text.c); a null
 * pointer without the texts in memory. The next call writes over the
 * result. */
char SETUP_FAR * SETUP_FAR setup_ui_text(unsigned int index)
{
    if (!setup_ui_resource) return 0;
    setup_text_decode(setup_text_at(setup_ui_resource, index), setup_ui_text_buffer);
    return setup_ui_text_buffer;
}
