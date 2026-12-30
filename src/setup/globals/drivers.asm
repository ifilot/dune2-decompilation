; The state of the sound drivers and the tables that name their files.
;
; DS:0A7A to 0D8F, part 5 of 7 of the initialized data of the program.
;
; Two records of the same form, setup_app_driver_state_a and _b, and one for
; digitized sound; then the table of the names per device,
; setup_driver_choices_b and _a, with the texts behind it. drivers/driver.c
; and include/driver.h describe the fields.
;
; How to read this file. The extrn lines name what the data may point to; most
; are not used here, the seven files share one list. Then come the names, each
; behind an org with its offset from DS:0A7A. A piece of data that two parts
; of the program know by different names has both at the same org. The bytes
; follow in the last part, again with an org for each piece, and the pointers
; behind them, because the original has its relocations in that order. The
; names with an address, setup_application_state_... and _text_..., are for
; pieces that are only reached through a pointer or not at all.
extrn _setup_error_io_failure:far
extrn _setup_application_retry_default:far
extrn _setup_geometry_wait:far
extrn _setup_font_current:byte
extrn _setup_memory_allocate:far
extrn _setup_memory_free:far
extrn _setup_mouse_callback_buffer_get:far
extrn _setup_mouse_callback_buffer_set:far
extrn _setup_display_combination:near
extrn _setup_display_ega:near
extrn _setup_display_cga:near
extrn _setup_display_mono:near
extrn _setup_devices_digitized:byte
extrn _setup_devices_music:byte
extrn _setup_devices_effects:byte
extrn _setup_device_label_012a:byte
extrn _setup_device_label_013e:byte
extrn _setup_device_label_014c:byte
extrn _setup_device_label_015e:byte
extrn _setup_device_label_0169:byte
extrn _setup_device_label_016a:byte
extrn _setup_device_label_017a:byte
extrn _setup_device_label_0188:byte
extrn _setup_device_label_019a:byte
extrn _setup_device_label_01a5:byte
extrn _setup_device_label_01b4:byte
extrn _setup_device_label_01c2:byte
extrn _setup_device_label_01c8:byte
extrn _setup_device_label_01d6:byte
extrn _setup_device_label_01e1:byte
extrn _setup_device_label_01e2:byte
extrn _setup_device_label_01f3:byte
extrn _setup_device_label_0201:byte
extrn _setup_device_label_0213:byte
extrn _setup_device_label_021e:byte
extrn _setup_device_label_022d:byte
extrn _setup_device_label_023b:byte
extrn _setup_device_label_0241:byte
extrn _setup_device_label_024f:byte
extrn _setup_device_label_025a:byte
extrn _setup_menu_read_name:byte
extrn _setup_menu_write_name:byte
extrn _setup_device_prefix_format:byte
extrn _setup_questions_marker:byte
extrn _setup_ui_filename_format:byte
extrn _setup_application_escape_key:byte
extrn _g_0282:byte
extrn _setup_engine_program_name:byte
extrn _arg_028a:byte
extrn _setup_application_pad_028d:byte
extrn _setup_pool_a20_enabled:byte
extrn _setup_xms_entry:byte
extrn _setup_pool_enabled:byte
extrn _setup_xms_umb_size:byte
extrn _setup_xms_umb_segment:byte
extrn _setup_pool_fatal_errors:byte
extrn _setup_pool_error:byte
extrn _setup_pool_error_message:byte
extrn _setup_application_text_029c:byte
extrn _setup_pool_error_format:byte
extrn _setup_application_text_02c4:byte
extrn _setup_error_windows:byte
extrn _setup_geometry_windows:byte
extrn _setup_file_empty_name:byte
extrn _setup_application_pad_0317:byte
extrn _setup_display_ega_table:byte
extrn _setup_display_combination_table:byte
extrn _setup_display_probe_table:byte
extrn _setup_application_state_033b:byte
extrn _setup_application_state_033e:byte
extrn _setup_application_state_0341:byte
extrn _setup_memory_low_water:byte
extrn _setup_memory_peak_used:byte
extrn _setup_memory_initial_capacity:byte
extrn _setup_memory_file_error:byte
extrn _setup_interpolation_initialize:byte
extrn _setup_numeric_digits:byte
extrn _setup_application_pad_0365:byte
extrn _setup_memory_heap_error:byte
extrn _setup_application_messages:byte
extrn _setup_file_preload_text:byte
extrn _setup_width_memory_message:byte
extrn _setup_width_alloc_message:byte
extrn _setup_cleanup_heap_error:byte
extrn _setup_graphics_driver_error:byte
extrn _setup_graphics_font_error:byte
extrn _setup_error_formats:byte
extrn _setup_application_state_0386:byte
extrn _setup_application_state_038a:byte
extrn _setup_application_state_038e:byte
extrn _setup_application_state_0392:byte
extrn _setup_application_state_0396:byte
extrn _setup_application_state_039a:byte
extrn _setup_application_state_039e:byte
extrn _setup_application_state_03a2:byte
extrn _setup_application_state_03a6:byte
extrn _setup_application_state_03aa:byte
extrn _setup_application_state_03ae:byte
extrn _setup_error_escape_text:byte
extrn _setup_application_state_03b6:byte
extrn _setup_application_state_03ba:byte
extrn _setup_application_state_03be:byte
extrn _setup_application_state_03c2:byte
extrn _setup_application_state_03c6:byte
extrn _setup_error_drive_format:byte
extrn _setup_error_open_failure_format:byte
extrn _setup_error_io_failure_format:byte
extrn _setup_engine_manager_error:byte
extrn _setup_engine_source_error:byte
extrn _setup_engine_memory_error:byte
extrn _setup_geometry_prompt:byte
extrn _setup_application_text_03e6:byte
extrn _setup_application_text_0416:byte
extrn _setup_application_text_044d:byte
extrn _setup_application_text_0488:byte
extrn _setup_application_text_04ba:byte
extrn _setup_application_text_04d0:byte
extrn _setup_application_text_0512:byte
extrn _setup_application_text_0541:byte
extrn _setup_application_text_0565:byte
extrn _setup_application_text_0580:byte
extrn _setup_application_text_059a:byte
extrn _setup_application_text_05af:byte
extrn _setup_application_text_05ce:byte
extrn _setup_application_text_05ec:byte
extrn _setup_application_text_060b:byte
extrn _setup_application_text_0629:byte
extrn _setup_application_text_0651:byte
extrn _setup_application_text_0675:byte
extrn _setup_application_text_06a3:byte
extrn _setup_application_text_06c4:byte
extrn _setup_application_text_06fb:byte
extrn _setup_application_text_071f:byte
extrn _setup_application_text_0755:byte
extrn _setup_application_text_0776:byte
extrn _setup_application_text_079c:byte
extrn _setup_application_text_07c5:byte
extrn _setup_application_text_07f4:byte
extrn _setup_application_text_080f:byte
extrn _setup_application_text_0831:byte
extrn _setup_application_text_085a:byte
extrn _setup_application_text_088d:byte
extrn _setup_application_more_text:byte
extrn _setup_application_text_08b3:byte
extrn _setup_file_search_drives:byte
extrn _setup_application_state_08bb:byte
extrn _setup_cleanup_hook:byte
extrn _setup_error_screen:byte
extrn _setup_width_base:byte
extrn _setup_geometry_y_spacing:byte
extrn _setup_font_width:byte
extrn _setup_font_height:byte
extrn _setup_width_table:byte
extrn _setup_palette_video_mode:byte
extrn _g_08cc:byte
extrn _setup_mouse_global_08ce:byte
extrn _setup_mouse_global_08d0:byte
extrn _setup_mouse_global_08d2:byte
extrn _setup_mouse_global_08d4:byte
extrn _setup_file_error_handler:byte
extrn _setup_application_state_08da:byte
extrn _setup_memory_retry:byte
extrn _g_08dc:byte
extrn _setup_memory_allocation_count:byte
extrn _setup_geometry_paging:byte
extrn _g_08e3:byte
extrn _setup_error_enabled:byte
extrn _setup_geometry_enabled:byte
extrn _setup_overlay_setting:byte
extrn _setup_application_text_08e7:byte
extrn _setup_resource_segments:byte
extrn _setup_application_text_08e9:byte
extrn _setup_application_state_08eb:byte
extrn _setup_application_state_08ed:byte
extrn _setup_application_state_08ef:byte
extrn _setup_application_state_08f1:byte
extrn _setup_application_state_08f3:byte
extrn _setup_application_state_08f5:byte
extrn _setup_application_state_08f7:byte
extrn _setup_application_state_08f9:byte
extrn _setup_application_state_08fb:byte
extrn _setup_application_state_08fd:byte
extrn _setup_application_state_08ff:byte
extrn _setup_application_state_0901:byte
extrn _setup_application_state_0903:byte
extrn _setup_application_state_0905:byte
extrn _setup_application_state_0907:byte
extrn _setup_application_state_0909:byte
extrn _setup_application_state_090b:byte
extrn _setup_application_state_090d:byte
extrn _setup_application_state_090f:byte
extrn _setup_application_state_0911:byte
extrn _setup_application_state_0913:byte
extrn _setup_application_state_0915:byte
extrn _setup_application_state_0917:byte
extrn _setup_application_state_0919:byte
extrn _setup_application_state_091b:byte
extrn _setup_application_state_091d:byte
extrn _setup_application_state_091f:byte
extrn _setup_application_state_0921:byte
extrn _setup_application_state_0923:byte
extrn _setup_application_state_0925:byte
extrn _setup_application_state_0927:byte
extrn _setup_resource_capacities:byte
extrn _setup_application_state_092d:byte
extrn _setup_application_state_0931:byte
extrn _g_0935:byte
extrn _setup_application_state_0939:byte
extrn _g_093d:byte
extrn _setup_application_state_0941:byte
extrn _g_0945:byte
extrn _setup_application_state_0949:byte
extrn _setup_application_state_094d:byte
extrn _setup_application_state_0951:byte
extrn _setup_application_state_0955:byte
extrn _setup_application_state_0959:byte
extrn _setup_application_state_095d:byte
extrn _setup_application_state_0961:byte
extrn _setup_application_state_0965:byte
extrn _setup_application_state_0969:byte
extrn _setup_application_state_096d:byte
extrn _setup_application_state_0971:byte
extrn _setup_application_state_0975:byte
extrn _setup_application_state_0979:byte
extrn _setup_application_state_097d:byte
extrn _setup_application_state_0981:byte
extrn _setup_application_state_0985:byte
extrn _setup_application_state_0989:byte
extrn _setup_application_state_098d:byte
extrn _setup_application_state_0991:byte
extrn _setup_application_state_0995:byte
extrn _setup_application_state_0999:byte
extrn _setup_application_state_099d:byte
extrn _setup_application_state_09a1:byte
extrn _setup_application_state_09a5:byte
extrn _setup_application_state_09a9:byte
extrn _setup_geometry_prompt_callback:byte
extrn _setup_geometry_background:byte
extrn _setup_geometry_foreground:byte
extrn _setup_error_window_index:byte
extrn _setup_geometry_window_index:byte
extrn _setup_font_rows:byte
extrn _setup_font_columns:byte
extrn _setup_font_pixels:byte
extrn _setup_application_pointer_09bb:byte
extrn _setup_application_word_09bf:byte
extrn _setup_application_word_09c1:byte
extrn _setup_application_pointer_09c3:byte
extrn _setup_application_pointer_09c7:byte
extrn _setup_application_state_09cb:byte
extrn _setup_ui_language_codes:byte
extrn _setup_driver_selected_b:byte
extrn _setup_driver_selected_a:byte
extrn _setup_driver_selected_sample:byte
extrn _setup_application_pad_09e7:byte
extrn _setup_graphics_colors2:byte
extrn _setup_graphics_colors4:byte
extrn _setup_graphics_driver_names:byte
extrn _setup_application_state_0a0c:byte
extrn _setup_application_state_0a10:byte
extrn _setup_application_state_0a14:byte
extrn _setup_application_state_0a18:byte
extrn _setup_application_state_0a1c:byte
extrn _setup_application_state_0a20:byte
extrn _setup_application_text_0a24:byte
extrn _setup_application_text_0a2c:byte
extrn _setup_application_text_0a34:byte
extrn _setup_application_text_0a3c:byte
extrn _setup_application_text_0a44:byte
extrn _setup_application_text_0a4c:byte
extrn _setup_application_text_0a54:byte
extrn _setup_graphics_capacity_error:byte
extrn _setup_application_text_0a5c:byte
extrn _setup_application_pad_0a79:byte
extrn _setup_application_state_0d90:byte
extrn _setup_application_state_0d94:byte
extrn _setup_error_backing:byte
extrn _setup_application_text_0d9c:byte
extrn _setup_application_text_0d9f:byte
extrn _setup_cleanup_file_flag:byte
extrn _setup_error_exit_flag:byte
extrn _setup_engine_vector_patch:byte
extrn _setup_engine_slash_init:byte
extrn _setup_application_text_0dac:byte
extrn _setup_engine_slash_handler:byte
extrn _setup_application_text_0dae:byte
extrn _setup_cleanup_original_mode:byte
extrn _setup_bios_mode_default:byte
extrn _setup_bios_mode_table:byte
extrn _setup_application_state_0dc4:byte
extrn _setup_geometry_lines:byte
extrn _setup_geometry_wrapped:byte
extrn _setup_geometry_prompt_length:byte
extrn _setup_geometry_prompt_a:byte
extrn _setup_geometry_prompt_b:byte
extrn _setup_geometry_default_prompt:byte
extrn _setup_geometry_decimal_format:byte
extrn _setup_application_pad_0dd9:byte
extrn _setup_text_first:byte
extrn _setup_text_second:byte
extrn _setup_sprite_scratch:byte
extrn _setup_sprite_scratch_segment:byte
extrn _setup_sprite_scratch_capacity:byte
extrn _setup_raster_lookup_a:byte
extrn _setup_raster_lookup_b:byte
extrn _setup_graphics_driver_state:byte
extrn _setup_app_graphics_linkage:byte
extrn _setup_application_state_0e78:byte
extrn _setup_application_state_0e7c:byte
extrn _setup_app_graphics_allocate:byte
extrn _setup_app_graphics_release:byte
extrn _setup_app_mouse_buffer_get:byte
extrn _setup_app_mouse_buffer_set:byte
extrn _setup_application_state_0e90:byte
extrn _setup_application_state_0e94:byte
extrn _setup_cursor_restore:byte
extrn _setup_error_restore:byte
extrn _setup_application_state_0e9c:byte
extrn _setup_application_state_0ea0:byte
extrn _setup_application_state_0ea4:byte
extrn _setup_blit_callback:byte
extrn _setup_graphics_driver_initialize:byte
extrn _setup_application_state_0eb0:byte
extrn _setup_application_state_0eb4:byte
extrn _setup_font_glyph_callback:byte
extrn _setup_application_state_0eb8:byte
extrn _setup_font_callback:byte
extrn _setup_border_line:byte
extrn _setup_application_state_0ec4:byte
extrn _setup_application_state_0ec8:byte
extrn _setup_application_state_0ecc:byte
extrn _setup_application_state_0ed0:byte
extrn _setup_geometry_fill:byte
extrn _setup_application_state_0ed8:byte
extrn _setup_application_state_0edc:byte
extrn _setup_application_state_0ee0:byte
extrn _setup_application_state_0ee4:byte
extrn _setup_application_state_0ee8:byte
extrn _setup_application_state_0eec:byte
extrn _setup_application_state_0ef0:byte
extrn _setup_application_state_0ef4:byte
extrn _setup_application_state_0ef8:byte
extrn _setup_application_state_0efc:byte
extrn _setup_application_state_0f00:byte
extrn _setup_application_state_0f04:byte
extrn _setup_application_state_0f08:byte
extrn _setup_application_state_0f0c:byte
extrn _setup_cursor_commit:byte
extrn _setup_mouse_page_callback:byte
extrn _setup_application_state_0f14:byte
extrn _setup_application_state_0f18:byte
extrn _setup_application_state_0f1c:byte
extrn _setup_cursor_select:byte
extrn _setup_mouse_position_callback:byte
extrn _setup_application_state_0f24:byte
extrn _setup_application_state_0f28:byte
extrn _setup_cursor_save:byte
extrn _setup_error_save:byte
extrn _setup_application_state_0f30:byte
extrn _setup_application_state_0f34:byte
extrn _setup_application_state_0f38:byte
extrn _setup_palette_callback16:byte
extrn _setup_application_state_0f40:byte
extrn _setup_application_state_0f44:byte
extrn _setup_application_state_0f48:byte
extrn _setup_application_state_0f4c:byte
extrn _setup_error_backing_size:byte
extrn _setup_application_state_0f54:byte
extrn _setup_sprite_scan_offsets:byte
extrn _setup_input_debug_a:byte
extrn _setup_driver_enabled_a:byte
extrn _setup_input_debug_b:byte
extrn _setup_driver_enabled_b:byte
extrn _setup_input_flags:byte
extrn _setup_recording_mode:byte
extrn _setup_recording_file:byte
extrn _setup_recording_command:byte
extrn _setup_recording_parameter:byte
extrn _setup_recording_x:byte
extrn _setup_recording_y:byte
extrn _setup_recording_pending:byte
extrn _setup_application_state_0f6f:byte
extrn _setup_sprite_encoded_size:byte
extrn _setup_console_border_characters:byte
extrn _setup_console_border_steps:byte
extrn _setup_application_pad_0fad:byte
extrn _setup_cursor_lock:byte
extrn _setup_input_mouse_hidden:byte
extrn _setup_recording_input_x:byte
extrn _setup_recording_input_y:byte
extrn _setup_input_click_x:byte
extrn _setup_application_state_0fb4:byte
extrn _setup_input_click_y:byte
extrn _setup_application_state_0fb6:byte
extrn _setup_mouse_scale_mode:byte
extrn _setup_mouse_x_doubled:byte
extrn _setup_cursor_hide_count:byte
extrn _setup_mouse_hide_depth:byte
extrn _setup_mouse_left:byte
extrn _setup_application_state_0fbc:byte
extrn _setup_mouse_right:byte
extrn _setup_mouse_x_max:byte
extrn _setup_mouse_top:byte
extrn _setup_application_state_0fc0:byte
extrn _setup_mouse_bottom:byte
extrn _setup_mouse_y_max:byte
extrn _setup_cursor_height:byte
extrn _setup_cursor_width:byte
extrn _setup_cursor_hot_x:byte
extrn _setup_cursor_hot_y:byte
extrn _setup_mouse_drawn_x:byte
extrn _setup_mouse_last_x:byte
extrn _setup_mouse_drawn_y:byte
extrn _setup_mouse_last_y:byte
extrn _setup_cursor_update_flags:byte
extrn _setup_mouse_region_flags:byte
extrn _setup_cursor_update_left:byte
extrn _setup_mouse_region_left:byte
extrn _setup_cursor_update_top:byte
extrn _setup_mouse_region_top:byte
extrn _setup_cursor_update_right:byte
extrn _setup_mouse_region_right:byte
extrn _setup_cursor_update_bottom:byte
extrn _setup_mouse_region_bottom:byte
extrn _setup_cursor_save_buffer:byte
extrn _setup_cursor_sprite:byte
extrn _setup_cursor_page:byte
extrn _setup_mouse_callback_buffer:byte
extrn _setup_mouse_callback_buffer_segment:byte
extrn _setup_overlay_input_flag:byte
extrn _setup_overlay_loaded_flag:byte
extrn _setup_mouse_lock:byte
extrn _setup_recording_input_flag:byte
extrn _setup_cursor_saved_x:byte
extrn _setup_cursor_saved_y:byte
extrn _setup_cursor_saved_width:byte
extrn _setup_cursor_saved_height:byte
extrn _setup_palette_current:byte
extrn _setup_app_palette_tail_words:byte
extrn _setup_recording_seed_b:byte
extrn _setup_recording_seed_a:byte
extrn _setup_clock_short_ticks:byte
extrn _setup_recording_reset:byte
extrn _setup_palette_ticks:byte
extrn _setup_clock_phase_a:byte
extrn _setup_application_timer_word_15fc:byte
extrn _setup_application_timer_word_15fe:byte
extrn _setup_clock_phase_b:byte
extrn _setup_application_timer_long_1600:byte
extrn _setup_timer_countdown:byte
extrn _setup_clock_flags:byte
extrn _setup_application_timer_word_1608:byte
_DATA segment byte public 'DATA'
_DATA ends
DGROUP group _DATA
_DATA segment byte public 'DATA'
org 0
public _setup_driver_handle_a
_setup_driver_handle_a label byte
org 0
public _setup_app_driver_state_a
_setup_app_driver_state_a label byte
org 2
public _setup_driver_name_a
_setup_driver_name_a label byte
org 14
public _setup_driver_entry_a
_setup_driver_entry_a label byte
org 18
public _setup_driver_auxiliary_a
_setup_driver_auxiliary_a label byte
org 22
public _setup_driver_bank
_setup_driver_bank label byte
org 26
public _setup_driver_bank_name_a
_setup_driver_bank_name_a label byte
org 30
public _setup_driver_bank_owner_a
_setup_driver_bank_owner_a label byte
org 34
public _setup_driver_bank_flags_a
_setup_driver_bank_flags_a label byte
org 36
public _setup_driver_timer_a
_setup_driver_timer_a label byte
org 38
public _setup_driver_choice_flags_a
_setup_driver_choice_flags_a label byte
org 40
public _setup_driver_slot_index
_setup_driver_slot_index label byte
org 42
public _setup_driver_slots
_setup_driver_slots label byte
org 66
public _setup_driver_handle_b
_setup_driver_handle_b label byte
org 66
public _setup_app_driver_state_b
_setup_app_driver_state_b label byte
org 68
public _setup_driver_name_b
_setup_driver_name_b label byte
org 72
public _setup_driver_tag_b
_setup_driver_tag_b label byte
org 80
public _setup_driver_entry_b
_setup_driver_entry_b label byte
org 84
public _setup_driver_auxiliary_b
_setup_driver_auxiliary_b label byte
org 88
public _setup_driver_bank_b
_setup_driver_bank_b label byte
org 92
public _setup_driver_bank_name_b
_setup_driver_bank_name_b label byte
org 96
public _setup_driver_bank_owner_b
_setup_driver_bank_owner_b label byte
org 100
public _setup_driver_bank_flags_b
_setup_driver_bank_flags_b label byte
org 102
public _setup_driver_timer_b
_setup_driver_timer_b label byte
org 104
public _setup_driver_choice_flags_b
_setup_driver_choice_flags_b label byte
org 106
public _setup_driver_sequence_b
_setup_driver_sequence_b label byte
org 108
public _setup_driver_sequence_buffer_b
_setup_driver_sequence_buffer_b label byte
org 112
public _setup_driver_secondary_sequence
_setup_driver_secondary_sequence label byte
org 114
public _setup_driver_sample_handle
_setup_driver_sample_handle label byte
org 116
public _setup_application_state_0aee
_setup_application_state_0aee label byte
org 118
public _setup_application_state_0af0
_setup_application_state_0af0 label byte
org 120
public _setup_application_state_0af2
_setup_application_state_0af2 label byte
org 122
public _setup_application_state_0af4
_setup_application_state_0af4 label byte
org 124
public _setup_application_state_0af6
_setup_application_state_0af6 label byte
org 126
public _setup_application_state_0af8
_setup_application_state_0af8 label byte
org 128
public _setup_application_state_0afa
_setup_application_state_0afa label byte
org 130
public _setup_application_state_0afc
_setup_application_state_0afc label byte
org 132
public _setup_application_state_0afe
_setup_application_state_0afe label byte
org 134
public _setup_application_state_0b00
_setup_application_state_0b00 label byte
org 136
public _setup_driver_sample_buffer
_setup_driver_sample_buffer label byte
org 140
public _setup_application_state_0b06
_setup_application_state_0b06 label byte
org 142
public _setup_application_state_0b08
_setup_application_state_0b08 label byte
org 144
public _setup_application_state_0b0a
_setup_application_state_0b0a label byte
org 146
public _setup_application_state_0b0c
_setup_application_state_0b0c label byte
org 148
public _setup_driver_sample_owned
_setup_driver_sample_owned label byte
org 150
public _setup_application_state_0b10
_setup_application_state_0b10 label byte
org 152
public _setup_driver_priority
_setup_driver_priority label byte
org 154
public _setup_driver_timer
_setup_driver_timer label byte
org 156
public _setup_driver_record_default
_setup_driver_record_default label byte
org 158
public _setup_application_state_0b18
_setup_application_state_0b18 label byte
org 160
public _setup_application_state_0b1a
_setup_application_state_0b1a label byte
org 162
public _setup_driver_record_all
_setup_driver_record_all label byte
org 164
public _setup_application_state_0b1e
_setup_application_state_0b1e label byte
org 166
public _setup_application_state_0b20
_setup_application_state_0b20 label byte
org 168
public _setup_driver_sample_names
_setup_driver_sample_names label byte
org 170
public _setup_application_state_0b24
_setup_application_state_0b24 label byte
org 172
public _setup_application_state_0b26
_setup_application_state_0b26 label byte
org 176
public _setup_application_state_0b2a
_setup_application_state_0b2a label byte
org 180
public _setup_application_state_0b2e
_setup_application_state_0b2e label byte
org 184
public _setup_application_state_0b32
_setup_application_state_0b32 label byte
org 188
public _setup_application_state_0b36
_setup_application_state_0b36 label byte
org 192
public _setup_application_state_0b3a
_setup_application_state_0b3a label byte
org 196
public _setup_driver_choices_b
_setup_driver_choices_b label byte
org 200
public _setup_application_state_0b42
_setup_application_state_0b42 label byte
org 204
public _setup_application_state_0b46
_setup_application_state_0b46 label byte
org 206
public _setup_application_state_0b48
_setup_application_state_0b48 label byte
org 208
public _setup_application_state_0b4a
_setup_application_state_0b4a label byte
org 212
public _setup_application_state_0b4e
_setup_application_state_0b4e label byte
org 216
public _setup_application_state_0b52
_setup_application_state_0b52 label byte
org 218
public _setup_application_state_0b54
_setup_application_state_0b54 label byte
org 220
public _setup_application_state_0b56
_setup_application_state_0b56 label byte
org 224
public _setup_application_state_0b5a
_setup_application_state_0b5a label byte
org 228
public _setup_application_state_0b5e
_setup_application_state_0b5e label byte
org 230
public _setup_application_state_0b60
_setup_application_state_0b60 label byte
org 232
public _setup_application_state_0b62
_setup_application_state_0b62 label byte
org 236
public _setup_application_state_0b66
_setup_application_state_0b66 label byte
org 240
public _setup_application_state_0b6a
_setup_application_state_0b6a label byte
org 242
public _setup_application_state_0b6c
_setup_application_state_0b6c label byte
org 244
public _setup_application_state_0b6e
_setup_application_state_0b6e label byte
org 248
public _setup_application_state_0b72
_setup_application_state_0b72 label byte
org 252
public _setup_application_state_0b76
_setup_application_state_0b76 label byte
org 254
public _setup_application_state_0b78
_setup_application_state_0b78 label byte
org 256
public _setup_application_state_0b7a
_setup_application_state_0b7a label byte
org 260
public _setup_application_state_0b7e
_setup_application_state_0b7e label byte
org 264
public _setup_application_state_0b82
_setup_application_state_0b82 label byte
org 266
public _setup_application_state_0b84
_setup_application_state_0b84 label byte
org 268
public _setup_application_state_0b86
_setup_application_state_0b86 label byte
org 272
public _setup_application_state_0b8a
_setup_application_state_0b8a label byte
org 276
public _setup_application_state_0b8e
_setup_application_state_0b8e label byte
org 278
public _setup_application_state_0b90
_setup_application_state_0b90 label byte
org 280
public _setup_application_state_0b92
_setup_application_state_0b92 label byte
org 284
public _setup_application_state_0b96
_setup_application_state_0b96 label byte
org 288
public _setup_application_state_0b9a
_setup_application_state_0b9a label byte
org 290
public _setup_application_state_0b9c
_setup_application_state_0b9c label byte
org 292
public _setup_application_state_0b9e
_setup_application_state_0b9e label byte
org 296
public _setup_application_state_0ba2
_setup_application_state_0ba2 label byte
org 300
public _setup_application_state_0ba6
_setup_application_state_0ba6 label byte
org 302
public _setup_application_state_0ba8
_setup_application_state_0ba8 label byte
org 304
public _setup_application_state_0baa
_setup_application_state_0baa label byte
org 308
public _setup_application_state_0bae
_setup_application_state_0bae label byte
org 312
public _setup_application_state_0bb2
_setup_application_state_0bb2 label byte
org 314
public _setup_application_state_0bb4
_setup_application_state_0bb4 label byte
org 316
public _setup_application_state_0bb6
_setup_application_state_0bb6 label byte
org 320
public _setup_application_state_0bba
_setup_application_state_0bba label byte
org 324
public _setup_application_state_0bbe
_setup_application_state_0bbe label byte
org 326
public _setup_application_state_0bc0
_setup_application_state_0bc0 label byte
org 328
public _setup_application_state_0bc2
_setup_application_state_0bc2 label byte
org 332
public _setup_application_state_0bc6
_setup_application_state_0bc6 label byte
org 336
public _setup_application_state_0bca
_setup_application_state_0bca label byte
org 338
public _setup_application_state_0bcc
_setup_application_state_0bcc label byte
org 340
public _setup_application_state_0bce
_setup_application_state_0bce label byte
org 344
public _setup_application_state_0bd2
_setup_application_state_0bd2 label byte
org 348
public _setup_application_state_0bd6
_setup_application_state_0bd6 label byte
org 350
public _setup_application_state_0bd8
_setup_application_state_0bd8 label byte
org 352
public _setup_application_state_0bda
_setup_application_state_0bda label byte
org 356
public _setup_application_state_0bde
_setup_application_state_0bde label byte
org 360
public _setup_application_state_0be2
_setup_application_state_0be2 label byte
org 362
public _setup_application_state_0be4
_setup_application_state_0be4 label byte
org 364
public _setup_driver_choices_a
_setup_driver_choices_a label byte
org 368
public _setup_application_state_0bea
_setup_application_state_0bea label byte
org 372
public _setup_application_state_0bee
_setup_application_state_0bee label byte
org 374
public _setup_application_state_0bf0
_setup_application_state_0bf0 label byte
org 376
public _setup_application_state_0bf2
_setup_application_state_0bf2 label byte
org 380
public _setup_application_state_0bf6
_setup_application_state_0bf6 label byte
org 384
public _setup_application_state_0bfa
_setup_application_state_0bfa label byte
org 386
public _setup_application_state_0bfc
_setup_application_state_0bfc label byte
org 388
public _setup_application_state_0bfe
_setup_application_state_0bfe label byte
org 392
public _setup_application_state_0c02
_setup_application_state_0c02 label byte
org 396
public _setup_application_state_0c06
_setup_application_state_0c06 label byte
org 398
public _setup_application_state_0c08
_setup_application_state_0c08 label byte
org 400
public _setup_application_state_0c0a
_setup_application_state_0c0a label byte
org 404
public _setup_application_state_0c0e
_setup_application_state_0c0e label byte
org 408
public _setup_application_state_0c12
_setup_application_state_0c12 label byte
org 410
public _setup_application_state_0c14
_setup_application_state_0c14 label byte
org 412
public _setup_application_state_0c16
_setup_application_state_0c16 label byte
org 416
public _setup_application_state_0c1a
_setup_application_state_0c1a label byte
org 420
public _setup_application_state_0c1e
_setup_application_state_0c1e label byte
org 422
public _setup_application_state_0c20
_setup_application_state_0c20 label byte
org 424
public _setup_application_state_0c22
_setup_application_state_0c22 label byte
org 428
public _setup_application_state_0c26
_setup_application_state_0c26 label byte
org 432
public _setup_application_state_0c2a
_setup_application_state_0c2a label byte
org 434
public _setup_application_state_0c2c
_setup_application_state_0c2c label byte
org 436
public _setup_application_state_0c2e
_setup_application_state_0c2e label byte
org 440
public _setup_application_state_0c32
_setup_application_state_0c32 label byte
org 444
public _setup_application_state_0c36
_setup_application_state_0c36 label byte
org 446
public _setup_application_state_0c38
_setup_application_state_0c38 label byte
org 448
public _setup_application_state_0c3a
_setup_application_state_0c3a label byte
org 452
public _setup_application_state_0c3e
_setup_application_state_0c3e label byte
org 456
public _setup_application_state_0c42
_setup_application_state_0c42 label byte
org 458
public _setup_application_state_0c44
_setup_application_state_0c44 label byte
org 460
public _setup_application_state_0c46
_setup_application_state_0c46 label byte
org 464
public _setup_application_state_0c4a
_setup_application_state_0c4a label byte
org 468
public _setup_application_state_0c4e
_setup_application_state_0c4e label byte
org 470
public _setup_application_state_0c50
_setup_application_state_0c50 label byte
org 472
public _setup_application_state_0c52
_setup_application_state_0c52 label byte
org 476
public _setup_application_state_0c56
_setup_application_state_0c56 label byte
org 480
public _setup_application_state_0c5a
_setup_application_state_0c5a label byte
org 482
public _setup_application_state_0c5c
_setup_application_state_0c5c label byte
org 484
public _setup_application_state_0c5e
_setup_application_state_0c5e label byte
org 488
public _setup_application_state_0c62
_setup_application_state_0c62 label byte
org 492
public _setup_application_state_0c66
_setup_application_state_0c66 label byte
org 494
public _setup_application_state_0c68
_setup_application_state_0c68 label byte
org 496
public _setup_application_state_0c6a
_setup_application_state_0c6a label byte
org 500
public _setup_application_state_0c6e
_setup_application_state_0c6e label byte
org 504
public _setup_application_state_0c72
_setup_application_state_0c72 label byte
org 506
public _setup_application_state_0c74
_setup_application_state_0c74 label byte
org 508
public _setup_application_state_0c76
_setup_application_state_0c76 label byte
org 512
public _setup_application_state_0c7a
_setup_application_state_0c7a label byte
org 516
public _setup_application_state_0c7e
_setup_application_state_0c7e label byte
org 518
public _setup_application_state_0c80
_setup_application_state_0c80 label byte
org 520
public _setup_application_state_0c82
_setup_application_state_0c82 label byte
org 524
public _setup_application_state_0c86
_setup_application_state_0c86 label byte
org 528
public _setup_application_state_0c8a
_setup_application_state_0c8a label byte
org 530
public _setup_application_state_0c8c
_setup_application_state_0c8c label byte
org 532
public _setup_driver_callback_sequence
_setup_driver_callback_sequence label byte
org 534
public _setup_driver_size_format
_setup_driver_size_format label byte
org 534
public _setup_application_text_0c90
_setup_application_text_0c90 label byte
org 551
public _setup_driver_extension
_setup_driver_extension label byte
org 551
public _setup_application_text_0ca1
_setup_application_text_0ca1 label byte
org 556
public _setup_driver_filename_sbdig
_setup_driver_filename_sbdig label byte
org 556
public _setup_application_text_0ca6
_setup_application_text_0ca6 label byte
org 566
public _setup_driver_filename_sbpdig
_setup_driver_filename_sbpdig label byte
org 566
public _setup_application_text_0cb0
_setup_application_text_0cb0 label byte
org 577
public _setup_application_text_0cbb
_setup_application_text_0cbb label byte
org 588
public _setup_application_text_0cc6
_setup_application_text_0cc6 label byte
org 599
public _setup_application_text_0cd1
_setup_application_text_0cd1 label byte
org 610
public _setup_application_text_0cdc
_setup_application_text_0cdc label byte
org 620
public _setup_driver_filename_alfx
_setup_driver_filename_alfx label byte
org 620
public _setup_application_text_0ce6
_setup_application_text_0ce6 label byte
org 629
public _setup_driver_tag_adl
_setup_driver_tag_adl label byte
org 629
public _setup_application_text_0cef
_setup_application_text_0cef label byte
org 633
public _setup_application_text_0cf3
_setup_application_text_0cf3 label byte
org 645
public _setup_application_text_0cff
_setup_application_text_0cff label byte
org 649
public _setup_application_text_0d03
_setup_application_text_0d03 label byte
org 660
public _setup_application_text_0d0e
_setup_application_text_0d0e label byte
org 670
public _setup_application_text_0d18
_setup_application_text_0d18 label byte
org 674
public _setup_application_text_0d1c
_setup_application_text_0d1c label byte
org 686
public _setup_driver_tag_xmi
_setup_driver_tag_xmi label byte
org 686
public _setup_application_text_0d28
_setup_application_text_0d28 label byte
org 690
public _setup_application_text_0d2c
_setup_application_text_0d2c label byte
org 694
public _setup_application_text_0d30
_setup_application_text_0d30 label byte
org 704
public _setup_application_text_0d3a
_setup_application_text_0d3a label byte
org 715
public _setup_application_text_0d45
_setup_application_text_0d45 label byte
org 725
public _setup_application_text_0d4f
_setup_application_text_0d4f label byte
org 734
public _setup_application_text_0d58
_setup_application_text_0d58 label byte
org 745
public _setup_application_text_0d63
_setup_application_text_0d63 label byte
org 756
public _setup_driver_tag_snd
_setup_driver_tag_snd label byte
org 756
public _setup_application_text_0d6e
_setup_application_text_0d6e label byte
org 760
public _setup_driver_env_blaster
_setup_driver_env_blaster label byte
org 760
public _setup_application_text_0d72
_setup_application_text_0d72 label byte
org 768
public _setup_driver_dot
_setup_driver_dot label byte
org 768
public _setup_application_text_0d7a
_setup_application_text_0d7a label byte
org 770
public _setup_driver_xmi_suffix
_setup_driver_xmi_suffix label byte
org 770
public _setup_application_text_0d7c
_setup_application_text_0d7c label byte
org 775
public _setup_driver_default_prefix
_setup_driver_default_prefix label byte
org 775
public _setup_application_text_0d81
_setup_application_text_0d81 label byte
org 784
public _setup_driver_alfx_prefix
_setup_driver_alfx_prefix label byte
org 784
public _setup_application_text_0d8a
_setup_application_text_0d8a label byte
org 789
public _setup_application_pad_0d8f
_setup_application_pad_0d8f label byte
org 0
    dw 65535
