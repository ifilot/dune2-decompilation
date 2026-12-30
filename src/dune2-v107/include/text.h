/* Text: the numbers of the strings in the text files of the game.
 *
 * The header is the table of the strings as well: every constant has
 * its number and, in the comment, the whole string. In a comment | is
 * a carriage return, which ends a line on the screen, and a run of
 * blanks is written as one. The strings are those of ENGLISH.PAK of
 * version 1.07, decoded from that file. The file itself is not in this
 * repository.
 *
 * Different from version 1.0: "Scourge of Dune" (279) gave way to
 * "Warlord" and "Chief Warlord", "Emperor" was put in at 282 and three
 * strings were added at the end, so that the strings after 280 have
 * numbers higher by 2.
 *
 * How a name is made
 *   1. The prefix of the table, then the words of the string in order,
 *      in upper case and joined by _: as many leading words as fit in
 *      31 characters. An apostrophe is dropped (Emperor's gives
 *      EMPERORS), a format such as %s or %4d is skipped. A hint that
 *      starts with its subject and a colon has the words of the
 *      subject only.
 *   2. A string that would get the name of an earlier one gets _2, _3:
 *      STR_STOP is string 8 and STR_STOP_2 string 37.
 *   3. Where the limit of rule 1 leaves different strings with one
 *      name, the name is made by hand of words of the string, in
 *      order, with some left out.
 *      By hand: STR_ARE_YOU_SURE_QUIT_PLAYING,
 *      STR_ARE_YOU_SURE_CLEAR_SCORES, STR_ARE_YOU_SURE_RESTART,
 *      STR_ARE_YOU_SURE_PICK_NEW_HOUSE,
 *      STR_IS_PERCENT_FULL_HARVESTING, STR_IS_PERCENT_FULL_AWAITING,
 *      HINT_WARNING_SANDWORMS */
#ifndef DUNE2_TEXT_H
#define DUNE2_TEXT_H

/* STR_: the strings of the file DUNE, the text resource of the game
 * (text_string of string.c while "DUNE" is loaded; the text members of
 * the type rows, of the widgets and of the spoken messages). String 0
 * is empty and stands for "no text"; string 339 is one blank. Neither
 * has a name. */
#define STR_ATTACK                        1 /* "Attack" */
#define STR_MOVE                          2 /* "Move" */
#define STR_RETREAT                       3 /* "Retreat" */
#define STR_GUARD                         4 /* "Guard" */
#define STR_AREA_GUARD                    5 /* "Area Guard" */
#define STR_HARVEST                       6 /* "Harvest" */
#define STR_RETURN                        7 /* "Return" */
#define STR_STOP                          8 /* "Stop" */
#define STR_AMBUSH                        9 /* "Ambush" */
#define STR_SABOTAGE                     10 /* "Sabotage" */
#define STR_DIE                          11 /* "Die" */
#define STR_HUNT                         12 /* "Hunt" */
#define STR_TARGET                       13 /* "Target:" */
#define STR_MOVEMENT                     14 /* "Movement:" */
#define STR_INITIALIZING_THE_MT_32       15 /* "Initializing the MT-32" */
#define STR_OLD_SAVE_GAME_FILE_IS        16
    /* "Old save game file is incompatable with latest version." */
#define STR_INSUFFICIENT_MEMORY_BY       17
    /* "Insufficient memory by %ld bytes." */
#define STR_THE_SETUP_PROGRAM_MUST_BE    18
    /* "The setup program must be run first." */
#define STR_DESTROYED                    19 /* "%s %s destroyed." */
#define STR_UNIT_IS_UNABLE_TO_DEPLOY     20
    /* "Unit is unable to deploy here." */
#define STR_SCORE                        21 /* "Score: %d" */
#define STR_TIME_H_M                     22 /* "Time: %dh %dm" */
#define STR_YOU_HAVE_ATTAINED_THE_RANK   23
    /* "You have attained the rank of" */
#define STR_UNITS_DESTROYED_BY           24 /* "Units Destroyed By" */
#define STR_BUILDINGS_DESTROYED_BY       25 /* "Buildings Destroyed By" */
#define STR_SPICE_HARVESTED_BY           26 /* "Spice Harvested By" */
#define STR_PLAY_A_GAME                  27 /* "Play a Game" */
#define STR_REPLAY_INTRODUCTION          28 /* "Replay Introduction" */
#define STR_EXIT_GAME                    29 /* "Exit Game" */
#define STR_CANCEL                       30 /* "Cancel" */
#define STR_DEPLOY                       31 /* "Deploy" */
#define STR_LOAD                         32 /* "Load" */
#define STR_NEXT                         33 /* "Next" */
#define STR_REPAIR                       34 /* "Repair" */
#define STR_REPAIRING                    35 /* "Repairing" */
#define STR_SAVE                         36 /* "Save" */
#define STR_STOP_2                       37 /* "Stop" */
#define STR_PLACE_IT                     38 /* "Place it" */
#define STR_COMPLETED                    39 /* "Completed" */
#define STR_ON_HOLD                      40 /* "On hold" */
#define STR_BUILD_IT                     41 /* "Build it" */
#define STR_LAUNCH                       42 /* "Launch" */
#define STR_FREMEN                       43 /* "Fremen" */
#define STR_SABOTEUR                     44 /* "Saboteur" */
#define STR_PRE_SPICE_MOUND              45 /* "Pre-spice mound" */
#define STR_DONE                         46 /* "%d%% done" */
#define STR_MENTAT_BRIEFING              47 /* "Mentat Briefing" */
#define STR_SELECT_SUBJECT               48 /* "Select Subject:" */
#define STR_DMG                          49 /* "DMG" */
#define STR_HARVESTER_IS_HEADING_TO      50
    /* "Harvester is heading to refinery." */
