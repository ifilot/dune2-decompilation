/* The file system: files on disk, members of .PAK archives and copies held in
 * extended memory, all read and written through one set of handles.
 *
 * Segments 0895 (0008..1C9C) and 0894 (0006..0017); the second holds the two
 * stubs at the end. The game has the same unit
 * (src/dune2/engine/files/file.c).
 *
 * Main data
 *   setup_file_catalogue   the files the program knows: size, archive,
 *                          place in the archive, copy in memory (layouts.h,
 *                          storage/state.c). A file that is not listed can
 *                          be opened as well; its index is -1.
 *   setup_file_slots       the open files. A handle is an index into this
 *                          table. A slot with descriptor 0 reads from
 *                          memory.
 *   setup_file_activity    counts the DOS calls and services under way;
 *                          diagnostics/errors.c looks at it
 *
 * How the routines relate
 *   setup_file_open looks for the name in three places: a loose file on
 *   disk goes before the member of an archive, but a copy in memory is read
 *   in place of either. Read, write and seek work on the slot. The
 *   setup_file_dos_ routines are the calls of the C library, each counted in
 *   setup_file_activity. setup_file_find_drive tells whether a file can be
 *   opened and looks on other drives. setup_file_retry and setup_file_fatal
 *   report an error through setup_file_error_handler. Initialize,
 *   force_preload and release bring files into extended memory and drop
 *   them, by changing the flags of the row and then opening and closing the
 *   file.
 *
 * What SETUP uses of it: its catalogue is empty, so setup_file_catalogue_find
 * always gives -1. Archives and copies in memory do not occur; all files are
 * plain files on disk. The code for the rest is that of the game.
 *
 * The numbers in the code
 *   mode of open     1 read, 2 write (create or empty the file), 3 both
 *   origin of seek   0 start, 1 current place, 2 end
 *   flags for DOS    8001h O_RDONLY | O_BINARY, 8004h O_RDWR | O_BINARY,
 *                    8302h O_WRONLY | O_CREAT | O_TRUNC | O_BINARY
 *   permissions      100h S_IREAD, 180h S_IREAD | S_IWRITE
 *   flags of a row   layouts.h
 *   error codes      0 create, 1 wrong mode, 2 not found, 3 no free slot,
 *                    4 close, 5 read, 6 write, 7 seek, 8 wrong origin,
 *                    9 write to a file held in memory */
#include "files.h"
#include <io.h>
#include <dir.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define setup_0895_0aef setup_file_read
#define setup_0895_120a setup_file_seek

/* A pointer moved on as one 32-bit number. That is the arithmetic of a place
 * in extended memory; for conventional memory it is right as long as the
 * offset does not overflow. */
#define SETUP_FILE_ADVANCE(pointer,count) ((const void SETUP_FAR *)((unsigned long)(pointer)+(count)))
#define SETUP_READ_ADVANCE(pointer,count) ((void SETUP_FAR *)((unsigned long)(pointer)+(count)))

/* [0895:0008] The current drive, 0 for A:. This routine and the seven after
 * it call the C library and count the call in setup_file_activity. */
int SETUP_FAR setup_file_getdisk(void)
{
    int result;
    setup_file_activity++;
    result = getdisk();
    setup_file_activity--;
    return result;
}

/* [0895:0027] Select a drive; returns the number of drives. */
int SETUP_FAR setup_file_setdisk(int drive)
{
    int result;
    setup_file_activity++;
    result = setdisk(drive);
    setup_file_activity--;
    return result;
}

/* [0895:004A] Close a DOS handle; 0, or -1 for an error. */
int SETUP_FAR setup_file_dos_close(int descriptor)
{
    int result;
    setup_file_activity++;
    result = setup_dos_close(descriptor);
    setup_file_activity--;
    return result;
}

/* [0895:006D] Delete a file; 0, or -1 for an error. */
int SETUP_FAR setup_file_unlink(const char SETUP_FAR *name)
{
    int result;
    setup_file_activity++;
    result = unlink(name);
    setup_file_activity--;
    return result;
}

/* [0895:0094] Move the pointer of a DOS handle; returns its new place, or -1
 * for an error. */
long SETUP_FAR setup_file_dos_seek(int descriptor, long position, int origin)
{
    long result;
    setup_file_activity++;
    result = setup_dos_seek(descriptor, position, origin);
    setup_file_activity--;
    return result;
}

/* [0895:00C8] Read from a DOS handle; returns the number of bytes, and 65535
 * (-1 in 16 bits) for an error. */
