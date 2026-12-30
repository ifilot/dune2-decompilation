; The messages of the engine and the first of its shared variables.
;
; DS:0366 to 08D5, part 2 of 7 of the initialized data of the program.
;
; In order: the far pointers to the messages, setup_application_messages, and
; behind them the texts; the order in which drives are searched
; (setup_file_search_drives); from DS:08BC on the first part of the variables
; that src/dune2/engine/memory/engdata.c describes (5A94h higher there): the
; hooks, the sizes of the font, the grid of the pointer.
;
; How to read this file. The extrn lines name what the data may point to; most
; are not used here, the seven files share one list. Then come the names, each
; behind an org with its offset from DS:0366. A piece of data that two parts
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
public _setup_memory_heap_error
_setup_memory_heap_error label byte
org 0
public _setup_application_messages
_setup_application_messages label byte
org 4
public _setup_file_preload_text
_setup_file_preload_text label byte
org 8
public _setup_width_memory_message
_setup_width_memory_message label byte
org 12
public _setup_width_alloc_message
_setup_width_alloc_message label byte
org 16
public _setup_cleanup_heap_error
_setup_cleanup_heap_error label byte
org 20
public _setup_graphics_driver_error
_setup_graphics_driver_error label byte
org 24
public _setup_graphics_font_error
_setup_graphics_font_error label byte
org 28
public _setup_error_formats
_setup_error_formats label byte
org 32
public _setup_application_state_0386
_setup_application_state_0386 label byte
org 36
public _setup_application_state_038a
_setup_application_state_038a label byte
org 40
public _setup_application_state_038e
_setup_application_state_038e label byte
org 44
public _setup_application_state_0392
_setup_application_state_0392 label byte
org 48
public _setup_application_state_0396
_setup_application_state_0396 label byte
org 52
public _setup_application_state_039a
_setup_application_state_039a label byte
org 56
public _setup_application_state_039e
_setup_application_state_039e label byte
org 60
public _setup_application_state_03a2
_setup_application_state_03a2 label byte
org 64
public _setup_application_state_03a6
_setup_application_state_03a6 label byte
org 68
public _setup_application_state_03aa
_setup_application_state_03aa label byte
org 72
public _setup_application_state_03ae
_setup_application_state_03ae label byte
org 76
public _setup_error_escape_text
_setup_error_escape_text label byte
org 80
public _setup_application_state_03b6
_setup_application_state_03b6 label byte
org 84
public _setup_application_state_03ba
_setup_application_state_03ba label byte
org 88
public _setup_application_state_03be
_setup_application_state_03be label byte
org 92
public _setup_application_state_03c2
_setup_application_state_03c2 label byte
org 96
public _setup_application_state_03c6
_setup_application_state_03c6 label byte
org 100
public _setup_error_drive_format
_setup_error_drive_format label byte
org 104
public _setup_error_open_failure_format
_setup_error_open_failure_format label byte
org 108
public _setup_error_io_failure_format
_setup_error_io_failure_format label byte
org 112
public _setup_engine_manager_error
_setup_engine_manager_error label byte
org 116
public _setup_engine_source_error
_setup_engine_source_error label byte
org 120
public _setup_engine_memory_error
_setup_engine_memory_error label byte
org 124
public _setup_geometry_prompt
_setup_geometry_prompt label byte
org 128
public _setup_application_text_03e6
_setup_application_text_03e6 label byte
org 176
public _setup_application_text_0416
_setup_application_text_0416 label byte
org 231
public _setup_application_text_044d
_setup_application_text_044d label byte
org 290
public _setup_application_text_0488
_setup_application_text_0488 label byte
org 340
public _setup_application_text_04ba
_setup_application_text_04ba label byte
org 362
public _setup_application_text_04d0
_setup_application_text_04d0 label byte
org 428
public _setup_application_text_0512
_setup_application_text_0512 label byte
org 475
public _setup_application_text_0541
_setup_application_text_0541 label byte
org 511
public _setup_application_text_0565
_setup_application_text_0565 label byte
org 538
public _setup_application_text_0580
_setup_application_text_0580 label byte
org 564
public _setup_application_text_059a
_setup_application_text_059a label byte
org 585
public _setup_application_text_05af
_setup_application_text_05af label byte
org 616
public _setup_application_text_05ce
_setup_application_text_05ce label byte
org 646
public _setup_application_text_05ec
_setup_application_text_05ec label byte
org 677
public _setup_application_text_060b
_setup_application_text_060b label byte
org 707
public _setup_application_text_0629
_setup_application_text_0629 label byte
org 747
public _setup_application_text_0651
_setup_application_text_0651 label byte
org 783
public _setup_application_text_0675
_setup_application_text_0675 label byte
org 829
public _setup_application_text_06a3
_setup_application_text_06a3 label byte
org 862
public _setup_application_text_06c4
_setup_application_text_06c4 label byte
org 917
public _setup_application_text_06fb
_setup_application_text_06fb label byte
org 953
public _setup_application_text_071f
_setup_application_text_071f label byte
org 1007
public _setup_application_text_0755
_setup_application_text_0755 label byte
org 1040
public _setup_application_text_0776
_setup_application_text_0776 label byte
org 1078
public _setup_application_text_079c
_setup_application_text_079c label byte
org 1119
public _setup_application_text_07c5
_setup_application_text_07c5 label byte
org 1166
public _setup_application_text_07f4
_setup_application_text_07f4 label byte
org 1193
public _setup_application_text_080f
_setup_application_text_080f label byte
org 1227
public _setup_application_text_0831
_setup_application_text_0831 label byte
org 1268
public _setup_application_text_085a
_setup_application_text_085a label byte
org 1319
public _setup_application_text_088d
_setup_application_text_088d label byte
org 1357
public _setup_application_more_text
_setup_application_more_text label byte
org 1357
public _setup_application_text_08b3
_setup_application_text_08b3 label byte
org 1364
public _setup_file_search_drives
_setup_file_search_drives label byte
org 1365
public _setup_application_state_08bb
_setup_application_state_08bb label byte
org 1366
public _setup_cleanup_hook
_setup_cleanup_hook label byte
org 1370
public _setup_error_screen
_setup_error_screen label byte
org 1372
public _setup_width_base
_setup_width_base label byte
org 1374
public _setup_geometry_y_spacing
_setup_geometry_y_spacing label byte
org 1376
public _setup_font_width
_setup_font_width label byte
org 1377
public _setup_font_height
_setup_font_height label byte
org 1378
public _setup_width_table
_setup_width_table label byte
org 1382
public _setup_palette_video_mode
_setup_palette_video_mode label byte
org 1382
public _g_08cc
_g_08cc label byte
org 1384
public _setup_mouse_global_08ce
_setup_mouse_global_08ce label byte
org 1386
public _setup_mouse_global_08d0
_setup_mouse_global_08d0 label byte
org 1388
public _setup_mouse_global_08d2
_setup_mouse_global_08d2 label byte
org 1390
public _setup_mouse_global_08d4
_setup_mouse_global_08d4 label byte
org 128
    db 'Ram Free Error! Press any key to exit to DOS.',13,10,0