#define STR_CONSTRUCTION_COMPLETE        51 /* "Construction complete" */
#define STR_ENEMY_UNIT_APPROACHING       52 /* "Enemy unit approaching" */
#define STR_HARKONNEN_APPROACHING        53 /* "Harkonnen approaching" */
#define STR_ATREIDES_APPROACHING         54 /* "Atreides approaching" */
#define STR_ORDOS_APPROACHING            55 /* "Ordos approaching" */
#define STR_FREMEN_APPROACHING           56 /* "Fremen approaching" */
#define STR_SARDAUKAR_APPROACHING        57 /* "Sardaukar approaching" */
#define STR_MERCENARY_APPROACHING        58 /* "Mercenary approaching" */
#define STR_SABOTEUR_APPROACHING         59 /* "Saboteur approaching" */
#define STR_HARKONNEN_UNIT_DESTROYED     60 /* "Harkonnen unit destroyed" */
#define STR_ATREIDES_UNIT_DESTROYED      61 /* "Atreides unit destroyed" */
#define STR_ORDOS_UNIT_DESTROYED         62 /* "Ordos unit destroyed" */
#define STR_FREMEN_UNIT_DESTROYED        63 /* "Fremen unit destroyed" */
#define STR_SARDAUKAR_UNIT_DESTROYED     64 /* "Sardaukar unit destroyed" */
#define STR_MERCENARY_UNIT_DESTROYED     65 /* "Mercenary unit destroyed" */
#define STR_HARKONNEN_STRUCTURE          66
    /* "Harkonnen structure destroyed" */
#define STR_ATREIDES_STRUCTURE           67
    /* "Atreides structure destroyed" */
#define STR_ORDOS_STRUCTURE_DESTROYED    68 /* "Ordos structure destroyed" */
#define STR_FREMEN_STRUCTURE_DESTROYED   69 /* "Fremen structure destroyed" */
#define STR_SARDAUKAR_STRUCTURE          70
    /* "Sardaukar structure destroyed" */
#define STR_MERCENARY_STRUCTURE          71
    /* "Mercenary structure destroyed" */
#define STR_HARKONNEN_UNIT_DEPLOYED      72 /* "Harkonnen unit deployed" */
#define STR_ATREIDES_UNIT_DEPLOYED       73 /* "Atreides unit deployed" */
#define STR_ORDOS_UNIT_DEPLOYED          74 /* "Ordos unit deployed" */
#define STR_FREMEN_UNIT_DEPLOYED         75 /* "Fremen unit deployed" */
#define STR_SARDAUKAR_UNIT_DEPLOYED      76 /* "Sardaukar unit deployed" */
#define STR_MERCENARY_UNIT_DEPLOYED      77 /* "Mercenary unit deployed" */
#define STR_WORMSIGN                     78 /* "Wormsign!" */
#define STR_SABOTEUR_APPROACHING_2       79 /* "Saboteur approaching" */
#define STR_FRIGATE_ARRIVED              80 /* "Frigate arrived" */
#define STR_MISSILE_APPROACHING          81 /* "Missile approaching" */
#define STR_YOU_HAVE_SUCCESSFULLY        82
    /* "You have successfully completed your mission." */
#define STR_YOU_HAVE_FAILED_YOUR         83
    /* "You have failed your mission." */
#define STR_SELECT_LOCATION_TO_BUILD     84 /* "Select|Location to|build." */
#define STR_PICK_TARGET_T_MINUS          85 /* "Pick Target|T-Minus: %d" */
#define STR_SELECT_TARGET                86 /* "Select|Target." */
#define STR_SELECT_DESTINATION           87 /* "Select|Destination." */
#define STR_SPICE_HOLDS_MAX              88 /* " Spice|holds: %4d|max: %4d" */
#define STR_POWER_INFO_NEEDED_OUTPUT     89 /* "Power Info|needed:|output:" */
#define STR_BASE_IS_UNDER_ATTACK         90 /* "Base is under attack" */
#define STR_DUNE_II_THE_BUILDING_OF_A    91
    /* "Dune II: The Building of A Dynasty" */
