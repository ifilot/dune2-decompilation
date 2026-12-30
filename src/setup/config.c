/* The file DUNE.CFG: ten bytes with the choices of the user (config.h), read,
 * written, encoded and decoded.
 *
 * Segment 085E, 0002..016F. The game has the same routines in
 * src/dune2/engine/files/config.c. */
#include "config.h"
#include "files.h"

/* [085E:0002] Encode the bytes and write them to the file; 1 if all ten were
 * written, else 0. The buffer of the caller stays encoded.
 *
 * ORIGINAL: the result of setup_file_open is not tested. It is never -1 here:
 * when the file cannot be created, the error handler that main installs ends
 * the program (diagnostics/errors.c). So 0 is returned only when the disk is
 * full; when DOS reports an error, setup_file_write goes on in its loop (see
 * DEFECT there). */
int SETUP_FAR setup_config_write(const char SETUP_FAR *name,
                               unsigned char SETUP_FAR *config)
{
    int result;
    register int handle;

    setup_config_encode(config);
    handle = setup_file_open(name, 2);
    result = setup_file_write(handle, config, (long)SETUP_CONFIG_SIZE)
             == (long)SETUP_CONFIG_SIZE;
    setup_file_close(handle);
    return result;
}

/* [085E:0064] Read the file and decode the bytes; 1, or 0 if there is no
 * file, if it is too short or if its checksum is wrong. It is read with DOS
 * calls, so a missing file does not bring up the error handler.
 *
 * ORIGINAL: after a short read part of the buffer has changed and is not
 * decoded; after a wrong checksum all of it has changed. */
int SETUP_FAR setup_config_read(const char SETUP_FAR *name,
                              unsigned char SETUP_FAR *config)
{
    int result;
    register int handle;

    handle = setup_dos_open(name, 0x8001, 0x0100);
    if (handle == -1)
        return 0;
    result = setup_dos_read(handle, config, SETUP_CONFIG_SIZE);
    setup_dos_close(handle);
    if (result != SETUP_CONFIG_SIZE)
        return 0;
    return setup_config_decode(config);
}

/* [085E:00C5] Encode bytes 0 to 7: the number of bytes still to come (7 for
 * the first, 0 for the last) is added to each, and the sum XORed with A5h.
 * Byte 9 becomes the sum of the plain bytes, XOR A5h. Byte 8 is left as it
 * is. */

void setup_config_encode(unsigned char SETUP_FAR *config)
{
    unsigned char SETUP_FAR *p;
    unsigned char checksum = 0;
    register unsigned char count;
    p = config;
    count = SETUP_CONFIG_CODEC_DATA_SIZE;
    while (count--) {
        checksum += *p;
        *p += count;
        *p ^= SETUP_CONFIG_CODEC_XOR_KEY;
        p++;
    }
    config[SETUP_CONFIG_OFFSET_CHECKSUM] = checksum ^ SETUP_CONFIG_CODEC_XOR_KEY;
}

/* [085E:0110] The reverse of setup_config_encode; 1 if the checksum is
 * right, else 0. The bytes are decoded in either case; byte 9 stays as it
 * was read. */
int setup_config_decode(unsigned char SETUP_FAR *config)
{
    unsigned char SETUP_FAR *p;
    unsigned char checksum = 0;
    register unsigned char count;
    p = config;
    count = SETUP_CONFIG_CODEC_DATA_SIZE;
    while (count--) {
        *p ^= SETUP_CONFIG_CODEC_XOR_KEY;
        *p -= count;
        checksum += *p;
        p++;
    }
    if (config[SETUP_CONFIG_OFFSET_CHECKSUM] == (checksum ^ SETUP_CONFIG_CODEC_XOR_KEY)) return 1;
    else return 0;
}