org 2
    dw 0,0,0,0,0,0
org 14
    dw 0,0
org 18
    dw 0,0
org 22
    dw 0,0
org 26
    dw 0,0
org 30
    dw 0,0
org 34
    dw 0
org 36
    dw 65535
org 38
    dw 0
org 40
    dw 0
org 42
    dw 65535,0,0,65535,0,0,65535,0,0,65535,0,0
org 66
    dw 65535
org 68
    dw 0,0
org 72
    dw 0,0,0,0
org 80
    dw 0,0
org 84
    dw 0,0
org 88
    dw 0,0
org 92
    dw 0,0
org 96
    dw 0,0
org 100
    dw 0
org 102
    dw 65535
org 104
    dw 0
org 106
    dw 65535
org 108
    dd 0
org 112
    dw 65535
org 114
    dw 65535
org 116
    dw 0
org 118
    dw 0
org 120
    dw 0
org 122
    dw 0
org 124
    dw 0
org 126
    dw 0
org 128
    dw 0
org 130
    dw 0
org 132
    dw 0
org 134
    dw 0
org 136
    dd 0
org 140
    dw 0
org 142
    dw 0
org 144
    dw 0
org 146
    dw 0
org 148
    dw 0
org 150
    dw 65535
org 152
    dw 65535