unsigned int SETUP_FAR setup_file_dos_read(int descriptor,
                                    void SETUP_FAR *buffer,
                                    unsigned int count)
{
    unsigned int result;
    setup_file_activity++;
#ifdef __BORLANDC__
    result = read(descriptor, buffer, count);
#else
    {
        extern int setup_dos_read(int, void *, unsigned int);
        result = (unsigned int)setup_dos_read(descriptor, buffer, count);
    }
#endif
    setup_file_activity--;
    return result;
}

/* [0895:00F6] Write to a DOS handle; returns as setup_file_dos_read does. */
unsigned int SETUP_FAR setup_file_dos_write(int descriptor,
                                    const void SETUP_FAR *buffer,
                                    unsigned int count)
{
    unsigned int result;
    setup_file_activity++;
#ifdef __BORLANDC__
    result = write(descriptor, buffer, count);
#else
    {
        extern int setup_dos_write(int, const void *, unsigned int);
        result = (unsigned int)setup_dos_write(descriptor, buffer, count);
    }
#endif
    setup_file_activity--;
    return result;
}

/* [0895:0124] Open a file; returns the DOS handle, or -1. `flags` and
 * `permissions` are those of open() in the C library. */
int SETUP_FAR setup_file_dos_open(const char SETUP_FAR *name,
                            int flags, int permissions)
{
    int result;
    setup_file_activity++;
    result = setup_dos_open(name, flags, permissions);
    setup_file_activity--;
    return result;
}

/* [0895:0152] The number of free slots. Nothing in the program calls it. */
int SETUP_FAR setup_file_available_slots(void)
{
    register int count = 0;
    {
        register int slot;
        for (slot = 0; slot < 20; slot++)
            if (setup_file_slots[slot].available)
                count++;
    }
    return count;
}

/* [0895:017D] How much extended memory the files that are to be held there
 * need: the sizes of the marked rows, with 16 bytes for the header of each
 * block, but not more than `limit`. Here always 0. */
unsigned long SETUP_FAR setup_file_preload_capacity(unsigned long limit)
{
    struct setup_file_catalogue_entry SETUP_FAR *entry;
    unsigned long total = 0L;
    entry = setup_file_catalogue;
    while (*entry->name) {
        if ((entry->flags & 6) && entry->size)
            total += entry->size + 16L;
        entry++;
    }
    return total > limit ? limit : total;
}

/* [0895:01FD] Open a file; returns its handle, or -1 when it was not found
 * and the error handler gave up.
 *
 * - A listed member of an archive that has no loose file on disk, opened for
 *   reading: the archive is opened and its slot is given to the member. The
 *   first time, the list at the start of the archive is read: for each member
 *   a 4 byte position and a name ending in 0, with a position of 0 at the
 *   end. It fills in the rows of the members.
 * - A file with a copy in memory: the slot gets descriptor 0.
 * - Any other file is opened by DOS. If its row asks for it, it is not opened
 *   for writing and there is room, it is loaded into extended memory at once
 *   and the DOS handle closed.
 *
 * ORIGINAL: a member that the catalogue does not list is passed over, so its
 * bytes count as part of the listed member in front of it.
 *
 * DEFECT: a member opened for writing whose archive is in memory releases the
 * block at its own buffer pointer, which is the block of the whole archive;
 * the other rows keep pointing to it.
 * DEFECT: when a loose file has taken the place of a member, the row loses
 * the mark of a member but keeps the position in the archive, and
 * setup_file_seek still subtracts it. */
