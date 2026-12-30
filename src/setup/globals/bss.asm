; The uninitialized variables of the program, DS:1A7C to 1D8C, behind those of
; the initialized data (the other files of this directory). The files that use
; them declare them in their headers.
;
; A name setup_bss_unknown_ and an address is a place that no instruction
; names. Most of them are the rest of an array whose first bytes are named:
; the program reaches it through those. The comments say so where the same
; array is known from DUNE2.EXE (src/dune2/engine/memory/engdata.c,
; engine/text/window.c).
APP_REGS struc
 reg_ax dw ?
 reg_bx dw ?
 reg_cx dw ?
 reg_dx dw ?
 reg_si dw ?
 reg_di dw ?
 reg_cflag dw ?
 reg_flags dw ?
APP_REGS ends
APP_POOL struc
 pool_handle dw ?
 pool_base dd ?
 pool_size dd ?
 pool_free_head dd ?
APP_POOL ends
APP_MOVE struc
 move_size dd ?
 move_source_handle dw ?
 move_source dd ?
 move_destination_handle dw ?
 move_destination dd ?
APP_MOVE ends
_BSS segment word public 'BSS'
public _setup_application_bss_start, _setup_application_bss_end
_setup_application_bss_start label byte
; DS:1A7C, 16 bytes
public _setup_termination_registers
_setup_termination_registers label byte
APP_REGS <>
; DS:1A8C, 4 bytes
public _setup_ui_resource
_setup_ui_resource label dword
dd ?
; DS:1A90, 2 bytes
public _setup_device_index_digitized
_setup_device_index_digitized label word
dw ?
; DS:1A92, 2 bytes
public _setup_device_index_music
_setup_device_index_music label word
dw ?
; DS:1A94, 2 bytes
public _setup_device_index_effects
_setup_device_index_effects label word
dw ?
; DS:1A96, 5 bytes
public _setup_bss_unknown_1a96
_setup_bss_unknown_1a96 label byte
; not known
db 5 dup (?)
; DS:1A9B, 1 bytes
public _setup_file_preload_enabled
_setup_file_preload_enabled label byte
db ?
; DS:1A9C, 4 bytes
public _setup_bss_unknown_1a9c
_setup_bss_unknown_1a9c label dword
; not known
db 4 dup (?)
; DS:1AA0, 28 bytes
public _setup_pools
_setup_pools label APP_POOL
db 28 dup (?)
; DS:1ABC, 2 bytes
public _setup_pool_handle
_setup_pool_handle label word
dw ?
; DS:1ABE, 4 bytes
public _setup_pool_capacity
_setup_pool_capacity label dword
dd ?
; DS:1AC2, 4 bytes
public _setup_xms_handle_info
_setup_xms_handle_info label dword
dd ?
; DS:1AC6, 16 bytes
public _setup_pool_move, _setup_xms_move_descriptor
_setup_pool_move label byte
_setup_xms_move_descriptor label APP_MOVE
APP_MOVE <>
; DS:1AD6, 10 bytes
public _setup_ui_config
_setup_ui_config label byte
db 10 dup (?)
; DS:1AE0, 1 bytes
public _setup_device_text_attribute
_setup_device_text_attribute label byte
db ?
; DS:1AE1, 2 bytes
public _setup_questions_answer
_setup_questions_answer label word
db 2 dup (?)
; DS:1AE3, 79 bytes
public _setup_bss_unknown_1ae3
_setup_bss_unknown_1ae3 label byte
; rest of setup_questions_answer, 81 bytes in all
db 79 dup (?)
; DS:1B32, 16 bytes
public _setup_screen_box_registers
_setup_screen_box_registers label byte
APP_REGS <>
; DS:1B42, 16 bytes
public _setup_screen_cursor_registers
_setup_screen_cursor_registers label byte
APP_REGS <>
; DS:1B52, 4 bytes
public _setup_interpolation_error
_setup_interpolation_error label dword
dd ?
; DS:1B56, 4 bytes
public _setup_interpolation_delta
_setup_interpolation_delta label dword
dd ?
; DS:1B5A, 4 bytes
public _setup_interpolation_step
_setup_interpolation_step label dword
dd ?
; DS:1B5E, 2 bytes
public _setup_interpolation_maximum
_setup_interpolation_maximum label word
dw ?
; DS:1B60, 2 bytes
public _setup_interpolation_remaining
_setup_interpolation_remaining label word
dw ?
; DS:1B62, 2 bytes
public _setup_file_found_drive
_setup_file_found_drive label word
dw ?
; DS:1B64, 1 bytes
public _setup_file_activity
_setup_file_activity label byte
db ?
; DS:1B65, 1 bytes
public _setup_file_current_drive
_setup_file_current_drive label byte
db ?
; DS:1B66, 1 bytes
public _setup_file_highest_drive
_setup_file_highest_drive label byte
db ?
; DS:1B67, 3 bytes
public _setup_bss_unknown_1b67
_setup_bss_unknown_1b67 label byte
; not known; the last two are an int that nothing reads
db 3 dup (?)
; DS:1B6A, 80 bytes
public _setup_engine_overlay_path
_setup_engine_overlay_path label byte
db 80 dup (?)
; DS:1BBA, 27 bytes
public _setup_bss_unknown_1bba
_setup_bss_unknown_1bba label byte
; 15 bytes of setup_engine_overlay_path (95 in all), 10 not used here
; (DUNE.CFG in DUNE2.EXE) and the first of the flags below
db 27 dup (?)
; DS:1BD5, 30 bytes
public _setup_graphics_allocation_flags
_setup_graphics_allocation_flags label byte
dw 15 dup (?)
; DS:1BF3, 32 bytes
public _setup_bss_unknown_1bf3
_setup_bss_unknown_1bf3 label byte
; rest of the flags, one word for each of 32 pages
db 32 dup (?)
; DS:1C13, 2 bytes
public _setup_error_y, _setup_geometry_y
_setup_error_y label word
_setup_geometry_y label word
dw ?
; DS:1C15, 2 bytes
public _setup_error_x, _setup_geometry_x
_setup_error_x label word
_setup_geometry_x label word
dw ?
; DS:1C17, 2 bytes
public _setup_error_width, _setup_font_screen_width
_setup_error_width label word
_setup_font_screen_width label word
dw ?
; DS:1C19, 2 bytes
public _setup_error_height, _setup_font_screen_height
_setup_error_height label word
_setup_font_screen_height label word
dw ?
; DS:1C1B, 2 bytes
public _setup_error_reset_a, _setup_geometry_cursor_y
_setup_error_reset_a label word
_setup_geometry_cursor_y label word
dw ?
; DS:1C1D, 2 bytes
public _setup_error_reset_b, _setup_geometry_cursor_x
_setup_error_reset_b label word
_setup_geometry_cursor_x label word
dw ?
; DS:1C1F, 2 bytes
public _setup_retrace_status, _setup_tick_parameter
_setup_retrace_status label word
_setup_tick_parameter label word
dw ?
; DS:1C21, 1 bytes
public _setup_graphics_error_buffer, _setup_ui_text_buffer
_setup_graphics_error_buffer label byte
_setup_ui_text_buffer label byte
db ?
; DS:1C22, 80 bytes
public _setup_bss_unknown_1c22
_setup_bss_unknown_1c22 label byte
; rest of setup_ui_text_buffer, 81 bytes in all
db 80 dup (?)
; DS:1C72, 4 bytes
public _setup_graphics_palette
_setup_graphics_palette label dword
dd ?
; DS:1C76, 80 bytes
public _setup_engine_source_directory
_setup_engine_source_directory label byte
db 80 dup (?)
; DS:1CC6, 15 bytes
public _setup_bss_unknown_1cc6
_setup_bss_unknown_1cc6 label byte
; rest of setup_engine_source_directory, 95 bytes in all
db 15 dup (?)
; DS:1CD5, 2 bytes
public _setup_disk_error
_setup_disk_error label word
dw ?
; DS:1CD7, 4 bytes
public _setup_error_font, _setup_graphics_font
_setup_error_font label dword
_setup_graphics_font label dword
dd ?
; DS:1CDB, 4 bytes
public _setup_font_current
_setup_font_current label dword
dd ?
; DS:1CDF, 1 bytes
public _setup_bss_unknown_1cdf
_setup_bss_unknown_1cdf label byte
; not known, perhaps only the filling to an even address
db 1 dup (?)
; DS:1CE0, 14 bytes
public _setup_driver_derived_name
_setup_driver_derived_name label byte
db 14 dup (?)
; DS:1CEE, 14 bytes
public _setup_driver_derived_records
_setup_driver_derived_records label byte
db 14 dup (?)
; DS:1CFC, 2 bytes
public _setup_driver_callback_level3
_setup_driver_callback_level3 label word
dw ?
; DS:1CFE, 2 bytes
public _setup_driver_callback_level1
_setup_driver_callback_level1 label word
dw ?
; DS:1D00, 2 bytes
public _setup_error_drive
_setup_error_drive label word
dw ?
; DS:1D02, 4 bytes
public _setup_cleanup_vector
_setup_cleanup_vector label dword
dd ?
; DS:1D06, 16 bytes
public _setup_bios_mode_output
_setup_bios_mode_output label byte
APP_REGS <>
; DS:1D16, 16 bytes
public _setup_bios_mode_input
_setup_bios_mode_input label byte
APP_REGS <>
; DS:1D26, 1 bytes
public _setup_geometry_saved_second
_setup_geometry_saved_second label byte
db ?
; DS:1D27, 1 bytes
public _setup_geometry_current
_setup_geometry_current label byte
db ?
; DS:1D28, 1 bytes
public _setup_geometry_next
_setup_geometry_next label byte
db ?
; DS:1D29, 4 bytes
public _setup_geometry_insert
_setup_geometry_insert label dword
dd ?
; DS:1D2D, 4 bytes
public _setup_geometry_format
_setup_geometry_format label dword
dd ?
; DS:1D31, 2 bytes
public _setup_geometry_column
_setup_geometry_column label word
dw ?
; DS:1D33, 2 bytes
public _setup_geometry_buffer_width
_setup_geometry_buffer_width label word
dw ?
; DS:1D35, 2 bytes
public _setup_geometry_buffer_length
_setup_geometry_buffer_length label word
dw ?
; DS:1D37, 1 bytes
public _setup_geometry_buffer
_setup_geometry_buffer label byte
db ?
; DS:1D38, 84 bytes
public _setup_bss_unknown_1d38
_setup_bss_unknown_1d38 label byte
; rest of setup_geometry_buffer, 85 bytes in all
db 84 dup (?)
_setup_application_bss_end label byte
_BSS ends
DGROUP group _BSS
end
