/* Recording of the user's input to a file, and its replay. SETUP only calls
 * it to stop a recording, at the end, and there never is one.
 *
 * Segment 0AB2, 0007..01D9. The game has it in
 * src/dune2/engine/input/inputrec.c.
 *
 * A record is a key word (input/keyboard.asm) and the ticks that passed
 * before it; the record of a pointer event also holds the pointer position,
 * two words. Those are the key words 41h..44h, of which 41h and 42h are the
 * mouse buttons, and 2Dh, pointer moved. The keyboard code writes the
 * records, and reads all but the first one of a replay. */
#include "../include/recording.h"
#include "../files.h"
#include <stdlib.h>

/* [0AB2:0007] Stop (0), start recording into a file (1), or start replaying
 * one (2). `name` is the file; it is not used to stop.
 *
 * Recording writes a new file. Input flag 800h, which also queues keys let
 * go, is set while it runs, and a first record with the pointer position is
 * posted. A replay call opens the file if none is open, reads one record from
 * it and, if that record has a position, moves the pointer there. Both seed
 * the two random generators with fixed values when they open the file.
 *
 * ORIGINAL: a replay does not check that the file opened, and it checks the
 * read of the second word only, not that of the key word before it. */
void SETUP_FAR setup_recording_set_mode(int mode, const char SETUP_FAR *name)
{
    int old_search;
    switch (mode) {
    case 0:
        setup_recording_mode = mode;
        if (setup_recording_file != -1) {
            setup_10d2_04e9(0x800);
            setup_file_close(setup_recording_file);
        }
        setup_recording_file = -1;
        setup_recording_pending = 1;
        break;
    case 1:
        if (setup_recording_file == -1) {
            old_search = setup_file_set_search_drives(0);
            setup_file_remove(name);
            setup_file_create(name);
            srand(0x1234);
            setup_recording_seed_a = 0x1234;
            setup_recording_seed_b = 0x4321;
            setup_recording_file = setup_file_open(name, 3);
            setup_file_set_search_drives(old_search);
            setup_recording_mode = mode;
            setup_10d2_04ad(0x800);
            setup_10d2_0a48(45);
        }
        break;
    case 2:
        if (setup_recording_file == -1) {
            setup_recording_file = setup_file_open(name, 1);
            srand(0x1234);
            setup_recording_seed_a = 0x1234;
            setup_recording_seed_b = 0x4321;
        }
        setup_recording_pending = 1;
        setup_file_read(setup_recording_file, &setup_recording_command, 2L);
        if (setup_file_read(setup_recording_file, &setup_recording_parameter, 2L) == 2L) {
            if ((setup_recording_command >= 'A' && setup_recording_command <= 'D') || setup_recording_command == '-') {
                setup_file_read(setup_recording_file, &setup_recording_x, 2L);
                if (setup_file_read(setup_recording_file, &setup_recording_y, 2L) == 2L) {
                    setup_recording_input_x = setup_recording_x;
                    setup_recording_input_y = setup_recording_y;
                    setup_recording_input_flag = 0;
                    setup_1235_0131();
                    setup_1235_0163();
                    setup_recording_pending = 0;
                } else {
                    setup_recording_pending = 1;
                }
            } else {
                setup_recording_pending = 0;
            }
        }
        break;
    }
    setup_recording_reset = 0;
    setup_recording_mode = mode;
}
