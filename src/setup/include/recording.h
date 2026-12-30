#ifndef DUNE2_SETUP_RECORDING_H
#define DUNE2_SETUP_RECORDING_H
#include "../config.h"
/* Names describe file/input observations; original identifiers are unknown. */
extern char setup_recording_mode;                 /* DS:0F62 */
extern int setup_recording_file;                  /* DS:0F63 */
extern int setup_recording_command;               /* DS:0F65 */
extern int setup_recording_parameter;             /* DS:0F67 */
extern int setup_recording_x;                     /* DS:0F69 */
extern int setup_recording_y;                     /* DS:0F6B */
extern int setup_recording_pending;               /* DS:0F6D */
extern int setup_recording_input_x;               /* DS:0FB0 */
extern int setup_recording_input_y;               /* DS:0FB2 */
extern char setup_recording_input_flag;           /* DS:0FE9 */
extern int setup_recording_seed_a;                /* DS:15F4 */
extern int setup_recording_seed_b;                /* DS:15F2 */
extern int setup_recording_reset;                 /* DS:15F6 */
void SETUP_FAR setup_recording_set_mode(int mode, const char SETUP_FAR *name);
void SETUP_FAR setup_10d2_04e9(int mask);
void SETUP_FAR setup_10d2_04ad(int mask);
void SETUP_FAR setup_10d2_0a48(int code);
void SETUP_FAR setup_1235_0131(void);
void SETUP_FAR setup_1235_0163(void);
#endif
