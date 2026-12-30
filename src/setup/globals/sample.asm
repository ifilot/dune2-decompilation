; The shared variables of the engine library, second part.
;
; DS:08D6 to 09E7, part 3 of 7 of the initialized data of the program.
;
; src/dune2/engine/memory/engdata.c describes them one by one; an address
; there is 5A94h higher. In order: the error handlers, the page that is drawn
; on and the segments and sizes of all pages, the text window and its colours,
; the language codes, the three drivers that were selected.
;
; How to read this file. The extrn lines name what the data may point to; most
; are not used here, the seven files share one list. Then come the names, each
; behind an org with its offset from DS:08D6. A piece of data that two parts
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
extrn _setup_driver_handle_a:byte
extrn _setup_app_driver_state_a:byte
extrn _setup_driver_name_a:byte
extrn _setup_driver_entry_a:byte
extrn _setup_driver_auxiliary_a:byte
extrn _setup_driver_bank:byte
extrn _setup_driver_bank_name_a:byte
extrn _setup_driver_bank_owner_a:byte
extrn _setup_driver_bank_flags_a:byte
extrn _setup_driver_timer_a:byte
extrn _setup_driver_choice_flags_a:byte
extrn _setup_driver_slot_index:byte
extrn _setup_driver_slots:byte
extrn _setup_driver_handle_b:byte
extrn _setup_app_driver_state_b:byte
extrn _setup_driver_name_b:byte
extrn _setup_driver_tag_b:byte
extrn _setup_driver_entry_b:byte
extrn _setup_driver_auxiliary_b:byte
extrn _setup_driver_bank_b:byte
extrn _setup_driver_bank_name_b:byte
extrn _setup_driver_bank_owner_b:byte
extrn _setup_driver_bank_flags_b:byte
extrn _setup_driver_timer_b:byte
extrn _setup_driver_choice_flags_b:byte
extrn _setup_driver_sequence_b:byte
extrn _setup_driver_sequence_buffer_b:byte
extrn _setup_driver_secondary_sequence:byte
extrn _setup_driver_sample_handle:byte
extrn _setup_application_state_0aee:byte
extrn _setup_application_state_0af0:byte
extrn _setup_application_state_0af2:byte
extrn _setup_application_state_0af4:byte
extrn _setup_application_state_0af6:byte
extrn _setup_application_state_0af8:byte
extrn _setup_application_state_0afa:byte
extrn _setup_application_state_0afc:byte
extrn _setup_application_state_0afe:byte
extrn _setup_application_state_0b00:byte
extrn _setup_driver_sample_buffer:byte
extrn _setup_application_state_0b06:byte
extrn _setup_application_state_0b08:byte
extrn _setup_application_state_0b0a:byte
extrn _setup_application_state_0b0c:byte
extrn _setup_driver_sample_owned:byte
extrn _setup_application_state_0b10:byte
extrn _setup_driver_priority:byte
extrn _setup_driver_timer:byte
extrn _setup_driver_record_default:byte
extrn _setup_application_state_0b18:byte
extrn _setup_application_state_0b1a:byte
extrn _setup_driver_record_all:byte
extrn _setup_application_state_0b1e:byte
extrn _setup_application_state_0b20:byte
extrn _setup_driver_sample_names:byte
extrn _setup_application_state_0b24:byte
extrn _setup_application_state_0b26:byte
extrn _setup_application_state_0b2a:byte
extrn _setup_application_state_0b2e:byte
extrn _setup_application_state_0b32:byte
extrn _setup_application_state_0b36:byte
extrn _setup_application_state_0b3a:byte
extrn _setup_driver_choices_b:byte
extrn _setup_application_state_0b42:byte
extrn _setup_application_state_0b46:byte
extrn _setup_application_state_0b48:byte
extrn _setup_application_state_0b4a:byte
extrn _setup_application_state_0b4e:byte
extrn _setup_application_state_0b52:byte
extrn _setup_application_state_0b54:byte
extrn _setup_application_state_0b56:byte
extrn _setup_application_state_0b5a:byte
extrn _setup_application_state_0b5e:byte
extrn _setup_application_state_0b60:byte
extrn _setup_application_state_0b62:byte
extrn _setup_application_state_0b66:byte
extrn _setup_application_state_0b6a:byte
extrn _setup_application_state_0b6c:byte
extrn _setup_application_state_0b6e:byte
extrn _setup_application_state_0b72:byte
extrn _setup_application_state_0b76:byte
extrn _setup_application_state_0b78:byte
extrn _setup_application_state_0b7a:byte
extrn _setup_application_state_0b7e:byte
extrn _setup_application_state_0b82:byte
extrn _setup_application_state_0b84:byte
extrn _setup_application_state_0b86:byte
extrn _setup_application_state_0b8a:byte
extrn _setup_application_state_0b8e:byte
extrn _setup_application_state_0b90:byte
extrn _setup_application_state_0b92:byte
extrn _setup_application_state_0b96:byte
extrn _setup_application_state_0b9a:byte
extrn _setup_application_state_0b9c:byte
extrn _setup_application_state_0b9e:byte
extrn _setup_application_state_0ba2:byte
extrn _setup_application_state_0ba6:byte
extrn _setup_application_state_0ba8:byte
extrn _setup_application_state_0baa:byte
extrn _setup_application_state_0bae:byte
extrn _setup_application_state_0bb2:byte
extrn _setup_application_state_0bb4:byte
extrn _setup_application_state_0bb6:byte
extrn _setup_application_state_0bba:byte
extrn _setup_application_state_0bbe:byte
extrn _setup_application_state_0bc0:byte
extrn _setup_application_state_0bc2:byte
extrn _setup_application_state_0bc6:byte
extrn _setup_application_state_0bca:byte
extrn _setup_application_state_0bcc:byte
extrn _setup_application_state_0bce:byte
extrn _setup_application_state_0bd2:byte
extrn _setup_application_state_0bd6:byte
extrn _setup_application_state_0bd8:byte
extrn _setup_application_state_0bda:byte
extrn _setup_application_state_0bde:byte
extrn _setup_application_state_0be2:byte
extrn _setup_application_state_0be4:byte
extrn _setup_driver_choices_a:byte
extrn _setup_application_state_0bea:byte
extrn _setup_application_state_0bee:byte
extrn _setup_application_state_0bf0:byte
extrn _setup_application_state_0bf2:byte
extrn _setup_application_state_0bf6:byte
extrn _setup_application_state_0bfa:byte
extrn _setup_application_state_0bfc:byte
extrn _setup_application_state_0bfe:byte
extrn _setup_application_state_0c02:byte
extrn _setup_application_state_0c06:byte
extrn _setup_application_state_0c08:byte
extrn _setup_application_state_0c0a:byte
extrn _setup_application_state_0c0e:byte
extrn _setup_application_state_0c12:byte
extrn _setup_application_state_0c14:byte
extrn _setup_application_state_0c16:byte
extrn _setup_application_state_0c1a:byte
extrn _setup_application_state_0c1e:byte
extrn _setup_application_state_0c20:byte
extrn _setup_application_state_0c22:byte
extrn _setup_application_state_0c26:byte
extrn _setup_application_state_0c2a:byte
extrn _setup_application_state_0c2c:byte
extrn _setup_application_state_0c2e:byte
extrn _setup_application_state_0c32:byte
extrn _setup_application_state_0c36:byte
extrn _setup_application_state_0c38:byte
extrn _setup_application_state_0c3a:byte
extrn _setup_application_state_0c3e:byte
extrn _setup_application_state_0c42:byte
extrn _setup_application_state_0c44:byte
extrn _setup_application_state_0c46:byte
extrn _setup_application_state_0c4a:byte
extrn _setup_application_state_0c4e:byte
extrn _setup_application_state_0c50:byte
extrn _setup_application_state_0c52:byte
extrn _setup_application_state_0c56:byte
extrn _setup_application_state_0c5a:byte
extrn _setup_application_state_0c5c:byte
extrn _setup_application_state_0c5e:byte
extrn _setup_application_state_0c62:byte
extrn _setup_application_state_0c66:byte
extrn _setup_application_state_0c68:byte
extrn _setup_application_state_0c6a:byte
extrn _setup_application_state_0c6e:byte
extrn _setup_application_state_0c72:byte
extrn _setup_application_state_0c74:byte
extrn _setup_application_state_0c76:byte
extrn _setup_application_state_0c7a:byte
extrn _setup_application_state_0c7e:byte
extrn _setup_application_state_0c80:byte
extrn _setup_application_state_0c82:byte
extrn _setup_application_state_0c86:byte
extrn _setup_application_state_0c8a:byte
extrn _setup_application_state_0c8c:byte
extrn _setup_driver_callback_sequence:byte
extrn _setup_driver_size_format:byte
extrn _setup_application_text_0c90:byte
extrn _setup_driver_extension:byte
extrn _setup_application_text_0ca1:byte
extrn _setup_driver_filename_sbdig:byte
extrn _setup_application_text_0ca6:byte
extrn _setup_driver_filename_sbpdig:byte
extrn _setup_application_text_0cb0:byte
extrn _setup_application_text_0cbb:byte
extrn _setup_application_text_0cc6:byte
extrn _setup_application_text_0cd1:byte
extrn _setup_application_text_0cdc:byte
extrn _setup_driver_filename_alfx:byte
extrn _setup_application_text_0ce6:byte
extrn _setup_driver_tag_adl:byte
extrn _setup_application_text_0cef:byte
extrn _setup_application_text_0cf3:byte
extrn _setup_application_text_0cff:byte
extrn _setup_application_text_0d03:byte
extrn _setup_application_text_0d0e:byte
extrn _setup_application_text_0d18:byte
extrn _setup_application_text_0d1c:byte
extrn _setup_driver_tag_xmi:byte
extrn _setup_application_text_0d28:byte
extrn _setup_application_text_0d2c:byte
extrn _setup_application_text_0d30:byte
extrn _setup_application_text_0d3a:byte
extrn _setup_application_text_0d45:byte
extrn _setup_application_text_0d4f:byte
extrn _setup_application_text_0d58:byte
extrn _setup_application_text_0d63:byte
extrn _setup_driver_tag_snd:byte
extrn _setup_application_text_0d6e:byte
extrn _setup_driver_env_blaster:byte
extrn _setup_application_text_0d72:byte
extrn _setup_driver_dot:byte
extrn _setup_application_text_0d7a:byte
extrn _setup_driver_xmi_suffix:byte
extrn _setup_application_text_0d7c:byte
extrn _setup_driver_default_prefix:byte
extrn _setup_application_text_0d81:byte
extrn _setup_driver_alfx_prefix:byte
extrn _setup_application_text_0d8a:byte
extrn _setup_application_pad_0d8f:byte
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
public _setup_file_error_handler
_setup_file_error_handler label byte
org 4
public _setup_application_state_08da
_setup_application_state_08da label byte
org 6
public _setup_memory_retry
_setup_memory_retry label byte
org 6
public _g_08dc
_g_08dc label byte
org 10
public _setup_memory_allocation_count
_setup_memory_allocation_count label byte
org 12
public _setup_geometry_paging
_setup_geometry_paging label byte
org 13
public _g_08e3
_g_08e3 label byte
org 17
public _setup_error_enabled
_setup_error_enabled label byte
org 17
public _setup_geometry_enabled
_setup_geometry_enabled label byte
org 17
public _setup_overlay_setting
_setup_overlay_setting label byte
org 17
public _setup_application_text_08e7
_setup_application_text_08e7 label byte
org 19
public _setup_resource_segments
_setup_resource_segments label byte
org 19
public _setup_application_text_08e9
_setup_application_text_08e9 label byte
org 21
public _setup_application_state_08eb
_setup_application_state_08eb label byte
org 23
public _setup_application_state_08ed
_setup_application_state_08ed label byte
org 25
public _setup_application_state_08ef
_setup_application_state_08ef label byte
org 27
public _setup_application_state_08f1
_setup_application_state_08f1 label byte
org 29
public _setup_application_state_08f3
_setup_application_state_08f3 label byte
org 31
public _setup_application_state_08f5
_setup_application_state_08f5 label byte
org 33
public _setup_application_state_08f7
_setup_application_state_08f7 label byte
org 35
public _setup_application_state_08f9
_setup_application_state_08f9 label byte
org 37
public _setup_application_state_08fb
_setup_application_state_08fb label byte
org 39
public _setup_application_state_08fd
_setup_application_state_08fd label byte
org 41
public _setup_application_state_08ff
_setup_application_state_08ff label byte
org 43
public _setup_application_state_0901
_setup_application_state_0901 label byte
org 45
public _setup_application_state_0903
_setup_application_state_0903 label byte
org 47
public _setup_application_state_0905
_setup_application_state_0905 label byte
org 49
public _setup_application_state_0907
_setup_application_state_0907 label byte
org 51
public _setup_application_state_0909
_setup_application_state_0909 label byte
org 53
public _setup_application_state_090b
_setup_application_state_090b label byte
org 55
public _setup_application_state_090d
_setup_application_state_090d label byte
org 57
public _setup_application_state_090f
_setup_application_state_090f label byte
org 59
public _setup_application_state_0911
_setup_application_state_0911 label byte
org 61
public _setup_application_state_0913
_setup_application_state_0913 label byte
org 63
public _setup_application_state_0915
_setup_application_state_0915 label byte
org 65
public _setup_application_state_0917
_setup_application_state_0917 label byte
org 67
public _setup_application_state_0919
_setup_application_state_0919 label byte
org 69
public _setup_application_state_091b
_setup_application_state_091b label byte
org 71
public _setup_application_state_091d
_setup_application_state_091d label byte
org 73
public _setup_application_state_091f
_setup_application_state_091f label byte
org 75
public _setup_application_state_0921
_setup_application_state_0921 label byte
org 77
public _setup_application_state_0923
_setup_application_state_0923 label byte
org 79
public _setup_application_state_0925
_setup_application_state_0925 label byte
org 81
public _setup_application_state_0927
_setup_application_state_0927 label byte
org 83
public _setup_resource_capacities
_setup_resource_capacities label byte
org 87
public _setup_application_state_092d
_setup_application_state_092d label byte
org 91
public _setup_application_state_0931
_setup_application_state_0931 label byte
org 95
public _g_0935
_g_0935 label byte
org 99
public _setup_application_state_0939
_setup_application_state_0939 label byte
org 103
public _g_093d
_g_093d label byte
org 107
public _setup_application_state_0941
_setup_application_state_0941 label byte
org 111
public _g_0945
_g_0945 label byte
org 115
public _setup_application_state_0949
_setup_application_state_0949 label byte
org 119
public _setup_application_state_094d
_setup_application_state_094d label byte
org 123
public _setup_application_state_0951
_setup_application_state_0951 label byte
org 127
public _setup_application_state_0955
_setup_application_state_0955 label byte
org 131
public _setup_application_state_0959
_setup_application_state_0959 label byte
org 135
public _setup_application_state_095d
_setup_application_state_095d label byte
org 139
public _setup_application_state_0961
_setup_application_state_0961 label byte
org 143
public _setup_application_state_0965
_setup_application_state_0965 label byte
org 147
public _setup_application_state_0969
_setup_application_state_0969 label byte
org 151
public _setup_application_state_096d
_setup_application_state_096d label byte
org 155
public _setup_application_state_0971
_setup_application_state_0971 label byte
org 159
public _setup_application_state_0975
_setup_application_state_0975 label byte
org 163
public _setup_application_state_0979
_setup_application_state_0979 label byte
org 167
public _setup_application_state_097d
_setup_application_state_097d label byte
org 171
public _setup_application_state_0981
_setup_application_state_0981 label byte
org 175
public _setup_application_state_0985
_setup_application_state_0985 label byte
org 179
public _setup_application_state_0989
_setup_application_state_0989 label byte
org 183
public _setup_application_state_098d
_setup_application_state_098d label byte
org 187
public _setup_application_state_0991
_setup_application_state_0991 label byte
org 191
public _setup_application_state_0995
_setup_application_state_0995 label byte
org 195
public _setup_application_state_0999
_setup_application_state_0999 label byte
org 199
public _setup_application_state_099d
_setup_application_state_099d label byte
org 203
public _setup_application_state_09a1
_setup_application_state_09a1 label byte
org 207
public _setup_application_state_09a5
_setup_application_state_09a5 label byte
org 211
public _setup_application_state_09a9
_setup_application_state_09a9 label byte
org 213
public _setup_geometry_prompt_callback
_setup_geometry_prompt_callback label byte
org 217
public _setup_geometry_background
_setup_geometry_background label byte
org 219
public _setup_geometry_foreground
_setup_geometry_foreground label byte
org 221
public _setup_error_window_index
_setup_error_window_index label byte
org 221
public _setup_geometry_window_index
_setup_geometry_window_index label byte
org 223
public _setup_font_rows
_setup_font_rows label byte
org 225
public _setup_font_columns
_setup_font_columns label byte
org 227
public _setup_font_pixels
_setup_font_pixels label byte
org 229
public _setup_application_pointer_09bb
_setup_application_pointer_09bb label byte
org 233
public _setup_application_word_09bf
_setup_application_word_09bf label byte
org 235
public _setup_application_word_09c1
_setup_application_word_09c1 label byte
org 237
public _setup_application_pointer_09c3
_setup_application_pointer_09c3 label byte
org 241
public _setup_application_pointer_09c7
_setup_application_pointer_09c7 label byte
org 245
public _setup_application_state_09cb
_setup_application_state_09cb label byte
org 247
public _setup_ui_language_codes
_setup_ui_language_codes label byte
org 267
public _setup_driver_selected_b
_setup_driver_selected_b label byte
org 269
public _setup_driver_selected_a
_setup_driver_selected_a label byte
org 271
public _setup_driver_selected_sample
_setup_driver_selected_sample label byte
org 273
public _setup_application_pad_09e7
_setup_application_pad_09e7 label byte
org 4
    dw 65535
