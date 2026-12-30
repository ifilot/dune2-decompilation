#include "../include/timer.h"
#ifdef __BORLANDC__
#include <dos.h>
#else
void harderr(int (*handler)());
void hardretn(int result);
#endif

/* 0A6E:0003..0017. Full103-byte unit verified by timer_exact.py.
 * Original callback does not explicitly return; hardretn is the boundary. */
int SETUP_FAR setup_disk_error_handler(int error, int ax, int bp, int si)
{
    setup_disk_error = error;
    hardretn(0);
}

/* 0A6E:0017..002B. Register the far critical disk-error callback. */
void SETUP_FAR setup_disk_error_install(void)
{
    harderr(setup_disk_error_handler);
}