org 154
    dw 65535
org 156
    dw 0
org 158
    dw 0
org 160
    dw 0
org 162
    dw 0
org 164
    dw 0
org 166
    dw 0
org 168
    dw 0
org 170
    dw 0
org 196
    dd 0
org 200
    dd 0
org 204
    dw 0
org 206
    dw 0
org 216
    dw 72
org 218
    dw 0
org 228
    dw 292
org 230
    dw 0
org 240
    dw 292
org 242
    dw 1
org 252
    dw 0
org 254
    dw 0
org 264
    dw 0
org 266
    dw 0
org 276
    dw 0
org 278
    dw 0
org 288
    dw 0
org 290
    dw 0
org 300
    dw 0
org 302
    dw 0
org 312
    dw 0
org 314
    dw 0
org 324
    dw 0
org 326
    dw 0
org 336
    dw 0
org 338
    dw 0
org 348
    dw 0
org 350
    dw 0
org 360
    dw 0
org 362
    dw 0
org 364
    dd 0
org 368
    dd 0
org 372
    dw 0
org 374
    dw 0
org 384
    dw 72
org 386
    dw 0
org 396
    dw 292
org 398
    dw 0
org 408
    dw 292
org 410
    dw 1
org 420
    dw 0
org 422
    dw 0
org 432
    dw 0