#define STR_LOAD_A_GAME                  92 /* "Load a game" */
#define STR_SAVE_THIS_GAME               93 /* "Save this game" */
#define STR_GAME_CONTROLS                94 /* "Game controls" */
#define STR_QUIT_PLAYING                 95 /* "Quit playing" */
#define STR_CONTINUE_GAME                96 /* "Continue game" */
#define STR_SELECT_A_SAVED_GAME_TO_LOAD  97
    /* "Select a saved game to load:" */
#define STR_SELECT_A_POSITION_TO_SAVE    98
    /* "Select a position to save to:" */
#define STR_EMPTY_SLOT                   99 /* "[ EMPTY SLOT ]" */
#define STR_ENTER_A_DESCRIPTION_OF_YOUR 100
    /* "Enter a description of your saved game:" */
#define STR_ARE_YOU_SURE_QUIT_PLAYING   101
    /* "Are you sure you want to quit playing?" */
#define STR_PREVIOUS                    102 /* "Previous" */
#define STR_RESTART_SCENARIO            103 /* "Restart scenario" */
#define STR_PICK_ANOTHER_HOUSE          104 /* "Pick another house" */
#define STR_ON                          105 /* "ON" */
#define STR_OFF                         106 /* "OFF" */
#define STR_YES                         107 /* "Yes" */
#define STR_NO                          108 /* "No" */
#define STR_HINTS_ARE                   109 /* "Hints are" */
#define STR_GAME_SPEED                  110 /* "Game speed" */
#define STR_MUSIC_IS                    111 /* "Music is" */
#define STR_SOUNDS_ARE                  112 /* "Sounds are" */
#define STR_SLOWEST                     113 /* "Slowest" */
#define STR_SLOW                        114 /* "Slow" */
#define STR_NORMAL                      115 /* "Normal" */
#define STR_FAST                        116 /* "Fast" */
#define STR_FASTEST                     117 /* "Fastest" */
#define STR_ARE_YOU_SURE_RESTART        118
    /* "Are you sure you wish to restart?" */
#define STR_ARE_YOU_SURE_PICK_NEW_HOUSE 119
    /* "Are you sure you wish to pick a new house?" */
#define STR_AUTO_SCROLL_IS              120 /* "Auto scroll is" */
#define STR_IS_PERCENT_FULL             121 /* " is %d percent full" */
#define STR_IS_PERCENT_FULL_HARVESTING  122
    /* " is %d percent full and harvesting" */
#define STR_IS_PERCENT_FULL_AND_HEADING 123
    /* " is %d percent full and heading back" */
#define STR_IS_PERCENT_FULL_AWAITING    124
    /* " is %d percent full and awaiting pickup" */
#define STR_IS_EMPTY                    125 /* " is empty" */
#define STR_IS_EMPTY_AND_HARVESTING     126 /* " is empty and harvesting" */
#define STR_IS_EMPTY_AND_HEADING_BACK   127 /* " is empty and heading back" */
#define STR_IS_EMPTY_AND_AWAITING       128
    /* " is empty and awaiting pickup" */
#define STR_IS_COMPLETE                 129 /* "is complete." */
#define STR_IS_COMPLETED_AND_READY_TO   130
    /* "is completed and ready to place." */
#define STR_IS_COMPLETED_AND_AWAITING   131
    /* "is completed and awaiting orders." */
#define STR_INSUFFICIENT_FUNDS          132
    /* "Insufficient funds. Construction is halted." */
#define STR_IS_DESTROYED                133 /* "is destroyed." */
#define STR_CAN_NOT_PLACE_HERE          134 /* "Can not place %s here." */
#define STR_CAN_NOT_PLACE_FOUNDATION    135
    /* "Can not place foundation here." */
#define STR_UNABLE_TO_CREATE_MORE       136 /* "Unable to create more." */
#define STR_PRODUCTION_OF_HAS_STARTED   137
    /* "Production of %s has started." */
#define STR_REPAIRING_STOPS             138 /* "Repairing stops." */
#define STR_REPAIRING_STARTS            139 /* "Repairing starts." */
#define STR_UPGRADING_STOPS             140 /* "Upgrading stops." */
#define STR_UPGRADING_STARTS            141 /* "Upgrading starts." */
#define STR_UPGRADE                     142 /* "Upgrade" */
#define STR_UPGRADING                   143 /* "Upgrading" */
#define STR_UPGRADING_DONE              144 /* "Upgrading|%d%% done" */
#define STR_INSUFFICIENT_SPICE_STORAGE  145
    /* "Insufficient spice storage available. Spice is lost." */
#define STR_RADAR_SCAN_FRIEND_ENEMY     146
    /* "Radar Scan|Friend: %2d|Enemy: %2d" */
#define STR_HARKONNEN_HARVESTER         147
    /* "Harkonnen harvester deployed" */
#define STR_ATREIDES_HARVESTER_DEPLOYED 148 /* "Atreides harvester deployed" */
#define STR_ORDOS_HARVESTER_DEPLOYED    149 /* "Ordos harvester deployed" */
#define STR_FREMEN_HARVESTER_DEPLOYED   150 /* "Fremen harvester deployed" */
#define STR_SARDAUKAR_HARVESTER         151
    /* "Sardaukar harvester deployed" */
