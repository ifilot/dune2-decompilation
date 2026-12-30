/* The program from start to end: start the engine, run the menus, clean up.
 *
 * Segment 0586, 000B..0108; one routine.
 *
 * The g_ names are variables at that address in the data segment, some of
 * which have another name elsewhere:
 *   g_08cc         kind of display, for setup_graphics_initialize
 *                  (setup_palette_video_mode)
 *   g_0935, _093d, _0945   sizes of the page buffers 3, 5 and 7
 *                  (setup_resource_capacities)
 *   g_08dc         what to call when memory is exhausted
 *                  (setup_memory_retry)
 *   g_08e3         a second file error handler, which nothing calls
 *   g_0282         name of the font to load, a null pointer
 *   arg_028a       the string "-e" */
extern int _argc;
extern void far *_argv;
extern int g_08cc;
extern void far *g_0935, far *g_093d, far *g_0945;
extern int (far *g_08e3)(int, const char far *);
extern int (far *setup_file_error_handler)(int, const char far *);
extern void (far *g_08dc)(int);
extern void far *g_0282;
extern char arg_028a[];
extern int far strcmp(const char far *, const char far *);
extern int far setup_engine_initialize(const char far *, long, unsigned long, int);
extern int far setup_error_open_failure(int, const char far *);
extern int far setup_error_io_failure(int, const char far *);
extern void far setup_application_retry_default(int);
extern int far setup_driver_initialize(int, int, int);
extern int far setup_graphics_initialize(int, const char far *, int);
extern void far setup_menu_main(int, char far * far *);
extern void far setup_file_cleanup(void);

/* The main program. Returns 0, or 1 when the engine does not start; the
 * normal way out is setup_ui_terminate (menus.c).
 *
 * SETUP uses the engine of the game but asks for very little of it. No
 * overlay file, no extended memory, no sound driver. Kind of display 8 means:
 * keep the screen as it is, so no graphics driver and no font are loaded. The
 * menus write in text mode through the Borland library and the BIOS
 * (graphics/screen.c).
 *
 * ORIGINAL: the argument -e sets the flag to the value it has already. It
 * would let the overlay manager use expanded memory, but there is no overlay
 * manager here.
 * EXACT: the assignments of _argc and _argv to themselves. */
int main(int original_argc, char far * far *argv)
{
    register int argc;
    register int flag;
    argc = original_argc;
    _argc = _argc;
    _argv = _argv;
    flag = 0;
    if (argc > 1 && !strcmp(argv[1], arg_028a)) flag = 0;
    if (setup_engine_initialize((const char far *)0, 0x100L, 0UL, flag)) return 1;
    g_08cc = 8;
    g_0935 = 0;
    g_093d = 0;
    g_0945 = 0;
    g_08e3 = setup_error_open_failure;
    setup_file_error_handler = setup_error_io_failure;
    g_08dc = setup_application_retry_default;
    setup_driver_initialize(0, 0, 0);
    if (setup_graphics_initialize(g_08cc, g_0282, 0)) setup_menu_main(argc, argv);
    setup_file_cleanup();
    return 0;
}