org 434
    dw 0
org 444
    dw 0
org 446
    dw 0
org 456
    dw 0
org 458
    dw 0
org 468
    dw 0
org 470
    dw 0
org 480
    dw 0
org 482
    dw 0
org 492
    dw 0
org 494
    dw 0
org 504
    dw 0
org 506
    dw 0
org 516
    dw 0
org 518
    dw 0
org 528
    dw 0
org 530
    dw 0
org 532
    dw 65535
org 534
    db 'Sound1 for %08lx',0
org 551
    db '.COM',0
org 556
    db 'SBDIG.ADV',0
org 566
    db 'SBPDIG.ADV',0
org 577
    db 'PASDIG.ADV',0
org 588
    db 'ALGDIG.ADV',0
org 599
    db 'IBMBAK.COM',0
org 610
    db 'ADLIB.COM',0
org 620
    db 'ALFX.DRV',0
org 629
    db 'ADL',0
org 633
    db 'PCSOUND.DRV',0
org 645
    db 'PCS',0
org 649
    db 'PCSPKR.ADV',0
org 660
    db 'TANDY.ADV',0
org 670
    db 'TAN',0
org 674
    db 'MT32MPU.ADV',0
org 686
    db 'XMI',0
org 690
    db 'C55',0
org 694
    db 'ADLIB.ADV',0