int SETUP_FAR setup_file_open(const char SETUP_FAR *name, int mode)
{
    register int slot;
    int descriptor;
    int flags;
    int catalogue;
    int exists;
    unsigned long position;
    int entry;
    int previous;
    char archive_name[14];

    setup_file_activity++;
    /* Find a free slot, the row of the file, and whether there is a loose
     * file of that name on the disk. */
    for (slot = 0; slot < 20; ++slot) {
        if (setup_file_slots[slot].available != 0)
            break;
    }
    if (slot == 20)
        setup_file_fatal(3, name);
    catalogue = setup_file_catalogue_find(name);
    exists = 0;
    {
        register int raw_handle;
        raw_handle = setup_file_dos_open(name, 0x8001, 0x100);
        if (raw_handle != -1) {
            setup_file_dos_close(raw_handle);
            exists = 1;
        }
    }
    if (catalogue != -1 &&
        (setup_file_catalogue[catalogue].flags & 16) && exists == 0 &&
        !(mode & 2)) {
        /* A member of an archive: open the archive, which picks the slot. */
        slot = setup_file_open(setup_file_catalogue[
            setup_file_catalogue[catalogue].archive_index].name, mode);
        if (!(setup_file_catalogue[setup_file_slots[slot].catalogue_index].flags & 1)) {
            /* The first time: read the list of members. The size of a member
             * is known when the next one is reached. */
            previous = -1;
            while ((setup_0895_0aef(slot, &position, 4L), position)) {
                entry = 0;
                do {
                    setup_0895_0aef(slot, archive_name + entry, 1L);
                } while (archive_name[entry++] != 0);
                entry = setup_file_catalogue_find(archive_name);
                if (entry != -1) {
                    if (setup_file_catalogue[entry].flags & 16) {
                        if (setup_file_catalogue[entry].archive_index ==
                            setup_file_slots[slot].catalogue_index) {
                            setup_file_catalogue[entry].buffer =
                                setup_file_catalogue[setup_file_catalogue[catalogue].archive_index].buffer;
                            setup_file_catalogue[entry].archive_position = position +
                                setup_file_catalogue[setup_file_slots[slot].catalogue_index].archive_position;
                            if (previous != -1)
                                setup_file_catalogue[previous].size =
                                    setup_file_catalogue[entry].archive_position -
                                    setup_file_catalogue[previous].archive_position;
                            previous = entry;
                        }
                    }
                    continue;
                }
            }
            /* The last member ends with the archive. */
            if (previous != -1)
                setup_file_catalogue[previous].size = setup_file_length(slot) -
                    setup_file_catalogue[previous].archive_position;
            setup_file_catalogue[setup_file_slots[slot].catalogue_index].flags |= 1;
        }
        /* The slot becomes that of the member, at its start. */
        setup_file_slots[slot].catalogue_index = catalogue;
        setup_file_slots[slot].name = setup_file_catalogue[catalogue].name;
        setup_0895_120a(slot, 0L, 0);
    } else {
        /* A file of its own: the flags for DOS. */
        flags = 0x8001;
        switch (mode) {
        case 1: flags = 0x8001; break;
        case 3: flags = 0x8004; break;
        case 2: flags = 0x8302; break;
        default: setup_file_fatal(1, name); break;
        }
        /* A copy in memory cannot be written; that of a member is given up,
         * any other is a fatal error. */
        if ((mode & 2) && catalogue != -1 &&
            setup_file_catalogue[catalogue].buffer != 0) {
            if (setup_file_catalogue[catalogue].flags & 16) {
                setup_memory_free(setup_file_catalogue[catalogue].buffer);
                setup_file_catalogue[catalogue].buffer = 0;
            } else {
                setup_file_fatal(9, name);
            }
        }
        if (catalogue != -1 && setup_file_catalogue[catalogue].buffer != 0) {
            /* Held in memory: read from there. */
            setup_file_slots[slot].catalogue_index = catalogue;
            setup_file_slots[slot].available = 0;
            setup_file_slots[slot].position = 0L;
            setup_file_slots[slot].name = setup_file_catalogue[catalogue].name;
            setup_file_slots[slot].descriptor = 0;
            setup_file_slots[slot].mode = mode;
        } else {
            /* On disk: find the drive, which becomes the current one, and
             * open the file; ask the user as long as that fails. */
            if (mode & 1) {
                if (!setup_file_check_with_retry(name)) {
                    setup_file_activity--;
                    return -1;
                }
            } else {
                setup_file_find_drive(name);
            }
            descriptor = -1;
            do {
                descriptor = setup_file_dos_open(name, flags, flags == 0x8001 ? 0x100 : 0x180);
                if (descriptor != -1)
                    break;
                else {
                    if (!setup_file_retry(2, (char SETUP_FAR *)name)) {
                        setup_file_activity--;
                        return -1;
                    }
                }
            } while (1);
            /* A loose file is no member of an archive any more, and its size
             * is that on the disk. */
            if (exists != 0 && catalogue != -1) {
                setup_file_catalogue[catalogue].flags &= ~16;
                setup_file_catalogue[catalogue].size = 0UL;
            }
            if (catalogue != -1) {
                setup_file_catalogue[catalogue].size = setup_file_dos_seek(descriptor, 0L, 2);
                setup_file_dos_seek(descriptor, 0L, 0);
            }
            setup_file_slots[slot].catalogue_index = catalogue;
            setup_file_slots[slot].position = 0L;
            setup_file_slots[slot].available = 0;
            setup_file_slots[slot].descriptor = descriptor;
            setup_file_slots[slot].mode = mode;
            if (catalogue != -1)
                setup_file_slots[slot].name = setup_file_catalogue[catalogue].name;
            else
                setup_file_slots[slot].name = 0;
            /* If the row asks for it and there is room, load the file into
             * extended memory and go on from there. */
            if (catalogue != -1 && (setup_file_catalogue[catalogue].flags & 6) &&
                !(mode & 2)) {
                setup_file_catalogue[catalogue].size = position = setup_file_length(slot);
                if (setup_pool_largest_free(1) >= position) {
                    setup_file_catalogue[catalogue].buffer = setup_pool_allocate(position, 1);
                    setup_0895_0aef(slot, setup_file_catalogue[catalogue].buffer, position);
                    setup_file_slots[slot].position = 0L;
                    setup_file_dos_close(descriptor);
                    setup_file_slots[slot].descriptor = 0;
                }
            }
        }
    }
    setup_file_activity--;
    return slot;
}