#define STR_MERCENARY_HARVESTER         152
    /* "Mercenary harvester deployed" */
#define STR_DESTRUCT                    153 /* "Destruct" */
#define STR_HARKONNEN_UNIT_LAUNCHED     154 /* "Harkonnen unit launched" */
#define STR_ATREIDES_UNIT_LAUNCHED      155 /* "Atreides unit launched" */
#define STR_ORDOS_UNIT_LAUNCHED         156 /* "Ordos unit launched" */
#define STR_FREMEN_UNIT_LAUNCHED        157 /* "Fremen unit launched" */
#define STR_SARDAUKAR_UNIT_LAUNCHED     158 /* "Sardaukar unit launched" */
#define STR_MERCENARY_UNIT_LAUNCHED     159 /* "Mercenary unit launched" */
#define STR_FRIGATE_IN_ORBIT_AND        160
    /* "Frigate in|orbit and|awaiting|order." */
#define STR_FRIGATE_ARRIVAL_IN_T_MINUS  161
    /* "Frigate|Arrival in|T-minus %d" */
#define STR_HARKONNEN_VEHICLE_REPAIRED  162 /* "Harkonnen vehicle repaired" */
#define STR_ATREIDES_VEHICLE_REPAIRED   163 /* "Atreides vehicle repaired" */
#define STR_ORDOS_VEHICLE_REPAIRED      164 /* "Ordos vehicle repaired" */
#define STR_FREMEN_VEHICLE_REPAIRED     165 /* "Fremen vehicle repaired" */
#define STR_SARDAUKAR_VEHICLE_REPAIRED  166 /* "Sardaukar vehicle repaired" */
#define STR_MERCENARY_VEHICLE_REPAIRED  167 /* "Mercenary vehicle repaired" */
#define STR_SAND                        168 /* "Sand" */
#define STR_ROCK                        169 /* "Rock" */
#define STR_DUNE                        170 /* "Dune" */
#define STR_MOUNTAIN                    171 /* "Mountain" */
#define STR_SPICE                       172 /* "Spice" */
#define STR_SPICE_BLOOM                 173 /* "Spice Bloom" */
#define STR_STRUCTURE                   174 /* "Structure" */
#define STR_PROCEED                     175 /* "Proceed" */
#define STR_REPEAT                      176 /* "Repeat" */
#define STR_COST                        177 /* "Cost: %3d" */
#define STR_COST_999                    178 /* "Cost: 999" */
#define STR_QTY                         179 /* "Qty: %2d" */
#define STR_QTY_99                      180 /* "Qty: 99" */
#define STR_NO_UNITS_ON_ORDER           181 /* "NO UNITS ON ORDER" */
#define STR_ITEM_NAME_QTY_TOTAL         182 /* "Item Name Qty Total" */
#define STR_INVOICE_OF_UNITS_ON_ORDER   183 /* "Invoice of Units on Order" */
#define STR_TOTAL_COST                  184 /* "Total Cost :" */
#define STR_OUT_OF_STOCK                185 /* "OUT OF STOCK" */
#define STR_NEED_STRUCTURE_UPGRADE      186 /* "NEED STRUCTURE UPGRADE" */
#define STR_UPGRADE_COST                187 /* "Upgrade Cost : %d" */
#define STR_RESUME_GAME                 188 /* "Resume Game" */
#define STR_UPGRADE_2                   189 /* "Upgrade" */
#define STR_SEND_ORDER                  190 /* "Send Order" */
#define STR_BUILD_THIS                  191 /* "Build This" */
#define STR_INVOICE                     192 /* "Invoice" */
#define STR_EXIT                        193 /* "Exit" */
#define STR_CARRYALL                    194 /* "Carryall" */
#define STR_ALL_PURPOSE_CARRYALL        195 /* "All-Purpose Carryall" */
#define STR_THOPTER                     196 /* "'Thopter" */
#define STR_ORNITHIPTER                 197 /* "Ornithipter" */
#define STR_INFANTRY                    198 /* "Infantry" */
#define STR_LIGHT_INFANTRY_SQUAD        199 /* "Light Infantry Squad" */
#define STR_TROOPERS                    200 /* "Troopers" */
#define STR_HEAVY_TROOPER_SQUAD         201 /* "Heavy Trooper Squad" */
#define STR_SOLDIER                     202 /* "Soldier" */
#define STR_INFANTRY_SOLDIER            203 /* "Infantry Soldier" */
#define STR_TROOPER                     204 /* "Trooper" */
#define STR_HEAVY_TROOPER               205 /* "Heavy Trooper" */
#define STR_SABOTEUR_2                  206 /* "Saboteur" */
#define STR_INSIDIOUS_SABOTEUR          207 /* "Insidious Saboteur" */
#define STR_LAUNCHER                    208 /* "Launcher" */
#define STR_ROCKET_LAUNCHER             209 /* "Rocket Launcher" */
#define STR_DEVIATOR                    210 /* "Deviator" */
#define STR_DEVIATOR_LAUNCHER           211 /* "Deviator Launcher" */
#define STR_TANK                        212 /* "Tank" */
#define STR_COMBAT_TANK                 213 /* "Combat Tank" */
#define STR_SIEGE_TANK                  214 /* "Siege Tank" */
#define STR_HEAVY_SIEGE_TANK            215 /* "Heavy Siege Tank" */
#define STR_DEVASTATOR                  216 /* "Devastator" */
#define STR_DEVASTATOR_TANK             217 /* "Devastator Tank" */
#define STR_SONIC_TANK                  218 /* "Sonic Tank" */
#define STR_SONIC_WAVE_TANK             219 /* "Sonic Wave Tank" */
#define STR_TRIKE                       220 /* "Trike" */
#define STR_LIGHT_ATTACK_TRIKE          221 /* "Light Attack Trike" */
#define STR_RAIDER_TRIKE                222 /* "Raider Trike" */
#define STR_FAST_RAIDER_TRIKE           223 /* "Fast Raider Trike" */
#define STR_QUAD                        224 /* "Quad" */
#define STR_HEAVY_ATTACK_QUAD           225 /* "Heavy Attack Quad" */
#define STR_HARVESTER                   226 /* "Harvester" */
#define STR_SPICE_HARVESTER             227 /* "Spice Harvester" */
#define STR_MCV                         228 /* "MCV" */
#define STR_MOBILE_CONST_VEHICLE        229 /* "Mobile Const. Vehicle" */
#define STR_SANDWORM                    230 /* "Sandworm" */
#define STR_SANDWORM_2                  231 /* "Sandworm" */
#define STR_CONCRETE                    232 /* "Concrete" */
#define STR_SMALL_CONCRETE_SLAB         233 /* "Small Concrete Slab" */
#define STR_CONCRETE_4                  234 /* "Concrete 4" */
#define STR_LARGE_CONCRETE_SLAB         235 /* "Large Concrete Slab" */
#define STR_PALACE                      236 /* "Palace" */
#define STR_HOUSE_PALACE                237 /* "House Palace" */
#define STR_LIGHT_FCTRY                 238 /* "Light Fctry" */
#define STR_LIGHT_VEHICLE_FACTORY       239 /* "Light Vehicle Factory" */
#define STR_HEAVY_FCTRY                 240 /* "Heavy Fctry" */
#define STR_HEAVY_VEHICLE_FACTORY       241 /* "Heavy Vehicle Factory" */
#define STR_HI_TECH                     242 /* "Hi-Tech" */
#define STR_HI_TECH_FACTORY             243 /* "Hi-Tech Factory" */
#define STR_IX                          244 /* "IX" */
#define STR_HOUSE_OF_IX                 245 /* "House of IX" */
#define STR_WOR                         246 /* "WOR" */
#define STR_WOR_TROOPER_FACILITY        247 /* "WOR Trooper Facility" */
#define STR_CONST_YARD                  248 /* "Const. Yard" */
#define STR_CONSTRUCTION_YARD           249 /* "Construction Yard" */
#define STR_WINDTRAP                    250 /* "Windtrap" */
#define STR_WINDTRAP_POWER_CENTER       251 /* "Windtrap Power Center" */
#define STR_BARRACKS                    252 /* "Barracks" */
#define STR_INFANTRY_BARRACKS           253 /* "Infantry Barracks" */
#define STR_STARPORT                    254 /* "Starport" */
#define STR_STARPORT_FACILITY           255 /* "Starport Facility" */
#define STR_REFINERY                    256 /* "Refinery" */
#define STR_SPICE_REFINERY              257 /* "Spice Refinery" */
#define STR_REPAIR_2                    258 /* "Repair" */
#define STR_REPAIR_FACILITY             259 /* "Repair Facility" */
#define STR_WALL                        260 /* "Wall" */
#define STR_BASE_DEFENSE_WALL           261 /* "Base Defense Wall" */
#define STR_TURRET                      262 /* "Turret" */
#define STR_CANNON_TURRET               263 /* "Cannon Turret" */
#define STR_R_TURRET                    264 /* "R-Turret" */
#define STR_ROCKET_TURRET               265 /* "Rocket Turret" */
#define STR_SPICE_SILO                  266 /* "Spice Silo" */
#define STR_SPICE_STORAGE_SILO          267 /* "Spice Storage Silo" */
#define STR_OUTPOST                     268 /* "Outpost" */
#define STR_RADAR_OUTPOST               269 /* "Radar Outpost" */
#define STR_INSUFFICIENT_POWER_WINDTRAP 270
    /* "Insufficient power. Windtrap is needed." */