org 704
    db 'ADLIBG.ADV',0
org 715
    db 'PASFM.ADV',0
org 725
    db 'SBFM.ADV',0
org 734
    db 'SBP1FM.ADV',0
org 745
    db 'SBP2FM.ADV',0
org 756
    db 'SND',0
org 760
    db 'BLASTER',0
org 768
    db '.',0
org 770
    db '.XMI',0
org 775
    db 'DEFAULT.',0
org 784
    db 'ALFX',0
org 789
    db 0 ; fills up to an even address
org 172
    dd DGROUP:_setup_driver_filename_sbdig
org 176
    dd DGROUP:_setup_driver_filename_sbpdig
org 180
    dd DGROUP:_setup_application_text_0cbb
org 184
    dd DGROUP:_setup_application_text_0cc6
org 188
    dd DGROUP:_setup_application_text_0cd1
org 192
    dd DGROUP:_setup_application_text_0cdc
org 208
    dd DGROUP:_setup_driver_filename_alfx
org 212
    dd DGROUP:_setup_driver_tag_adl
org 220
    dd DGROUP:_setup_application_text_0cf3
org 224
    dd DGROUP:_setup_application_text_0cff
org 232
    dd DGROUP:_setup_application_text_0cf3
org 236
    dd DGROUP:_setup_application_text_0cff
