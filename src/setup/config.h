#ifndef SETUP_PROJECT_CONFIG_H
#define SETUP_PROJECT_CONFIG_H

#include "abi.h"

#define SETUP_CONFIG_SIZE 10

/* Byte offsets in the on-disk configuration record and its in-memory buffer.
 * The UI uses bytes 1..5 for device selections and yes/no options. Byte 0 is
 * assigned a fixed value when the questions begin. The meanings of bytes 6
 * and 7 are not established by the setup UI; byte 8 is carried through the
 * codec unchanged, and byte 9 stores the encoded checksum.
 */
#define SETUP_CONFIG_OFFSET_SETUP_CONSTANT 0
#define SETUP_CONFIG_OFFSET_MUSIC_DEVICE 1
#define SETUP_CONFIG_OFFSET_EFFECTS_DEVICE 2
#define SETUP_CONFIG_OFFSET_DIGITIZED_DEVICE 3
#define SETUP_CONFIG_OFFSET_MOUSE_OPTION 4
#define SETUP_CONFIG_OFFSET_MEMORY_OPTION 5
#define SETUP_CONFIG_OFFSET_UNKNOWN_6 6
#define SETUP_CONFIG_OFFSET_UNKNOWN_7 7
#define SETUP_CONFIG_OFFSET_CODEC_UNCHANGED 8
#define SETUP_CONFIG_OFFSET_CHECKSUM 9

/* Values directly assigned by the setup UI. Device fields store values from
 * the device tables; their hardware-specific codes are defined there.
 */
#define SETUP_CONFIG_SETUP_CONSTANT_VALUE 12
#define SETUP_CONFIG_OPTION_DISABLED 0
#define SETUP_CONFIG_OPTION_ENABLED 1

/* Values stored in the device-selection fields, distinct from the numbered
 * menu-table indices. Several music/effects labels share value 1, so it is
 * named only as a shared code rather than after any one hardware label.
 */
#define SETUP_SOUND_NONE 0
#define SETUP_SOUND_SHARED 1
#define SETUP_DIGITIZED_SB 1
#define SETUP_DIGITIZED_SB_PRO 2
#define SETUP_SOUND_PC_SPEAKER 4
#define SETUP_DIGITIZED_ADLIB_GOLD 4
#define SETUP_SOUND_TANDY 5
#define SETUP_SOUND_MT32 6
#define SETUP_SOUND_CANVAS 7

/* The codec transforms the first eight bytes using this XOR key. */
#define SETUP_CONFIG_CODEC_DATA_SIZE 8
#define SETUP_CONFIG_CODEC_XOR_KEY 0xA5

/* Encode/decode mutate bytes 0..7. Byte 8 is untouched; byte 9 holds the
 * encoded checksum. Decode also mutates the buffer on checksum failure. */
void setup_config_encode(unsigned char SETUP_FAR *config);
int setup_config_decode(unsigned char SETUP_FAR *config);
int SETUP_FAR setup_config_write(const char SETUP_FAR *name,
                               unsigned char SETUP_FAR *config);
int SETUP_FAR setup_config_read(const char SETUP_FAR *name,
                              unsigned char SETUP_FAR *config);

#endif
