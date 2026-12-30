The source of SETUP.EXE v1.0
============================

SETUP.EXE is the program that chooses the sound drivers and other options
of Dune II and writes them to DUNE.CFG. To build it: make setup-v1.0, in the
root of the repository. The result equals the original in every byte.

28 C files, 32 headers and 32 assembly files (with link/ORDER.ASM). Start with
startup/main.c, then menus.c and config.c.


The files
---------
  startup/main.c        the program from start to end
  menus.c               menu loop, choice of devices, questions, texts, exit
  config.c              reads, writes, encodes and decodes DUNE.CFG
  files.c               files, archive members, preloaded copies
  abi.h, layouts.h      type sizes and shared records, checked by the compiler

  diagnostics/errors.c  file and memory error screens
  drivers/driver.c      loads the sound drivers and plays through them
  drivers/overlay.c     loads a DOS overlay
  engine/lifecycle.c    start and end of the engine, overlay interrupt
  graphics/             windows, fonts, palette, sprites, drawing
  input/                keyboard and mouse
  memory/               heap, extended memory, block copies
  platform/             timer, video modes, hardware, sound scheduler
  resources/            packed files, texts, recording of input, samples
  storage/              file table, search for drives
  globals/              the initialized and uninitialized variables
  include/              headers

  names.json            assigned names and the address labels they replaced
  assembly.json         why each assembly file is not C
  link/                 what the build needs besides the source:
                        docs/building.md


Things to know
--------------
* A number such as 085E:0064 in a comment is segment:offset in the original.
* A file can hold the code of several original ones. link/modules.json says
  which function belongs to which. A new or renamed function or variable
  must be entered there.
* Such a file may hold only #include lines, declarations and definitions.
  The names it defines begin with setup_.
* The program keeps the faults of the original. For example,
  setup_config_write leaves the caller's buffer encoded, and several file
  routines ignore errors.
* Most data is in assembly files, because its order and place must be exact.
  The heads of the files in globals/ say how to read them. Uninitialized
  bytes that no instruction names are called setup_bss_unknown_ with their
  address; globals/bss.asm says for most of them what they belong to.
* Much of SETUP is the engine library of the game, and the program uses only
  a part of it: files, memory, fonts and messages, the keyboard and the
  sound drivers. Its menus are drawn in text mode (graphics/screen.c). There
  is no overlay, no extended memory and no graphics driver in use, and a
  comment says so where nothing calls a routine.
* Where a file has the same source as one of the game, its head names that
  file in src/dune2. The variables of the engine are described one by one in
  src/dune2/engine/memory/engdata.c. An address there is 5A94h higher for
  the initialized ones and 73F2h higher for the others.


Marks in the comments
---------------------
  [085E:0064]  the address of a routine or a piece of data in SETUP.EXE
  DEFECT:      a fault of the original that is kept; all are listed in
               docs/original-defects-notes.txt, part 9
  ORIGINAL:    odd or careless behaviour of the original that is kept
  EXACT:       code that has its form only to give the same bytes
  GUESS:       a meaning that is not certain
