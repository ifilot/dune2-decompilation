#ifndef SETUP_PROJECT_CONFIG_H
#define SETUP_PROJECT_CONFIG_H

#include "abi.h"

#define SETUP_CONFIG_SIZE 10

/* The bytes of DUNE.CFG and of the buffer with its contents. The menus set
 * bytes 0 to 5. The game reads them through its struct Config
 * (src/dune2/include/file.h).
 *   0      video mode; SETUP always writes 12. The game also knows 7, 8, 10
 *          and 11
 *   1..3   devices for music, effects and digitized sound (menus.c)
 *   4, 5   mouse and extended memory, 0 or 1
 *   6, 7   not used by either program; SETUP writes 0
 *   8      not used either, and written as it is, not encoded
 *   9      checksum: the sum of bytes 0 to 7 before they are encoded,
 *          XOR A5h */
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

/* The values of byte 0 and of the two options. */
#define SETUP_CONFIG_SETUP_CONSTANT_VALUE 12
#define SETUP_CONFIG_OPTION_DISABLED 0
#define SETUP_CONFIG_OPTION_ENABLED 1

/* The numbers of the devices as stored in bytes 1 to 3, not their place in
 * the menu. Several cards for music and effects share the number 1. */
#define SETUP_SOUND_NONE 0
#define SETUP_SOUND_SHARED 1
#define SETUP_DIGITIZED_SB 1
#define SETUP_DIGITIZED_SB_PRO 2
#define SETUP_SOUND_PC_SPEAKER 4
#define SETUP_DIGITIZED_ADLIB_GOLD 4
#define SETUP_SOUND_TANDY 5
#define SETUP_SOUND_MT32 6
#define SETUP_SOUND_CANVAS 7

/* The bytes that are encoded, and the number they are XORed with. */
#define SETUP_CONFIG_CODEC_DATA_SIZE 8
#define SETUP_CONFIG_CODEC_XOR_KEY 0xA5

/* All four work on the buffer of the caller. Writing leaves it encoded, and
 * decoding changes it even when the checksum is wrong (config.c). */
void setup_config_encode(unsigned char SETUP_FAR *config);
int setup_config_decode(unsigned char SETUP_FAR *config);
int SETUP_FAR setup_config_write(const char SETUP_FAR *name,
                               unsigned char SETUP_FAR *config);
int SETUP_FAR setup_config_read(const char SETUP_FAR *name,
                              unsigned char SETUP_FAR *config);

#endif
