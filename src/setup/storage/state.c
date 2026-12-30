/* File catalogue and handle storage. Native far-data placement is retained. */
#include "../files.h"
extern char setup_file_empty_name[];

/* One 19-byte initialized record. The separately allocated overlay handle
 * and paragraph gap are not additional catalogue records. */
struct setup_file_catalogue_entry SETUP_FAR setup_file_catalogue[1] = {
    {setup_file_empty_name, 0UL, 0, 0UL, 0, 0, 0}
};

/* Twenty zero-filled 16-byte handles in their original FAR_DATA unit. */
struct setup_file_slot SETUP_FAR setup_file_slots[20];