/* [0895:09CA] Close a file. A copy in memory stays there unless the row has
 * flag 8. A handle that is not open is a fatal error. */
void SETUP_FAR setup_file_close(int handle)
{
    register int catalogue;
    register int slot = handle;

    if (!setup_file_validate(slot, 4, (char SETUP_FAR *)0))
        return;
    setup_file_activity++;
    catalogue = setup_file_slots[slot].catalogue_index;
    if (catalogue != -1 && setup_file_catalogue[catalogue].buffer != 0) {
        if (setup_file_catalogue[catalogue].flags & 8) {
            setup_memory_free(setup_file_catalogue[catalogue].buffer);
            setup_file_catalogue[catalogue].buffer = 0;
        }
    } else {
        setup_file_dos_close(setup_file_slots[slot].descriptor);
    }
    setup_file_slots[slot].available = 1;
    setup_file_activity--;
}

/* [0895:0AA1] The DOS handle behind a handle: 0 for a file in memory, -1 for
 * a slot that is not in use.
 *
 * ORIGINAL: a slot that was closed still gives its old DOS handle, unless
 * that is 0. */
int SETUP_FAR setup_file_descriptor(int handle)
{
    if (handle >= 0 && handle < 20 &&
        (setup_file_slots[handle].available == 0 ||
         setup_file_slots[handle].descriptor != 0))
        return setup_file_slots[handle].descriptor;
    return -1;
}

/* [0895:0AEF] Read up to `size` bytes; returns the number read. If the row of
 * the file has a size, reading ends there, so a member of an archive ends
 * where the next one starts.
 *
 * DOS cannot write to extended memory: for a buffer there the bytes go
 * through a block of conventional memory, half of the largest free one and at
 * most 5000 bytes.
 *
 * DEFECT: an error of DOS is not recognized; it counts as 65535 bytes read,
 * and the loop goes on.
 * DEFECT: the size of the row is loaded before the index is tested for -1;
 * for a file that is not listed, in SETUP every file, this reads row -1. The
 * value is then not used. */