#define STR_SAND_FLEA                   271 /* "Sand Flea" */
#define STR_SAND_SNAKE                  272 /* "Sand Snake" */
#define STR_DESERT_MONGOOSE             273 /* "Desert Mongoose" */
#define STR_SAND_WARRIOR                274 /* "Sand Warrior" */
#define STR_DUNE_TROOPER                275 /* "Dune Trooper" */
#define STR_SQUAD_LEADER                276 /* "Squad Leader" */
#define STR_OUTPOST_COMMANDER           277 /* "Outpost Commander" */
#define STR_BASE_COMMANDER              278 /* "Base Commander" */
#define STR_WARLORD                     279 /* "Warlord" */
#define STR_CHIEF_WARLORD               280 /* "Chief Warlord" */
#define STR_RULER_OF_ARRAKIS            281 /* "Ruler of Arrakis" */
#define STR_EMPEROR                     282 /* "Emperor" */
#define STR_THREE_HOUSES_HAVE_COME_TO   283
    /* "Three Houses have come to Dune." */
#define STR_TO_TAKE_CONTROL_OF_THE_LAND 284
    /* "To take control of the land." */
#define STR_THAT_HAS_BECOME_DIVIDED     285 /* "That has become divided." */
#define STR_SELECT_YOUR_NEXT_REGION     286 /* "Select your next region" */
#define STR_AT_THE_EMPERORS_PALACE      287 /* "At the Emperor's Palace." */
#define STR_YOU_OF_ALL_PEOPLE_SHOULD    288
    /* "You, of all people, should|understand the importance of victory!" */