org 244
    dd DGROUP:_setup_application_text_0d03
org 248
    dd DGROUP:_setup_application_text_0cff
org 256
    dd DGROUP:_setup_application_text_0d0e
org 260
    dd DGROUP:_setup_application_text_0d18
org 268
    dd DGROUP:_setup_application_text_0d1c
org 272
    dd DGROUP:_setup_driver_tag_xmi
org 280
    dd DGROUP:_setup_application_text_0d1c
org 284
    dd DGROUP:_setup_application_text_0d2c
org 292
    dd DGROUP:_setup_application_text_0d30
org 296
    dd DGROUP:_setup_driver_tag_adl
org 304
    dd DGROUP:_setup_application_text_0d3a
org 308
    dd DGROUP:_setup_driver_tag_adl
org 316
    dd DGROUP:_setup_application_text_0d45
org 320
    dd DGROUP:_setup_driver_tag_adl
org 328
    dd DGROUP:_setup_application_text_0d4f
org 332
    dd DGROUP:_setup_driver_tag_adl
org 340
    dd DGROUP:_setup_application_text_0d58
org 344
    dd DGROUP:_setup_driver_tag_adl
org 352
    dd DGROUP:_setup_application_text_0d63
org 356
    dd DGROUP:_setup_driver_tag_adl