unsigned long SETUP_FAR setup_file_read(int handle, void SETUP_FAR *buffer,
                                       unsigned long size)
{
    int descriptor;
    unsigned long catalogue_size;
    long total;
    long capacity;
    void SETUP_FAR *temporary;
    long chunk;
    register int slot = handle;
    register int catalogue;

    if (!setup_file_validate(slot, 5, (char SETUP_FAR *)0))
        return 0L;
    setup_file_activity++;
    descriptor = setup_file_slots[slot].descriptor;
    catalogue = setup_file_slots[slot].catalogue_index;
    catalogue_size = setup_file_catalogue[catalogue].size;
    if (catalogue_size && catalogue != -1 &&
        setup_file_catalogue[catalogue].size)
        size = setup_file_catalogue[catalogue].size -
               setup_file_slots[slot].position < size ?
               setup_file_catalogue[catalogue].size -
               setup_file_slots[slot].position : size;
    total = 0L;
    if (size) {
        buffer = (void SETUP_FAR *)setup_memory_normalize_pointer(buffer);
        if (descriptor) {
            if (setup_pool_is_token(buffer)) {
                capacity = (setup_memory_largest_block() >> 1) & 0xFFFFFFF0UL;
                capacity = (unsigned long)capacity < 5000UL ? capacity : 5000UL;
                temporary = setup_memory_allocate(capacity, 32);
                while (size) {
                    chunk = setup_file_dos_read(descriptor, temporary,
                         (unsigned int)(size < (unsigned long)capacity ? size : capacity));
                    setup_memory_copy(temporary, buffer, chunk);
                    size -= chunk;
                    total = total + chunk;
                    setup_file_slots[slot].position += chunk;
                    if (chunk < (unsigned long)capacity)
                        break;
                    buffer = SETUP_READ_ADVANCE(buffer, chunk);
                }
                setup_memory_free(temporary);
            } else {
                while (size) {
                    capacity = setup_file_dos_read(descriptor, buffer,
                        (unsigned int)(size < 32000UL ? size : 32000UL));
                    size -= capacity;
                    total += capacity;
                    setup_file_slots[slot].position += capacity;
                    if (capacity < 32000L)
                        break;
                    buffer = SETUP_READ_ADVANCE(buffer, capacity);
                    buffer = (void SETUP_FAR *)setup_memory_normalize_pointer(buffer);
                }
            }
        } else {
            setup_memory_copy(SETUP_READ_ADVANCE(
                SETUP_READ_ADVANCE(setup_file_catalogue[catalogue].buffer,
                    setup_file_catalogue[catalogue].archive_position),
                setup_file_slots[slot].position), buffer, size);
            total = size;
            setup_file_slots[slot].position += (long)size;
        }
    }
    setup_file_activity--;
    return total;
}

/* [0895:0E9F] Write `size` bytes; returns the number written. The size in the
 * row of a listed file grows with it. A file held in memory cannot be
 * written: that is a fatal error. The bytes of a buffer in extended memory go
 * through a block of conventional memory, a quarter of the largest free one
 * and at most 5000 bytes.
 *
 * DEFECT: an error of DOS counts as 65535 bytes written, as in
 * setup_file_read. */
long SETUP_FAR setup_file_write(int handle, const void SETUP_FAR *buffer,
                               long size)
{
    int descriptor;
    long total;
    long capacity;
    void SETUP_FAR *temporary;
    long chunk;
    register int slot = handle;
    register int catalogue;

    if (!setup_file_validate(slot, 6, (char SETUP_FAR *)0))
        return 0L;
    descriptor = setup_file_slots[slot].descriptor;
    catalogue = setup_file_slots[slot].catalogue_index;
    if (descriptor == 0) {
        setup_file_fatal(9, setup_file_catalogue[catalogue].name);
        return 0L;
    }
    setup_file_activity++;
    total = 0L;
    if (setup_pool_is_token(buffer)) {
        capacity = (setup_memory_largest_block() >> 2) & 0xFFFFFFF0UL;
        capacity = (unsigned long)capacity < 5000UL ? capacity : 5000UL;
        temporary = setup_memory_allocate(capacity, 32);
        while (size != 0L) {
            /* DEFECT: up to 32000 bytes are copied into a block of at most
             * 5000; setup_file_read uses `capacity` here. */
            chunk = size < 32000L ? size : 32000L;
            setup_memory_copy(buffer, temporary, chunk);
            chunk = setup_file_dos_write(descriptor, temporary, (unsigned int)chunk);
            size -= chunk;
            total += chunk;
            setup_file_slots[slot].position += chunk;
            if (chunk == 0L)
                break;
            if (catalogue != -1)
                setup_file_catalogue[catalogue].size =
                    setup_file_catalogue[catalogue].size >
                    (unsigned long)setup_file_slots[slot].position ?
                    setup_file_catalogue[catalogue].size :
                    (unsigned long)setup_file_slots[slot].position;
            buffer = SETUP_FILE_ADVANCE(buffer, chunk);
        }
        setup_memory_free(temporary);
    } else {
        while (size != 0L) {
            capacity = setup_file_dos_write(descriptor, buffer,
                                      (unsigned int)(size < 32000L ? size : 32000L));
            size -= capacity;
            total += capacity;
            setup_file_slots[slot].position += capacity;
            if (capacity == 0L)
                break;
            if (catalogue != -1)
                setup_file_catalogue[catalogue].size =
                    setup_file_catalogue[catalogue].size >
                    (unsigned long)setup_file_slots[slot].position ?
                    setup_file_catalogue[catalogue].size :
                    (unsigned long)setup_file_slots[slot].position;
            buffer = SETUP_FILE_ADVANCE(buffer, capacity);
            buffer = setup_memory_normalize_pointer(buffer);
        }
    }
    setup_file_activity--;
    return total;
}