#define STR_YES_YOUR_EXCELLENCY_I       289 /* "Yes, your excellency. I..." */
#define STR_YOU_LET_THE_ATREIDES_DEFEAT 290
    /* "You let the Atreides defeat|you and my Sardaukar!" */
#define STR_I_DID_NOT_LET               291 /* "I did not let..." */
#define STR_I_WILL_NOT_ALLOW_IT_TO      292
    /* "I will not allow it to happen again!" */
#define STR_AT_THE_EMPERORS_PALACE_ON   293
    /* "At the Emperor's Palace|on Dune." */
#define STR_FOOLS_I_GAVE_YOU_WEAPONS    294
    /* "Fools!|I gave you weapons and troops." */
#define STR_AND_STILL_YOU_FAIL_TO       295
    /* "And still you fail|to defeat the Atreides." */
#define STR_BUT_EXCELL                  296 /* "But, excell..." */
#define STR_ENOUGH_TOGETHER_WE_MUST     297
    /* "Enough! Together we must make|sure the Atreides do not succeed!" */
#define STR_AT_THE_EMPERORS_PALACE_2    298 /* "At the Emperor's Palace." */
#define STR_I_CANNOT_BELIEVE_THE        299
    /* "I cannot believe the|incompetence I see before me!" */
#define STR_YOUR_HIGHNESS               300 /* "Your highness?" */
#define STR_I_GIVE_YOU_MY_SARDAUKAR_TO  301
    /* "I give you my Sardaukar to assist|against the Ordos, and you failed
     * me!" */
#define STR_WE                          302 /* "We..." */
#define STR_DO_NOT_FAIL_ME_AGAIN_YOU    303
    /* "Do not fail me again!|You are dismissed!" */
#define STR_AT_THE_EMPERORS_PALACE_ON_2 304
    /* "At the Emperor's Palace|on Dune." */
#define STR_THE_ORDOS_WERE_NOT_SUPPOSED 305
    /* "The Ordos were not|supposed to get this far!" */
#define STR_YOUR_HIGHNESS_LET_US        306
    /* "Your highness, let us explain..." */
#define STR_NO_MORE_EXPLANATIONS_YOU    307
    /* "No more explanations!|You are to defend my palace." */
#define STR_ONLY_TOGETHER_WILL_WE       308
    /* "Only together will|we defeat the Ordos!" */
#define STR_AT_THE_EMPERORS_PALACE_3    309 /* "At the Emperor's Palace." */
#define STR_YOU_RECEIVE_THE_ASSISTANCE  310
    /* "You receive the assistance|you require and then fail me!" */
#define STR_NO_YOUR                     311 /* "No your..." */
#define STR_MY_SARDAUKAR_COULD_HELP     312
    /* "My Sardaukar could help defeat the|Harkonnen, but you wasted them!" */
#define STR_WE_DIDNT_HAVE               313 /* "We didn't have..." */
#define STR_I_WANT_NO_EXCUSES_DO_NOT    314
    /* "I want no excuses.|Do not fail me again!" */
#define STR_AT_THE_EMPERORS_PALACE_ON_3 315
    /* "At the Emperor's Palace|on Dune." */
#define STR_I_SHOULD_HAVE_KNOWN_YOUR    316
    /* "I should have known your Houses|couldn't stand up to the
     * Harkonnen!" */
#define STR_EXCELLENCY_THEY_ARE         317 /* "Excellency, they are..." */
#define STR_SILENCE                     318 /* "Silence!" */
#define STR_YOU_ARE_TO_DEFEND_MY_PALACE 319
    /* "You are to defend my palace." */
#define STR_I_WILL_SHOW_YOU_HOW_TO      320
    /* "I will show you how|to crush the Harkonnen!" */
