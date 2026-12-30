/* The handler for critical errors of DOS, such as a drive that is not ready:
 * it notes the error and lets the program go on.
 *
 * Segment 0A6E, 0003..002A. The game has it in
 * src/dune2/engine/files/diskerr.c. */
#include "../include/timer.h"
#ifdef __BORLANDC__
#include <dos.h>
#else
void harderr(int (*handler)());
void hardretn(int result);
#endif

/* [0A6E:0003] Called by the C library in place of the question "Abort, Retry,
 * Fail?". It stores the first of its four arguments in setup_disk_error.
 * hardretn goes back to the program behind the DOS call that failed and not
 * to the place it was called from, so there is no return value. */
int SETUP_FAR setup_disk_error_handler(int error, int ax, int bp, int si)
{
    setup_disk_error = error;
    hardretn(0);
}

/* [0A6E:0017] Install the handler. */
void SETUP_FAR setup_disk_error_install(void)
{
    harderr(setup_disk_error_handler);
}

