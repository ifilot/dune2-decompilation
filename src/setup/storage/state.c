/* The file catalogue and the table of open files (files.c). They are in this
 * file because each has a data segment of its own in the original. */
#include "../files.h"
extern char setup_file_empty_name[];

/* The catalogue of SETUP has no files: its only row is the one that ends the
 * table, with an empty name. */
struct setup_file_catalogue_entry SETUP_FAR setup_file_catalogue[1] = {
    {setup_file_empty_name, 0UL, 0, 0UL, 0, 0, 0}
};

/* The open files. setup_file_initialize marks them all free. */
struct setup_file_slot SETUP_FAR setup_file_slots[20];
