# Notes

- [building.md](building.md): what makes the bytes match
- [original-defects-notes.txt](original-defects-notes.txt): apparent bugs of
  the game and of SETUP.EXE; comments marked `DEFECT:` in the source refer to it
- [v107-changes.txt](v107-changes.txt): what changed from version 1.0 to 1.07
  and why
- [v107-changes-code.txt](v107-changes-code.txt): the same, routine by routine
- [notes-compiler.txt](notes-compiler.txt): what the compiler, the assembler
  and the linker do, and how a file was recovered

The other notes hold what the comments in the source do not say: evidence for
where a file begins and ends, values measured in the game files, options and
forms that failed, and open questions.

| Note | Source files |
|---|---|
| [notes-program.txt](notes-program.txt) | program flow, shared variables |
| [notes-units.txt](notes-units.txt) | units, path search |
| [notes-structures.txt](notes-structures.txt) | structures |
| [notes-houses.txt](notes-houses.txt) | houses, teams, links, scripts |
| [notes-map.txt](notes-map.txt) | map, tiles, explosions, tile animations |
| [notes-scenario.txt](notes-scenario.txt) | scenarios, saved games |
| [notes-screen.txt](notes-screen.txt) | game screen, widgets, menus |
| [notes-mentat.txt](notes-mentat.txt) | mentat, strategic map, results |
| [notes-scenes.txt](notes-scenes.txt) | cut scenes, animations, pictures |
| [notes-sound.txt](notes-sound.txt) | sound, sound drivers |
| [notes-video.txt](notes-video.txt) | engine: pages, sprites, palette |
| [notes-text.txt](notes-text.txt) | engine: fonts, text, windows |
| [notes-files.txt](notes-files.txt) | engine: files, packed formats |
| [notes-memory.txt](notes-memory.txt) | engine: memory, overlay manager |
| [notes-input.txt](notes-input.txt) | engine: keyboard, mouse, clock, random numbers |

## Terms

- **Row**: the number of a segment in the segment table of the program. Each
  row of code is one original source file. The head comment of a file names
  its row.
- **Confirmed**: seen in the bytes, in a file or in a run. **Supported**: the
  evidence points one way, but another case is possible. **Inferred**: a
  conclusion that nothing contradicts. **Unresolved**: open.
- **Run once**: single routines of the original and of the recovered code were
  run and compared. The tools for that are not in this repository.