/* [0895:120A] Move the place of the next read or write; returns the new
 * place, counted from the start of the file (of the member, in an archive).
 *
 * DEFECT: origin 2 has three meanings. For a plain file on disk it is that of
 * DOS. For a member of an archive on disk `position` counts back from the
 * last byte, and 0 is the last byte, not the end behind it. For a file in
 * memory a negative `position` is added with its sign changed, which leads
 * past the end. */
long SETUP_FAR setup_file_seek(int handle, long position, int origin)
{
    int descriptor;
    int catalogue;
    register int slot = handle;

    if (!setup_file_validate(slot, 7, (char SETUP_FAR *)0))
        return 0L;
    setup_file_activity++;
    catalogue = setup_file_slots[slot].catalogue_index;
    descriptor = setup_file_slots[slot].descriptor;
    if (descriptor == 0) {
        /* In memory. */
        switch (origin) {
        case 0:
            position = position < 0L ? 0L : position;
            setup_file_slots[slot].position = 0L;
            break;
        case 2:
            position = position > 0L ? 0L : position;
            position = -position;
            setup_file_slots[slot].position =
                setup_file_catalogue[setup_file_slots[slot].catalogue_index].size;
            break;
        case 1:
            break;
        default:
            setup_file_fatal(8, setup_file_slots[slot].name);
            break;
        }
        setup_file_slots[slot].position += position;
    } else {
        if (catalogue != -1 && setup_file_catalogue[catalogue].flags & 16) {
            /* A member of an archive on disk. */
            if (origin == 0) {
                setup_file_dos_seek(descriptor,
                    position + setup_file_catalogue[catalogue].archive_position, origin);
                setup_file_slots[slot].position = position;
                setup_file_activity--;
                return position;
            }
            if (origin == 2) {
                position = position > 0L ? position : 0L;
                position = (long)(setup_file_catalogue[catalogue].size + -1L) > position ?
                    position : setup_file_catalogue[catalogue].size + -1L;
                setup_file_dos_seek(descriptor,
                    setup_file_catalogue[catalogue].archive_position +
                    setup_file_catalogue[catalogue].size + -1L - position, 0);
                setup_file_slots[slot].position =
                    setup_file_catalogue[catalogue].size + -1L - position;
                goto done;
            }
        }
        setup_file_slots[slot].position =
            setup_file_dos_seek(descriptor, position, origin);
        if (catalogue != -1)
            setup_file_slots[slot].position -=
                (long)setup_file_catalogue[catalogue].archive_position;
    }
done:
    setup_file_activity--;
    return setup_file_slots[slot].position;
}

/* [0895:1577] As setup_file_find_drive, but while the file is missing ask
 * the user through setup_file_retry. Returns 0 when the handler gives up,
 * else 1. */
int SETUP_FAR setup_file_check_with_retry(const char SETUP_FAR *name)
{
    if (!name)
        return 0;
    while (!setup_file_find_drive(name)) {
        if (!setup_file_retry(2, (char SETUP_FAR *)name))
            return 0;
    }
    return 1;
}

/* [0895:15B8] Whether a file can be opened: the number of its drive plus one,
 * or 0. For a member of an archive without a loose file the archive is looked
 * for. A file that is not on the current drive is looked for on all drives,
 * from the highest down, if setup_file_search_drives is set.
 *
 * ORIGINAL: a drive on which the search found the file stays the current one;
 * setup_file_open relies on it. */
int SETUP_FAR setup_file_find_drive(const char SETUP_FAR *name)
{
    int parent;
    int original_drive;
    register int catalogue;
    register int descriptor;
    if (!name)
        return 0;
    setup_file_found_drive = -1;
    descriptor = setup_file_dos_open(name, 0x8001, 0x100);
    if (descriptor != -1) {
        setup_file_dos_close(descriptor);
        return setup_file_getdisk() + 1;
    }
    catalogue = setup_file_catalogue_find(name);
    if (catalogue != -1) {
        parent = setup_file_catalogue[catalogue].archive_index;
        if (catalogue != -1 && (setup_file_catalogue[catalogue].flags & 16))
            return setup_file_find_drive(setup_file_catalogue[parent].name);
    }
    if (!setup_file_search_drives)
        return 0;
    {
        original_drive = setup_file_getdisk();
        catalogue = setup_file_highest_drive;
        while (catalogue != -1) {
            if (setup_100d_0031(catalogue)) {
                setup_file_setdisk(catalogue);
                descriptor = setup_file_dos_open(name, 0x8001, 0x100);
                if (descriptor != -1) {
                    setup_file_dos_close(descriptor);
                    setup_file_found_drive = catalogue + 1;
                    return setup_file_found_drive;
                }
            }
            catalogue--;
        }
        setdisk(original_drive);
        return 0;
    }
    return 0;
}