#define STR_THANK_YOU_FOR_PLAYING_DUNE  321
    /* "Thank you for playing Dune II." */
#define STR_SPICE_STORAGE_CAPACITY_LOW  322
    /* "Spice storage capacity low, build silos." */
#define STR_NAME_AND_RANK               323 /* "Name and Rank" */
#define STR_BATTLE                      324 /* "Battle" */
#define STR_SCORE_2                     325 /* "Score" */
#define STR_RESUME_GAME_2               326 /* "Resume Game" */
#define STR_CLEAR_LIST                  327 /* "Clear List" */
#define STR_ARE_YOU_SURE_CLEAR_SCORES   328
    /* "Are you sure you want to clear the high scores?" */
#define STR_YOU                         329 /* "You:" */
#define STR_ENEMY                       330 /* "Enemy:" */
#define STR_CREDITS_ARE_LOW_HARVEST     331
    /* "Credits are low. Harvest spice for more credits." */
#define STR_NOT_ENOUGH_POWER_FOR_RADAR  332
    /* "Not enough power for radar. Build windtraps." */
#define STR_REPAIR_STRUCTURE_FIRST      333 /* "Repair structure first" */
#define STR_HALL_OF_FAME                334 /* "Hall of Fame" */
#define STR_SELECT_PLACE_TO_HARVEST     335 /* "Select|Place to|Harvest." */
#define STR_HALL_OF_FAME_2              336 /* "Hall of Fame" */
#define STR_THERE_ARE_NO_SAVED_GAMES_TO 337
    /* "There are no saved games to load." */
#define STR_WARNING_ORIGINAL_SAVED      338
    /* "Warning: Original saved games are incompatable with the new
     * version. The battle will be restarted." */

/* INTRO_STR_: the strings of the file INTRO, which text_string reads
 * while the introduction or a finale plays (titles.c and finale.c load
 * it). Strings 0 and 38 are empty. */
#define INTRO_STR_PRESENT                 1 /* "present" */
#define INTRO_STR_THE_BUILDING_OF_A       2 /* "The Building of A Dynasty" */
#define INTRO_STR_THE_PLANET_ARRAKIS      3
    /* "The planet Arrakis, known as Dune." */
#define INTRO_STR_LAND_OF_SAND            4 /* "Land of sand." */
#define INTRO_STR_HOME_OF_THE_SPICE       5 /* "Home of the Spice Melange." */
#define INTRO_STR_THE_SPICE_CONTROLS      6
    /* "The Spice controls the Empire." */
#define INTRO_STR_WHOEVER_CONTROLS_DUNE   7
    /* "Whoever controls Dune|controls the Spice." */
#define INTRO_STR_THE_EMPEROR_HAS         8
    /* "The Emperor has proposed a|challenge to each of the Houses." */
#define INTRO_STR_THE_HOUSE_THAT          9
    /* "The House that produces the|most Spice will control Dune." */
#define INTRO_STR_THERE_ARE_NO_SET       10
    /* "There are no set territories." */
#define INTRO_STR_AND_NO_RULES_OF        11 /* "And no rules of engagement." */
#define INTRO_STR_VAST_ARMIES_HAVE       12 /* "Vast armies have arrived." */
#define INTRO_STR_NOW_THREE_HOUSES       13
    /* "Now three Houses fight|for control of Dune." */
#define INTRO_STR_THE_NOBLE_ATREIDES     14 /* "The noble Atreides." */
#define INTRO_STR_THE_INSIDIOUS_ORDOS    15 /* "The insidious Ordos." */
#define INTRO_STR_AND_THE_EVIL           16 /* "And the evil Harkonnen." */
#define INTRO_STR_ONLY_ONE_HOUSE_WILL    17
    /* "Only one House will prevail." */
#define INTRO_STR_YOUR_BATTLE_FOR_DUNE   18 /* "Your battle for Dune begins" */
#define INTRO_STR_NOW                    19 /* " NOW" */
#define INTRO_STR_GREETINGS_EMPEROR      20 /* "Greetings, Emperor." */
#define INTRO_STR_WHAT_IS_THE_MEANING    21
    /* "What is the meaning|of this intrusion?" */
#define INTRO_STR_YOU_ARE_FORMALLY       22
    /* "You are formally charged with crimes|of treason against House
     * Atreides" */
#define INTRO_STR_THE_HOUSE_SHALL        23
    /* "The House shall determine|your guilt or innocence." */
#define INTRO_STR_UNTIL_THEN_YOU_SHALL   24
    /* "Until then, you shall no|longer reign as Emperor." */
#define INTRO_STR_YOU_ARE_INDEED_NOT     25
    /* "You are, indeed, not entirely|true to your word, Emperor." */
#define INTRO_STR_YOU_HAVE_LIED_TO_US    26 /* "You have lied to us." */
#define INTRO_STR_WHAT_LIES_WHAT_ARE     27
    /* "What lies? What are|you talking about?" */
#define INTRO_STR_YOUR_LIES_OF_LOYALTY   28
    /* "Your lies of loyalty!|Your deceit!" */
