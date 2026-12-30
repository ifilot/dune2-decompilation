/* Catalogue and DOS-backed file operations, in original function order.
 * Error callbacks, retries and partial I/O retain the original behavior.
 */
#include "files.h"
#include <io.h>
#include <dir.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define setup_0895_0aef setup_file_read
#define setup_0895_120a setup_file_seek
#define SETUP_FILE_ADVANCE(pointer,count) ((const void SETUP_FAR *)((unsigned long)(pointer)+(count)))
#define SETUP_READ_ADVANCE(pointer,count) ((void SETUP_FAR *)((unsigned long)(pointer)+(count)))
int SETUP_FAR setup_file_getdisk(void)
{
    int result;
    setup_file_activity++;
    result = getdisk();
    setup_file_activity--;
    return result;
}

int SETUP_FAR setup_file_setdisk(int drive)
{
    int result;
    setup_file_activity++;
    result = setdisk(drive);
    setup_file_activity--;
    return result;
}

int SETUP_FAR setup_file_dos_close(int descriptor)
{
    int result;
    setup_file_activity++;
    result = setup_dos_close(descriptor);
    setup_file_activity--;
    return result;
}

int SETUP_FAR setup_file_unlink(const char SETUP_FAR *name)
{
    int result;
    setup_file_activity++;
    result = unlink(name);
    setup_file_activity--;
    return result;
}

long SETUP_FAR setup_file_dos_seek(int descriptor, long position, int origin)
{
    long result;
    setup_file_activity++;
    result = setup_dos_seek(descriptor, position, origin);
    setup_file_activity--;
    return result;
}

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

int SETUP_FAR setup_file_dos_open(const char SETUP_FAR *name,
                            int flags, int permissions)
{
    int result;
    setup_file_activity++;
    result = setup_dos_open(name, flags, permissions);
    setup_file_activity--;
    return result;
}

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
        slot = setup_file_open(setup_file_catalogue[
            setup_file_catalogue[catalogue].archive_index].name, mode);
        if (!(setup_file_catalogue[setup_file_slots[slot].catalogue_index].flags & 1)) {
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
            if (previous != -1)
                setup_file_catalogue[previous].size = setup_file_length(slot) -
                    setup_file_catalogue[previous].archive_position;
            setup_file_catalogue[setup_file_slots[slot].catalogue_index].flags |= 1;
        }
        setup_file_slots[slot].catalogue_index = catalogue;
        setup_file_slots[slot].name = setup_file_catalogue[catalogue].name;
        setup_0895_120a(slot, 0L, 0);
    } else {
        flags = 0x8001;
        switch (mode) {
        case 1: flags = 0x8001; break;
        case 3: flags = 0x8004; break;
        case 2: flags = 0x8302; break;
        default: setup_file_fatal(1, name); break;
        }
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
            setup_file_slots[slot].catalogue_index = catalogue;
            setup_file_slots[slot].available = 0;
            setup_file_slots[slot].position = 0L;
            setup_file_slots[slot].name = setup_file_catalogue[catalogue].name;
            setup_file_slots[slot].descriptor = 0;
            setup_file_slots[slot].mode = mode;
        } else {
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

int SETUP_FAR setup_file_descriptor(int handle)
{
    if (handle >= 0 && handle < 20 &&
        (setup_file_slots[handle].available == 0 ||
         setup_file_slots[handle].descriptor != 0))
        return setup_file_slots[handle].descriptor;
    return -1;
}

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

unsigned long SETUP_FAR setup_file_length(int handle)
{
    register int slot = handle;
    if (setup_file_slots[slot].catalogue_index != -1 &&
        setup_file_catalogue[setup_file_slots[slot].catalogue_index].size)
        return setup_file_catalogue[setup_file_slots[slot].catalogue_index].size;
    return filelength(setup_file_slots[slot].descriptor);
}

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

int SETUP_FAR setup_file_set_search_drives(int enabled)
{
    int previous = setup_file_search_drives;
    setup_file_search_drives = enabled;
    return previous;
}

long SETUP_FAR setup_file_zero_long(void)
{
    return 0L;
}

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

void SETUP_FAR setup_file_noop(void)
{
}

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

void SETUP_FAR setup_file_fatal(int error, const char SETUP_FAR *context)
{
    setup_file_error_handler(error, context);
    setup_file_cleanup();
    exit(5);
}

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

/* Compatibility entry points ignore the caller arguments. */
int SETUP_FAR setup_0894_0006()
{
    return 0;
}

int SETUP_FAR setup_0894_000f()
{
    return 0;
}
