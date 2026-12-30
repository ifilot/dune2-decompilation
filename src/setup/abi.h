#ifndef SETUP_PROJECT_ABI_H
#define SETUP_PROJECT_ABI_H

/* Borland large-model pointers and function calls use the DOS far ABI. */
#ifdef __BORLANDC__
#define SETUP_FAR far
typedef char setup_dos_int_size[(sizeof(int) == 2) ? 1 : -1];
typedef char setup_dos_long_size[(sizeof(long) == 4) ? 1 : -1];
typedef char setup_dos_far_pointer_size[(sizeof(void far *) == 4) ? 1 : -1];
#else
#define SETUP_FAR
#endif

#endif