/* [0895:16D8] The size of an open file, from its row or from DOS. */
unsigned long SETUP_FAR setup_file_length(int handle)
{
    register int slot = handle;
    if (setup_file_slots[slot].catalogue_index != -1 &&
        setup_file_catalogue[setup_file_slots[slot].catalogue_index].size)
        return setup_file_catalogue[setup_file_slots[slot].catalogue_index].size;
    return filelength(setup_file_slots[slot].descriptor);
}

/* [0895:175D] The disk that a file is on, -1 if it is not listed (in SETUP
 * always). For a member of an archive it is that of the archive. A row that
 * is not a member has the number of the disk in archive_index;
 * diagnostics/errors.c asks the user for that disk. */
int SETUP_FAR setup_file_archive_drive(const char SETUP_FAR *name)
{
    register int catalogue = setup_file_catalogue_find(name);
    if (catalogue != -1) {
        if (setup_file_catalogue[catalogue].flags & 16)
            return setup_file_archive_drive(setup_file_catalogue[
                setup_file_catalogue[catalogue].archive_index].name);
        return setup_file_catalogue[catalogue].archive_index;
    }
    return catalogue;
}

/* [0895:17DA] Turn the search of setup_file_find_drive on other drives on or
 * off; returns the old setting. */
int SETUP_FAR setup_file_set_search_drives(int enabled)
{
    int previous = setup_file_search_drives;
    setup_file_search_drives = enabled;
    return previous;
}

/* [0895:17F6] Returns 0. Nothing in the program calls it. */
long SETUP_FAR setup_file_zero_long(void)
{
    return 0L;
}

/* [0895:1801] Delete a file and its copy in memory; 1 if DOS deleted it, else
 * 0. For a member of an archive held in memory that copy is the block of the
 * whole archive, as in setup_file_open. */
int SETUP_FAR setup_file_remove(const char SETUP_FAR *name)
{
    register int catalogue;
    if (!name)
        return 0;
    setup_file_activity++;
    catalogue = setup_file_catalogue_find(name);
    if (catalogue != -1 && setup_file_catalogue[catalogue].buffer) {
        setup_memory_free(setup_file_catalogue[catalogue].buffer);
        setup_file_catalogue[catalogue].buffer = 0;
    }
    catalogue = !setup_file_unlink(name);
    setup_file_activity--;
    return catalogue;
}

/* [0895:189E] Create a file, or empty the one there is; 1, or 0 if that
 * failed. */
int SETUP_FAR setup_file_create(const char SETUP_FAR *name)
{
    register int slot;
    if (!name)
        return 0;
    slot = setup_file_open(name, 2);
    if (slot != -1) {
        setup_file_close(slot);
        return 1;
    }
    return 0;
}

/* [0895:18D6] Free all slots and, if setup_file_preload_enabled is set, load
 * the files marked for it into extended memory. A message is printed once, in
 * front of the first of them, if there is room.
 *
 * ORIGINAL: the result of setup_file_open is not tested here, in
 * setup_file_release and in setup_file_force_preload; -1 would be a fatal
 * error in setup_file_close. */
void SETUP_FAR setup_file_initialize(void)
{
    struct setup_file_catalogue_entry SETUP_FAR *entry;
    int previous;
    register int slot;
    register int displayed = 0;
    for (slot = 0; slot < 20; slot++)
        setup_file_slots[slot].available = 1;
    if (setup_file_preload_enabled) {
        entry = setup_file_catalogue;
        while (entry->name && *entry->name) {
            if (entry->flags & 2) {
                if ((long)setup_pool_largest_free(1) > 0L && !displayed) {
                    printf(setup_file_preload_text);
                    displayed = 1;
                }
                previous = entry->flags;
                entry->flags |= 4;
                entry->flags &= ~8;
                setup_file_close(setup_file_open(entry->name, 1));
                entry->flags &= ~12;
                entry->flags |= previous & 12;
            }
            entry++;
        }
    }
}