org 176
    db 'Taking advantage of extended memory.',13,10,'Please wait...',13,10,0
org 231
    db 'Insufficient memory error! Press any key to exit to DOS.',13,10,0
org 290
    db 'A memory allocation error has occured - exiting',13,10,0
org 340
    db 13,10,'Memory Corrupt!!!',13,10,0
org 362
    db 13,10,'Could not load overlay "%s".  Press a key to return to DOS...',13,10,0
org 428
    db 13,10,'Unable to load font %s',13,10,'Reinstall program.',13,10,0
org 475
    db 'Could not create file ',39,'%s',39,' on disk.',0
org 511
    db 'Illegal MODE in Open_File.',0
org 538
    db 'Could not find file ',39,'%s',39,'.',0
org 564
    db 'Too many files open.',0
org 585
    db 'Trying to close unopened file.',0
org 616
    db 'Trying to read unopened file.',0
org 646
    db 'Trying to write unopened file.',0
org 677
    db 'Trying to seek unopened file.',0
org 707
    db 'Illegal starting position in Seek_File.',0
org 747
    db 'Trying to write resident file ',39,'%s',39,'.',0
org 783
    db 'Trying to Get_Resident_Index on unknown file.',0
org 829
    db 'You are exiting with open files.',0
org 862
    db 'A fatal disk error has occurred. Now returning to DOS.',0
