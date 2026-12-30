/* Main reconstruction at declared original addresses. Data/call names are assigned by address.
 * Byte matching is proven after symbolic fixups; extern definitions and final
 * executable layout remain unresolved.
 */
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
