/* Configuration file I/O and in-place codec, in original function order.
 * Keep the original failure behavior and buffer mutations.
 */
#include "config.h"
#include "files.h"

/* 085E:0002. The caller's buffer remains encoded on every return path.
 * An unsuccessful open is still passed to write and close; the library owns
 * that failure handling. Close's return value is ignored.
 */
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

/* 085E:0064. The raw DOS path intentionally bypasses the file catalogue.
 * Open failure leaves the buffer unchanged. A short/error read can change
 * part of it and is never decoded. A full read is closed before decoding;
 * invalid checksums still leave bytes 0..7 decoded.
 */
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

/* Reconstructed from v1.0 SETUP.EXE, 085E:00C5 and 085E:0110.
 * BC3.1 -ml emits all 75 encoder bytes and all 96 decoder bytes exactly.
 * Local declaration order, compound assignments, and explicit return branches
 * retain the original code generation; do not simplify without the exact gate.
 * Both functions mutate in place, even when checksum validation fails.
 * Byte 8 is untouched. Byte 9 remains the encoded checksum after decoding.
 */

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