org 917
    db 'File ',39,'%s',39,' not listed in FileData[].',0
org 953
    db 'File length does not match size listed in FileData[].',0
org 1007
    db 'Internal Error in File_Exists().',0
org 1040
    db 'Trying to Alloc a 0 sized file entry.',0
org 1078
    db 'Failure in sort code for resident files.',0
org 1119
    db 13,'Insert disk %s containing ',39,'%s',39,' into any drive',0
org 1166
    db 'Cannot open %s - exiting',13,10,0
org 1193
    db 'IO error with %s (%d) - exiting',13,10,0
org 1227
    db 13,10,'Borland overlay manager not enabled.',13,10,0
org 1268
    db 13,10,'Program must be run from the source directory.',13,10,0
org 1319
    db 13,10,'Not enough memory to run program.',13,10,0
org 1357
    db '<MORE>',0
org 1364
    db 1
org 1365
    db 0
org 1366
    dd 0
org 1370
    dw 1
org 1372
    dw 0
org 1374
    dw 0
org 1376
    db 8
org 1377
    db 8
org 1378
    dd 0
org 1382
    dw 65535
org 1384
    dw 0
org 1386
    dw 0
org 1388
    dw 0
org 1390
    dw 0
org 124
    dd DGROUP:_setup_application_more_text
org 120
    dd DGROUP:_setup_application_text_088d
org 116
    dd DGROUP:_setup_application_text_085a
org 112
    dd DGROUP:_setup_application_text_0831
org 108
    dd DGROUP:_setup_application_text_080f
org 104
    dd DGROUP:_setup_application_text_07f4
org 100
    dd DGROUP:_setup_application_text_07c5
org 96
    dd DGROUP:_setup_application_text_079c
org 92
    dd DGROUP:_setup_application_text_0776
org 88
    dd DGROUP:_setup_application_text_0755
org 84
    dd DGROUP:_setup_application_text_071f
org 80
    dd DGROUP:_setup_application_text_06fb
org 76
    dd DGROUP:_setup_application_text_06c4
org 72
    dd DGROUP:_setup_application_text_06a3
org 68
    dd DGROUP:_setup_application_text_0675
org 64
    dd DGROUP:_setup_application_text_0651
org 60
    dd DGROUP:_setup_application_text_0629
org 56
    dd DGROUP:_setup_application_text_060b
org 52
    dd DGROUP:_setup_application_text_05ec
org 48
    dd DGROUP:_setup_application_text_05ce
org 44
    dd DGROUP:_setup_application_text_05af
org 40
    dd DGROUP:_setup_application_text_059a
org 36
    dd DGROUP:_setup_application_text_0580
org 32
    dd DGROUP:_setup_application_text_0565
org 28
    dd DGROUP:_setup_application_text_0541
org 24
    dd DGROUP:_setup_application_text_0512
org 20
    dd DGROUP:_setup_application_text_04d0
org 16
    dd DGROUP:_setup_application_text_04ba
org 12
    dd DGROUP:_setup_application_text_0488
org 8
    dd DGROUP:_setup_application_text_044d
org 4
    dd DGROUP:_setup_application_text_0416
org 0
    dd DGROUP:_setup_application_text_03e6
org 1392
_DATA ends
end