org 10
    dw 0
org 12
    db 1
org 13
    dd 0
org 17
    dw 0
org 19
    dw 0
org 21
    dw 0
org 23
    dw 0
org 25
    dw 0
org 27
    dw 0
org 29
    dw 0
org 31
    dw 0
org 33
    dw 0
org 35
    dw 0
org 37
    dw 0
org 39
    dw 0
org 41
    dw 0
org 43
    dw 0
org 45
    dw 0
org 47
    dw 0
org 49
    dw 0
org 51
    dw 0
org 53
    dw 0
org 55
    dw 0
org 57
    dw 0
org 59
    dw 0
org 61
    dw 0
org 63
    dw 0
org 65
    dw 0
org 67
    dw 0
org 69
    dw 0
org 71
    dw 0
org 73
    dw 0
org 75
    dw 0
org 77
    dw 0
org 79
    dw 0
org 81
    dw 0
org 83
    dd 0
org 87
    dd 0
org 91
    dd 0
org 95
    dd 0
org 99
    dd 0
org 103
    dd 0
org 107
    dd 0
org 111
    dd 0
org 115
    dd 0
org 119
    dd 0
org 123
    dd 0
org 127
    dd 0
org 131
    dd 0
org 135
    dd 0
org 139
    dd 0
org 143
    dd 0