/* [0895:19B7] Drop the copy of a file in memory; 0 if the file is not listed,
 * else 1. Nothing in the program calls it. */
int SETUP_FAR setup_file_release(const char SETUP_FAR *name)
{
    int previous;
    register int catalogue;
    if ((catalogue = setup_file_catalogue_find(name)) == -1)
        return 0;
    if (!setup_file_catalogue[catalogue].buffer)
        return 1;
    {
        previous = setup_file_catalogue[catalogue].flags;
        setup_file_catalogue[catalogue].flags &= ~4;
        setup_file_catalogue[catalogue].flags |= 8;
        setup_file_close(setup_file_open(name, 1));
        setup_file_catalogue[catalogue].flags = previous;
    }
    return 1;
}

/* [0895:1A6A] Does nothing. setup_file_cleanup (engine/lifecycle.c) calls
 * it. */
void SETUP_FAR setup_file_noop(void)
{
}

/* [0895:1A6F] End the program with `error` unless `handle` is that of an open
 * file. Returns 1. */
int SETUP_FAR setup_file_validate(int handle, int error,
                                const char SETUP_FAR *context)
{
    register int slot = handle;
    register int code = error;
    if (slot < 0 || slot >= 20)
        setup_file_fatal(code, context);
    if (setup_file_slots[slot].available != 0)
        setup_file_fatal(code, context);
    return 1;
}

/* [0895:1ABD] The row of a name in the catalogue, -1 if it is not listed.
 * Upper and lower case are the same. Here always -1. */
int SETUP_FAR setup_file_catalogue_find(const char SETUP_FAR *name)
{
    char SETUP_FAR *entry_name;
    register int i = 0;
    for (;;) {
        entry_name = setup_file_catalogue[i].name;
        if (entry_name == NULL)
            break;
        if (!*entry_name)
            break;
        if (stricmp(entry_name, name) == 0)
            return i;
        ++i;
    }
    return -1;
}

/* [0895:1B24] Report an error that the user may be able to repair; returns
 * the answer of the handler, 0 to give up. The handler gets the name without
 * its path.
 *
 * ORIGINAL: the name is changed to upper case in the string of the caller,
 * and strupr is called with a null pointer if there is none. */
int SETUP_FAR setup_file_retry(int error, char SETUP_FAR *name)
{
    char SETUP_FAR *base = NULL;
    if (name != NULL) {
        base = strrchr(name, '\\');
        if (base != NULL)
            ++base;
        else
            base = name;
    }
    strupr(base);
    return setup_file_error_handler(error, base);
}

/* [0895:1B90] Report an error and end the program. */
void SETUP_FAR setup_file_fatal(int error, const char SETUP_FAR *context)
{
    setup_file_error_handler(error, context);
    setup_file_cleanup();
    exit(5);
}

/* [0895:1BB4] Load a listed file into extended memory now, if there is room;
 * 0 if it is not listed, else 1. Nothing in the program calls it. */
int SETUP_FAR setup_file_force_preload(const char SETUP_FAR *name)
{
    int flags;
    int handle;
    register int catalogue;
    catalogue = setup_file_catalogue_find(name);
    if (catalogue == -1) return 0;
    flags = setup_file_catalogue[catalogue].flags;
    setup_file_catalogue[catalogue].flags |= 4;
    setup_file_catalogue[catalogue].flags &= ~8;
    handle = setup_file_open(name, 1);
    setup_file_close(handle);
    setup_file_catalogue[catalogue].flags = flags;
    return 1;
}

/* [0895:1C4D] Set the size of an open file on disk; 1, or 0 if that failed.
 * Nothing in the program calls it.
 *
 * ORIGINAL: for a file in memory it is asked for DOS handle 0. */
int SETUP_FAR setup_file_resize(int handle, long size)
{
    register int file = handle;
    register int descriptor;
    if (setup_file_validate(file, 6, 0L)) {
        descriptor = setup_file_descriptor(file);
        if (descriptor != -1)
            return chsize(descriptor, size) != -1;
    }
    return 0;
}

/* [0894:0006] and [0894:000F] Two stubs that always return 0. In the game
 * the start calls _OvrInitEms and _OvrInitExt of the Borland library in their
 * place, which give the overlay manager expanded and extended memory. The
 * arguments (engine/lifecycle.c) are not read. */
int SETUP_FAR setup_0894_0006()
{
    return 0;
}

int SETUP_FAR setup_0894_000f()
{
    return 0;
}