org 376
    dd DGROUP:_setup_driver_filename_alfx
org 380
    dd DGROUP:_setup_driver_tag_adl
org 388
    dd DGROUP:_setup_application_text_0cf3
org 392
    dd DGROUP:_setup_application_text_0cff
org 400
    dd DGROUP:_setup_application_text_0cf3
org 404
    dd DGROUP:_setup_application_text_0cff
org 412
    dd DGROUP:_setup_application_text_0d03
org 416
    dd DGROUP:_setup_application_text_0cff
org 424
    dd DGROUP:_setup_application_text_0d0e
org 428
    dd DGROUP:_setup_application_text_0d18
org 436
    dd DGROUP:_setup_application_text_0d1c
org 440
    dd DGROUP:_setup_driver_tag_xmi
org 448
    dd DGROUP:_setup_application_text_0d1c
org 452
    dd DGROUP:_setup_application_text_0d2c
org 460
    dd DGROUP:_setup_application_text_0d30
org 464
    dd DGROUP:_setup_driver_tag_adl
org 472
    dd DGROUP:_setup_application_text_0d3a
org 476
    dd DGROUP:_setup_driver_tag_adl
org 484
    dd DGROUP:_setup_application_text_0d45
org 488
    dd DGROUP:_setup_driver_tag_adl
org 496
    dd DGROUP:_setup_application_text_0d4f
org 500
    dd DGROUP:_setup_driver_tag_adl
org 508
    dd DGROUP:_setup_application_text_0d58
org 512
    dd DGROUP:_setup_driver_tag_adl
org 520
    dd DGROUP:_setup_application_text_0d63
org 524
    dd DGROUP:_setup_driver_tag_adl
org 790
_DATA ends
end