#define INTRO_STR_A_CRIME_FOR_WHICH_YOU  29
    /* "A crime for which you will|indeed pay dearly..." */
#define INTRO_STR_WITH_YOUR_LIFE         30 /* "...with your life!" */
#define INTRO_STR_NO_NO_NOOO             31 /* "NO! NO! NOOO!" */
#define INTRO_STR_YOU_ARE_AWARE_EMPEROR  32
    /* "You are aware, Emperor, that we|have grown weary of your games." */
#define INTRO_STR_WHAT_GAMES_WHAT_ARE    33
    /* "What games? What are|you talking about?" */
#define INTRO_STR_I_AM_REFERRING_TO      34
    /* "I am referring to|your game of chess." */
#define INTRO_STR_WE_WERE_YOUR_PAWNS     35
    /* "We were your pawns and|Dune was your board." */
#define INTRO_STR_WE_HAVE_DECIDED_TO     36
    /* "We have decided to take matters|into our own hands." */
#define INTRO_STR_YOU_ARE_TO_BE_OUR      37
    /* "You are to be our pawn,|in our game." */

/* HINT_: the hints, the strings of the file MESSAGE (hint_show of
 * gui.c; the hint_text member of the type rows). 0 is no hint; string
 * 29 is empty. */
#define HINT_YOU_MUST_BUILD_A_WINDTRAP    1
    /* "You must build a Windtrap to provide power to your base. Without
     * power, your structures will decay." */
#define HINT_CONCRETE                     2
    /* "Concrete: Use concrete to make a sturdy foundation for your
     * structures." */
#define HINT_PALACE                       3
    /* "Palace: This is your Palace." */
#define HINT_LIGHT_FACTORY                4
    /* "Light Factory: The Light Factory produces light attack vehicles." */
#define HINT_HEAVY_FACTORY                5
    /* "Heavy Factory: The Heavy Factory produces tracked vehicles." */
#define HINT_HI_TECH_FACTORY              6
    /* "Hi-Tech Factory: The Hi-Tech Factory produces flying vehicles." */
#define HINT_HOUSE_IX                     7
    /* "House IX: The IX Research Facility advances your House's
     * technology." */
#define HINT_WOR                          8
    /* "WOR: Wor is used to train your Heavy infantry." */
#define HINT_CONSTRUCTION_FACILITY        9
    /* "Construction Facility: All structures are built by the construction
     * facility." */
#define HINT_WINDTRAP                    10
    /* "Windtrap: The windtrap supplies power to your base. Without power
     * your structures will decay." */
#define HINT_BARRACKS                    11
    /* "Barracks: The Barracks is used to train your Light infantry." */
#define HINT_STARTPORT                   12
    /* "Startport: The Starport is used to order and receive shipments from
     * C.H.O.A.M." */
#define HINT_SPICE_REFINERY              13
    /* "Spice Refinery: The Refinery converts spice into credits." */
#define HINT_REPAIR_FACILITY             14
    /* "Repair Facility: The Repair Facility is used to repair your
     * vehicles." */
#define HINT_WALL                        15
    /* "Wall: The wall is used for passive defense." */
#define HINT_GUN_TURRET                  16
    /* "Gun Turret: The cannon turret is used for short range active
     * defense." */
#define HINT_ROCKET_TURRET               17
    /* "Rocket Turret: The rocket/cannon turret is used for both short and
     * medium range active defense." */
#define HINT_SPICE_SILO                  18
    /* "Spice Silo: The Spice silo is used to store refined spice." */
#define HINT_OUTPOST                     19
    /* "Outpost: The Outpost provides radar and aids control of distant
     * vehicles." */
#define HINT_THERE_ISNT_ENOUGH_OPEN      20
    /* "There isn't enough open concrete to place this structure. You may
     * proceed, but without enough concrete the building will need repairs." */
#define HINT_SAND                        21
    /* "Sand: This is sand terrain. Plenty of this stuff on Arrakis, to be
     * sure." */
#define HINT_SAND_DUNES                  22
    /* "Sand Dunes: These are an ubiquitous feature of Arrakian landscape." */
#define HINT_ROCK                        23
    /* "Rock: This is rock terrain. This valuable terrain is the only place
     * structures can be built." */
#define HINT_MOUNTAIN                    24
    /* "Mountain: Mountains on Arrakis are rare (and an inconvenience)." */
#define HINT_SPICE_FIELD                 25
    /* "Spice Field: This is the Spice, Melange. It is the most precious
     * substance in the universe." */
#define HINT_STRUCTURES_MUST_BE_PLACED   26
    /* "Structures must be placed on clear rock or concrete and adjacent to
     * another friendly structure." */
#define HINT_SEARCH_FOR_SPICE_FIELDS_TO  27
    /* "Search for spice fields to harvest." */
#define HINT_WARNING_SANDWORMS           28
    /* "Warning: Sandworms (Shai-Hulud) roam Dune devouring anything on the
     * sand." */

#endif
