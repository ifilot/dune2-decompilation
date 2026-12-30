#include "../include/recording.h"
#include "../files.h"
#include <stdlib.h>

/* 0AB2:0007..01DA: all 467 bytes verified after symbolic OMF linking.
 * Tests intercept file/input/PRNG dependencies; their internals remain external. */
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