org 147
    dd 0
org 151
    dd 0
org 155
    dd 0
org 159
    dd 0
org 163
    dd 0
org 167
    dd 0
org 171
    dd 0
org 175
    dd 0
org 179
    dd 0
org 183
    dd 0
org 187
    dd 0
org 191
    dd 0
org 195
    dd 0
org 199
    dd 0
org 203
    dd 0
org 207
    dd 0
org 211
    dw 12
org 217
	db	12
org 218
	db	0
org 219
	db	15
org 220
	db	0
org 221
	db	0
org 222
	db	0
org 223
    dw 25
org 225
    dw 40
org 227
    dw 200
org 229
    dd 0
org 233
    dw 65535
org 235
    dw 65535
org 237
    dd 0
org 241
    dd 0
org 245
    dw 0
org 247
	db	69
org 248
	db	78
org 249
	db	71
org 250
 db 0
org 251
	db	70
org 252
	db	82
org 253
	db	69
org 254
 db 0
org 255
	db	71
org 256
	db	69
org 257
	db	82
org 258
 db 0
org 259
	db	73
org 260
	db	84
org 261
	db	65
org 262
 db 0
org 263
	db	83
org 264
	db	80
org 265
	db	65
org 266
 db 0
org 267
    dw 0
org 269
    dw 0
org 271
    dw 0
org 273
    db 0 ; fills up to an even address
org 213
    dd _setup_geometry_wait
org 6
    dd _setup_application_retry_default
org 0
    dd _setup_error_io_failure
org 274
_DATA ends
end
