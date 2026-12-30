# Dune II decompilation

C and assembly source of *Dune II: The Building of a Dynasty* (Westwood
Studios, 1992) for MS-DOS. Compiled with the original tools, it gives
executables that are identical to the released ones in every byte:

| Program | Version | Source | Size | SHA-256 |
|---|---|---|---|---|
| `DUNE2.EXE` | 1.0 | [src/dune2](src/dune2) | 365,504 | `1719d551…67ef38` |
| `DUNE2.EXE` | 1.07 | [src/dune2-v107](src/dune2-v107) over src/dune2 | 367,760 | `219e2b2f…169546` |
| `SETUP.EXE` | 1.0 | [src/setup](src/setup) | 90,896 | `42271c36…95e5f6` |

The full checksums are in [checksums.sha256](checksums.sha256). The
`SETUP.EXE` of version 1.07 has not been decompiled.

This repository holds no executables, no game data and no compiler. To play
a program you build, you need the data files of your own copy of the game.

## Build

You need Linux or WSL with GNU Make, Python 3.8 or later, DOSBox (0.74-3 and
DOSBox-X both work), and Borland C++ 3.1.

1. Put Borland C++ 3.1 in `toolchain/BC`, or set `DOS_TOOLCHAIN` to the folder
   that holds `BC`. See [The compiler](#the-compiler).
2. Run `make`, or one of `make dune2-v1.0`, `make dune2-v1.07` and
   `make setup-v1.0`.

Each program takes about 20 seconds. The results are in `build/`, and the
last line for each says whether the checksum is that of the original:

```
build/dune2-v1.0/DUNE2.EXE: 365504 bytes, sha256 1719d551…
IDENTICAL to the original dune2-v1.0/DUNE2.EXE
```

Any other checksum ends the build with `DIFFERENT` and an error. When a build
fails, it prints the folder with its intermediate files. The compiler's
messages are there, in the `.TXT` file of each module.

`make no-questions-v1.0` and `make no-questions-v1.07` build the game without
the questions about the printed manual. These are not the original programs,
so nothing is checked.

### The compiler

Borland C++ 3.1 is proprietary and not included. The build uses `BCC.EXE`,
`TASM.EXE` (3.1), `TLINK.EXE` (5.1) and `TLIB.EXE` with their support files,
three library files and the C headers. [tools/toolchain.sha256](tools/toolchain.sha256) lists them, and
the build refuses any other version. They come from this release:

    Borland CPP 3.1 and Application Frameworks (1992) (3.5-1.44mb).7z
    SHA-256 76e155a7fb7eb0590930ecd513644c977497a020466a272943776fbf683d0f27

The installer suggests the folder `C:\BORLANDC`. Rename it to `BC` and keep
the file names in capitals.

### If your DUNE2.EXE differs from version 1.0

The copy of `DUNE2.EXE` 1.0 that is commonly passed around has the SHA-256
`d49f4572…b4e5a0`. Someone changed one byte in it, so that the game accepts
every answer to the questions about the manual. The source gives Westwood's
own file, which is also the one that the official 1.07 patch accepts. The
two differ only at offset 4DF5Bh:

```
$ cmp -l build/dune2-v1.0/DUNE2.EXE your/DUNE2.EXE
319324 164 353
```

## Reading the source

Start with [the guided tour](src/dune2/README.txt). It follows the program
from start to end and lists every file. [src/setup/README.txt](src/setup/README.txt)
does the same for the setup program.

- `src/dune2-v107` holds only the files that changed after version 1.0.
  Comparing it with `src/dune2` shows what Westwood changed;
  [docs/v107-changes.txt](docs/v107-changes.txt) explains it.
- [docs/building.md](docs/building.md) explains what has to be right, besides
  the code, for the bytes to match.
- [docs/original-defects-notes.txt](docs/original-defects-notes.txt) lists the
  apparent bugs of the game and of the setup program.
- [docs/README.md](docs/README.md) is the index of the other notes.

Names and comments are ours, not Westwood's. Identical bytes prove that the
source compiles to the same program, not that a name or a comment is right.

## Changing the source

A comment can change freely. Most other changes give different bytes, and the
build then says `DIFFERENT`; the program is in `build/` all the same. Comments
marked `EXACT:` show where the natural form of the code does not match.

## Legal

Dune II and its code belong to their copyright holders. This is an
unofficial reconstruction for study and preservation, with no connection to
them.
