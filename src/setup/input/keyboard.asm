; Keyboard/input module 10D2:0002..0F93. Writable CS ring and key tables.
; AX events contain internal key in AL and shift/control/alt/release in AH.
; Interrupt chaining, recording timing, queue wrap and BIOS quirks are preserved.
_DATA segment word public 'DATA'
extrn _setup_input_flags:byte
extrn _setup_recording_mode:byte
extrn _setup_recording_file:byte
extrn _setup_recording_command:byte
extrn _setup_recording_parameter:byte
extrn _setup_recording_x:byte
extrn _setup_recording_y:byte
extrn _setup_recording_pending:byte
extrn _setup_recording_input_x:byte
extrn _setup_recording_input_y:byte
extrn _setup_recording_input_flag:byte
extrn _setup_recording_reset:byte
extrn _setup_file_activity:byte
extrn _setup_input_mouse_hidden:byte
extrn _setup_input_click_x:byte
extrn _setup_input_click_y:byte
extrn _setup_input_debug_a:byte
extrn _setup_input_debug_b:byte
_DATA ends
DGROUP group _DATA
extrn _setup_file_read:far
extrn _setup_file_write:far
extrn _setup_109b_01db:far
extrn _setup_recording_set_mode:far
extrn _setup_1235_0008:far
extrn _setup_1235_0068:far
INPUT_TEXT segment byte public 'CODE'
assume cs:INPUT_TEXT, ds:DGROUP
public _setup_input_translate
public _setup_input_remap
public _setup_10d2_04ad
public _setup_10d2_04e9
public _setup_input_ascii_poll
public _setup_input_key_poll
public _setup_input_ready
public _setup_10d2_073d
public _setup_key_read
public _setup_input_key_read
public _setup_input_peek
public _setup_input_key_down
public _setup_10d2_096f
public _setup_input_enqueue
public _setup_10d2_0a48
public _setup_input_irq9
public _setup_input_ctrl_c
public _setup_10d2_0f78

public input_translate_ax, input_replay_peek, input_replay_advance, input_consume_record, input_modifiers_ax

input_motion_scale:
; Signed acceleration bytes and absolute 320x200 motion anchors.
    db 0ffh,000h,001h,0f0h,000h,010h

input_state_0008:
    db 0a0h,000h

input_state_000a:
    db 000h,000h,03fh,001h,000h,000h,03fh,001h,045h,000h,03fh,001h,089h,000h,0a0h,000h
    db 089h,000h,000h,000h,089h,000h,000h,000h,045h,000h,000h,000h,000h,000h,0a0h,000h
    db 045h,000h

input_bit_masks:
    db 001h,002h,004h,008h,010h,020h,040h,080h

input_special_keys:
; Event words whose BIOS chain decisions depend on input_special_masks.
    db 020h,002h,020h,003h,00ch,006h,00dh,007h,06ah,006h,069h,006h,030h,002h,030h,003h
    db 07dh,000h,07dh,001h,05ah,002h,05ah,003h,000h,002h,010h,004h,06eh,004h,06eh,002h
    db 07ch,000h

input_special_masks:
    db 008h,000h,008h,000h,010h,000h,010h,000h,010h,000h,010h,000h,020h,000h,020h,000h
    db 040h,000h,040h,000h,080h,000h,080h,000h,000h,001h,000h,004h,000h,004h,000h,004h
    db 000h,001h

input_escape_callback:
    rept 2
        db 0
    endm

input_state_007a:
    rept 2
        db 0
    endm

input_extended_scans:
; E0 scan codes, alternate logical keys, then inverse remapping keys.
    db 038h,01dh,052h,053h,04bh,047h,04fh,048h,050h,049h,051h,04dh,035h,01ch,037h,046h

input_remap_scans:
    db 03eh,040h,04bh,04ch,04fh,050h,051h,053h,054h,055h,056h,059h,05fh,06ch,07ch,000h

input_remap_keys:
    db 03ch,03ah,063h,068h,05ch,05bh,05dh,060h,062h,065h,067h,066h,037h,02bh,07ch,000h

input_padding:
    rept 1
        db 0
    endm

input_ring:
    rept 256
        db 0
    endm

input_read_index:
    rept 2
        db 0
    endm

input_write_index:
    rept 2
        db 0
    endm

input_cached_flags:
    rept 2
        db 0
    endm

input_toggle_flags:
    rept 2
        db 0
    endm

input_cached_toggles:
    rept 2
        db 0
    endm

input_scan_to_key:
; Set-1 keyboard scans to the application internal key numbering.
    db 07fh,06eh,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00fh,010h
    db 011h,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,02bh,03ah,01fh,020h
    db 021h,022h,023h,024h,025h,026h,027h,028h,029h,001h,02ch,01dh,02eh,02fh,030h,031h
    db 032h,033h,034h,035h,036h,037h,039h,064h,03ch,03dh,01eh,070h,071h,072h,073h,074h
    db 075h,076h,077h,078h,079h,05ah,07dh,05bh,060h,065h,069h,05ch,061h,066h,06ah,05dh
    db 062h,067h,063h,068h,07fh,07fh,07fh,07ah,07bh

input_control_keys:
; Bitsets select Ctrl conversion and NumLock shift inversion.
    db 000h,000h,0feh,087h,0ffh,0c0h,01fh,000h,000h,000h,000h,000h,000h,000h,000h,000h

input_numlock_keys:
    db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,038h,0efh,001h,000h,000h

input_down_bits:
    rept 2
        db 0
    endm

input_state_0232:
    rept 2
        db 0
    endm

input_state_0234:
    rept 1
        db 0
    endm

input_down_shift_bits:
    rept 1
        db 0
    endm

input_state_0236:
    rept 1
        db 0
    endm

input_down_control_alt_bits:
    rept 1
        db 0
    endm

input_down_right_control_bits:
    rept 2
        db 0
    endm

input_state_023a:
    rept 2
        db 0
    endm

input_state_023c:
    rept 2
        db 0
    endm

input_state_023e:
    rept 2
        db 0
    endm

input_scan_history:
    rept 16
        db 0
    endm

input_irq_chain_count:
    rept 2
        db 0
    endm

input_scan_history_index:
    rept 2
        db 0
    endm

input_extended_prefix:
    rept 1
        db 0
    endm

input_pause_prefix:
    rept 1
        db 0
    endm

input_old_irq9:
    rept 2
        db 0
    endm

input_state_0258:
    rept 2
        db 0
    endm

input_old_ctrl_c:
    rept 2
        db 0
    endm

input_state_025c:
    rept 2
        db 0
    endm

input_filtered_keys:
    db 01eh,02ch,039h,03ah,03ch,03eh,040h,05ah,080h,080h,080h

input_last_modifiers:
    rept 1
        db 0
    endm

input_translate_ax:
    push   bx
    push   cx
    push   di
    push   ds
    test   ax,08000h
    jne input_branch_0278
    test   ah,08h
    je input_branch_027f

input_branch_0278:
    xor    ax,ax
    pop    ds
    pop    di
    pop    cx
    pop    bx
    ret

input_branch_027f:
    push   cs
    pop    ds
    push   ax
    ; Original quirk: DS was changed to CS, so this flags read observes CS:0F60.
    mov    ax,word ptr ds:[_setup_input_flags]
    mov    word ptr cs:[input_cached_flags],ax
    pop    ax
    cmp    al,06eh
    jne input_branch_0291
    jmp near ptr input_branch_0341

input_branch_0291:
    cmp    al,03eh
    jae input_branch_02d9
    mov    bx,ax
    and    bx,03fh
    test   ah,01h
    jne input_branch_02b4
    mov    al,byte ptr cs:[bx+input_ascii_plain]
    jmp short input_branch_02b9
    mov    al,byte ptr cs:[bx+input_ascii_alt]
    jmp short input_branch_02b9
    mov    al,byte ptr cs:[bx+input_ascii_alt_shift]
    jmp short input_branch_02b9

input_branch_02b4:
    mov    al,byte ptr cs:[bx+input_ascii_shift]

input_branch_02b9:
    test   ah,02h
    je input_branch_02d7
    mov    di,bx
    and    di,07h
    mov    cl,byte ptr cs:[di+input_bit_masks]
    shr    bx,1
    shr    bx,1
    shr    bx,1
    test   byte ptr cs:[bx+input_control_keys],cl
    je input_branch_02d7
    and    al,01fh

input_branch_02d7:
    jmp short input_branch_0343

input_branch_02d9:
    cmp    al,04bh
    jb input_branch_0335
    cmp    al,06eh
    jae input_branch_030b
    xor    bh,bh
    mov    bl,al
    sub    bl,04bh
    test   word ptr cs:[input_cached_flags],0200h
    jne input_branch_02fa
    test   word ptr cs:[input_cached_toggles],02h
    jne input_branch_0301

input_branch_02fa:
    mov    al,byte ptr cs:[bx+input_keypad_navigation]
    jmp short input_branch_0343

input_branch_0301:
    sub    bl,0fh
    mov    al,byte ptr cs:[bx+input_keypad_numeric]
    jmp short input_branch_0343

input_branch_030b:
    cmp    al,070h
    jb input_branch_033d
    cmp    al,079h
    ja input_branch_033d
    mov    bl,al
    sub    bl,070h
    mov    bh,0c5h
    test   ah,07h
    je input_branch_032f
    mov    bh,098h
    test   ah,04h
    jne input_branch_032f
    mov    bh,0a2h
    test   ah,02h
    jne input_branch_032f
    mov    bh,0ach

input_branch_032f:
    sub    bh,bl
    mov    al,bh
    jmp short input_branch_0343

input_branch_0335:
    cmp    al,041h
    jb input_branch_033d
    add    al,085h
    jmp short input_branch_0343

input_branch_033d:
    or     al,080h
    jmp short input_branch_0343

input_branch_0341:
    mov    al,01bh

input_branch_0343:
    pop    ds
    pop    di
    pop    cx
    pop    bx
    ret

input_ascii_plain:
; Four 62-byte ASCII layouts: plain, shift, alternate, alternate+shift.
    db 000h,060h,031h,032h,033h,034h,035h,036h,037h,038h,039h,030h,02dh,03dh,000h,008h
    db 009h,071h,077h,065h,072h,074h,079h,075h,069h,06fh,070h,05bh,05dh,05ch,000h,061h
    db 073h,064h,066h,067h,068h,06ah,06bh,06ch,03bh,027h,000h,00dh,000h,02dh,07ah,078h
    db 063h,076h,062h,06eh,06dh,02ch,02eh,02fh,000h,000h,000h,000h,000h,020h

input_ascii_shift:
    db 000h,07eh,021h,040h,023h,024h,025h,05eh,026h,02ah,028h,029h,05fh,02bh,000h,008h
    db 009h,051h,057h,045h,052h,054h,059h,055h,049h,04fh,050h,07bh,07dh,07ch,000h,041h
    db 053h,044h,046h,047h,048h,04ah,04bh,04ch,03ah,022h,000h,00dh,000h,02dh,05ah,058h
    db 043h,056h,042h,04eh,04dh,03ch,03eh,03fh,000h,000h,000h,000h,000h,020h

input_ascii_alt:
    db 000h,07eh,021h,040h,023h,024h,025h,05eh,026h,02ah,028h,029h,05fh,02bh,000h,008h
    db 009h,071h,077h,065h,072h,074h,079h,075h,069h,06fh,070h,07bh,07dh,07ch,000h,061h
    db 073h,064h,066h,067h,068h,06ah,06bh,06ch,03ah,022h,000h,00dh,000h,02dh,07ah,078h
    db 063h,076h,062h,06eh,06dh,03ch,03eh,03fh,000h,000h,000h,000h,000h,020h

input_ascii_alt_shift:
    db 000h,060h,031h,032h,033h,034h,035h,036h,037h,038h,039h,030h,02dh,03dh,000h,008h
    db 009h,051h,057h,045h,052h,054h,059h,055h,049h,04fh,050h,05bh,05dh,05ch,000h,041h
    db 053h,044h,046h,047h,048h,04ah,04bh,04ch,03bh,027h,000h,00dh,000h,02dh,05ah,058h
    db 043h,056h,042h,04eh,04dh,02ch,02eh,02fh,000h,000h,000h,000h,000h,020h

input_keypad_navigation:
    db 0aeh,0adh,000h,000h,0b5h,0b9h,0b1h,000h,0b8h,0b0h,0b7h,0afh,000h,000h,0b3h,000h
    db 0b9h,0b5h,0b1h,000h,02fh,0b8h,0b4h,0b0h,0aeh,02ah,0b7h,0b3h,0afh,0adh,02dh,02bh
    db 000h,00dh,000h

input_keypad_numeric:
    db 000h,037h,034h,031h,000h,02fh,038h,035h,032h,030h,02ah,039h,036h,033h,02eh,02dh
    db 02bh,000h,00dh,000h

_setup_input_translate:
    push   bp
    mov    bp,sp
    mov    ax,word ptr [bp+06h]
    call near ptr input_translate_ax
    pop    bp
    retf

_setup_input_remap:
    push   bp
    mov    bp,sp
    push   cx
    push   es
    push   di
    mov    ax,word ptr [bp+06h]
    test   word ptr ds:[_setup_input_flags],02h
    jne input_branch_04a8
    mov    cx,010h
    push   cs
    pop    es
    mov    di,offset input_remap_scans
    repne scasb
    jcxz input_branch_04a8
    mov    di,offset input_padding
    dec    di
    sub    di,cx
    mov    al,byte ptr es:[di]

input_branch_04a8:
    pop    di
    pop    es
    pop    cx
    pop    bp
    retf

_setup_10d2_04ad:
    push   bp
    mov    bp,sp
    mov    ax,word ptr [bp+06h]
    or     word ptr ds:[_setup_input_flags],ax
    mov    ax,word ptr ds:[_setup_input_flags]
    test   ax,0800h
    je input_branch_04e7
    push   ax
    push   ds
    push   cs
    pop    ds
    xor    ax,ax
    mov    word ptr cs:[input_down_bits],ax
    mov    word ptr cs:[input_state_0232],ax
    mov    word ptr cs:[input_state_0234],ax
    mov    word ptr cs:[input_state_0236],ax
    mov    word ptr cs:[input_down_right_control_bits],ax
    mov    word ptr cs:[input_state_023a],ax
    mov    word ptr cs:[input_state_023c],ax
    mov    word ptr cs:[input_state_023e],ax
    pop    ds
    pop    ax

input_branch_04e7:
    pop    bp
    retf

_setup_10d2_04e9:
    push   bp
    mov    bp,sp
    mov    ax,word ptr [bp+06h]
    not    ax
    and    word ptr ds:[_setup_input_flags],ax
    mov    ax,word ptr ds:[_setup_input_flags]
    pop    bp
    retf

input_replay_peek:
    cmp    byte ptr ds:[_setup_recording_mode],00h
    je input_branch_0531
    cmp    byte ptr ds:[_setup_recording_mode],01h
    je input_branch_0531
    cmp    word ptr ds:[_setup_recording_pending],00h
    jne input_branch_0522
    mov    ax,word ptr ds:[_setup_recording_parameter]
    cmp    word ptr ds:[_setup_recording_reset],ax
    jb input_branch_0522
    mov    ax,word ptr ds:[_setup_recording_command]
    cmp    al,02dh
    jne input_branch_0525
    call near ptr input_replay_advance

input_branch_0522:
    mov    ax,00h

input_branch_0525:
    push   di
    mov    di,word ptr cs:[input_read_index]
    mov    word ptr cs:[di+input_ring],ax
    pop    di

input_branch_0531:
    ret

input_replay_advance:
    push   ax
    push   bx
    push   cx
    push   di
    cmp    byte ptr ds:[_setup_recording_mode],00h
    jne input_branch_0540
    jmp near ptr input_branch_0630

input_branch_0540:
    mov    ax,word ptr ds:[_setup_recording_command]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_054d
    jmp near ptr input_branch_0630

input_branch_054d:
    push   word ptr cs:[input_state_0637]
    push   word ptr cs:[input_replay_size]
    push   cs
    mov    ax,offset input_replay_record
    push   ax
    push   word ptr ds:[_setup_recording_file]
nosmart
    call far ptr _setup_file_read
smart
    add    sp,0ah
    or     ax,ax
    jne input_branch_056f
    jmp near ptr input_branch_061e

input_branch_056f:
    mov    ax,word ptr cs:[input_state_063b]
    mov    word ptr ds:[_setup_recording_parameter],ax
    mov    ax,word ptr cs:[input_replay_record]
    mov    word ptr ds:[_setup_recording_command],ax
    cmp    al,02dh
    je input_branch_05db
    mov    bx,0101h
    test   ah,08h
    je input_branch_058b
    xor    bl,bl

input_branch_058b:
    push   ax
    xor    ah,ah
    mov    di,ax
    shr    di,1
    shr    di,1
    shr    di,1
    mov    cl,al
    and    cl,07h
    shl    bx,cl
    not    bh
    mov    cl,byte ptr cs:[di+input_down_bits]
    and    cl,bl
    and    byte ptr cs:[di+input_down_bits],bh
    or     byte ptr cs:[di+input_down_bits],bl
    pop    ax
    cmp    al,041h
    jb input_branch_0616
    cmp    al,044h
    ja input_branch_0616
    sub    al,041h
    cmp    al,02h
    ja input_branch_05db
    and    ah,08h
    mov    cl,03h
    shr    ah,cl
    xor    ah,01h
    mov    cl,al
    mov    al,01h
    shl    ah,cl
    shl    al,cl
    not    al
    and    byte ptr ds:[_setup_recording_input_flag],al
    or     byte ptr ds:[_setup_recording_input_flag],ah

input_branch_05db:
    push   word ptr cs:[input_state_0637]
    push   word ptr cs:[input_replay_size]
    push   cs
    mov    ax,offset input_replay_record
    add    ax,04h
    push   ax
    push   word ptr ds:[_setup_recording_file]
nosmart
    call far ptr _setup_file_read
smart
    add    sp,0ah
    or     ax,ax
    je input_branch_061e
    mov    ax,word ptr cs:[input_state_063d]
    mov    word ptr ds:[_setup_recording_x],ax
    mov    word ptr ds:[_setup_recording_input_x],ax
    mov    ax,word ptr cs:[input_state_063f]
    mov    word ptr ds:[_setup_recording_y],ax
    mov    word ptr ds:[_setup_recording_input_y],ax
nosmart
    call far ptr _setup_109b_01db
smart

input_branch_0616:
    mov    word ptr ds:[_setup_recording_reset],00h
    jmp short input_branch_0630

input_branch_061e:
    mov    word ptr ds:[_setup_recording_pending],01h
    mov    ax,00h
    push   ax
nosmart
    call far ptr _setup_recording_set_mode
smart
    add    sp,02h

input_branch_0630:
    pop    di
    pop    cx
    pop    bx
    pop    ax
    ret

input_replay_size:
    db 004h,000h

input_state_0637:
    rept 2
        db 0
    endm

input_replay_record:
    rept 2
        db 0
    endm

input_state_063b:
    rept 2
        db 0
    endm

input_state_063d:
    rept 2
        db 0
    endm

input_state_063f:
    rept 2
        db 0
    endm

_setup_input_ascii_poll:
    push   cx
    push   es
    push   di
    push   si
    pushf
    call near ptr input_replay_peek
    cld
    mov    ax,cs
    mov    es,ax

input_branch_064e:
    cli
    mov    ax,word ptr cs:[input_read_index]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_0661
    cmp    ax,word ptr cs:[input_write_index]
    je input_branch_06a2

input_branch_0661:
    mov    si,ax
    mov    ax,word ptr cs:[si+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_0673
    or     ax,ax
    je input_branch_06a4

input_branch_0673:
    mov    di,offset input_filtered_keys
    mov    cx,0bh
    repne scasb
    or     cx,cx
    jne input_branch_0688
    test   ah,08h
    jne input_branch_0688
    cmp    al,07ah
    jb input_branch_06a4

input_branch_0688:
    cmp    al,041h
    jb input_branch_0693
    cmp    al,044h
    ja input_branch_0693
    add    si,04h

input_branch_0693:
    add    si,02h
    and    si,0ffh
    mov    word ptr cs:[input_read_index],si
    sti
    jmp short input_branch_064e

input_branch_06a2:
    xor    ax,ax

input_branch_06a4:
    mov    cx,word ptr cs:[input_toggle_flags]
    mov    word ptr cs:[input_cached_toggles],cx
    sti
    or     ax,ax
    je input_branch_06b8
    call near ptr input_translate_ax
    xor    ah,ah

input_branch_06b8:
    popf
    pop    si
    pop    di
    pop    es
    pop    cx
    retf

_setup_input_key_poll:
    push   cx
    push   es
    push   di
    push   si
    pushf
    call near ptr input_replay_peek
    cld
    mov    ax,cs
    mov    es,ax

input_branch_06cb:
    cli
    mov    ax,word ptr cs:[input_read_index]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_06de
    cmp    ax,word ptr cs:[input_write_index]
    je input_branch_0713

input_branch_06de:
    mov    si,ax
    mov    ax,word ptr cs:[si+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_06f0
    or     ax,ax
    je input_branch_0715

input_branch_06f0:
    mov    di,offset input_filtered_keys
    mov    cx,0bh
    repne scasb
    or     cx,cx
    jne input_branch_0704
    or     al,al
    je input_branch_0704
    cmp    al,07ah
    jb input_branch_0715

input_branch_0704:
    add    si,02h
    and    si,0ffh
    mov    word ptr cs:[input_read_index],si
    sti
    jmp short input_branch_06cb

input_branch_0713:
    xor    ax,ax

input_branch_0715:
    mov    cx,word ptr cs:[input_toggle_flags]
    mov    word ptr cs:[input_cached_toggles],cx
    sti
    or     ax,ax
    je input_branch_0727
    call near ptr input_translate_ax

input_branch_0727:
    popf
    pop    si
    pop    di
    pop    es
    pop    cx
    retf

_setup_input_ready:
    pushf
    cli
    mov    ax,word ptr cs:[input_read_index]
    xor    ax,word ptr cs:[input_write_index]
    popf
    call near ptr input_replay_peek
    retf

_setup_10d2_073d:
    push   ax
    pushf
    cli
    mov    ax,word ptr cs:[input_read_index]
    mov    word ptr cs:[input_write_index],ax
    popf
    pop    ax
    retf

input_consume_record:
    push   ds
    push   di
    mov    di,ax
    mov    ax,seg _setup_input_flags
    mov    ds,ax
    mov    ax,word ptr cs:[di+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_0763
    mov    ax,word ptr ds:[_setup_recording_command]

input_branch_0763:
    mov    word ptr ds:[_setup_recording_command],ax
    add    di,02h
    and    di,0ffh
    cmp    al,041h
    jb input_branch_07e9
    cmp    al,042h
    ja input_branch_07b1
    push   ax
    mov    ax,word ptr cs:[di+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_0785
    mov    ax,word ptr ds:[_setup_recording_x]

input_branch_0785:
    mov    word ptr ds:[_setup_recording_x],ax
    add    di,02h
    and    di,0ffh
    mov    word ptr ds:[_setup_input_click_x],ax
    mov    ax,word ptr cs:[di+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_07a1
    mov    ax,word ptr ds:[_setup_recording_y]

input_branch_07a1:
    mov    word ptr ds:[_setup_recording_y],ax
    add    di,02h
    and    di,0ffh
    mov    word ptr ds:[_setup_input_click_y],ax
    pop    ax
    jmp short input_branch_07e9

input_branch_07b1:
    cmp    al,044h
    ja input_branch_07e9
    push   ax
    mov    ax,word ptr cs:[di+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_07c5
    mov    ax,word ptr ds:[_setup_recording_x]

input_branch_07c5:
    mov    word ptr ds:[_setup_recording_x],ax
    add    di,02h
    and    di,0ffh
    mov    ax,word ptr cs:[di+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_07de
    mov    ax,word ptr ds:[_setup_recording_y]

input_branch_07de:
    mov    word ptr ds:[_setup_recording_y],ax
    add    di,02h
    and    di,0ffh
    pop    ax

input_branch_07e9:
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_07f5
    mov    word ptr cs:[input_read_index],di

input_branch_07f5:
    pop    di
    pop    ds
    ret

_setup_key_read:
    push   bx
    push   cx
    push   es
    push   di
    push   ds
    cld
    mov    ax,cs
    mov    es,ax

input_branch_0802:
    cli
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_0818
    mov    ax,word ptr cs:[input_read_index]
    cmp    ax,word ptr cs:[input_write_index]
    jne input_branch_0818
    sti
    jmp short input_branch_0802

input_branch_0818:
    call near ptr input_consume_record
    mov    cx,word ptr cs:[input_toggle_flags]
    mov    word ptr cs:[input_cached_toggles],cx
    sti
    mov    di,offset input_filtered_keys
    mov    cx,0bh
    repne scasb
    or     cx,cx
    jne input_branch_0802
    test   ah,08h
    jne input_branch_0802
    cmp    al,07ah
    jae input_branch_0802
    call near ptr input_translate_ax
    call near ptr input_replay_advance
    xor    ah,ah
    pop    ds
    pop    di
    pop    es
    pop    cx
    pop    bx
    retf

_setup_input_key_read:
    push   bx
    push   cx
    push   es
    push   di
    push   ds
    cld
    mov    ax,cs
    mov    es,ax
    mov    ds,ax

input_branch_0855:
    cli
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_086b
    mov    ax,word ptr cs:[input_read_index]
    cmp    ax,word ptr cs:[input_write_index]
    jne input_branch_086b
    sti
    jmp short input_branch_0855

input_branch_086b:
    call near ptr input_consume_record
    mov    cx,word ptr cs:[input_toggle_flags]
    mov    word ptr cs:[input_cached_toggles],cx
    sti
    mov    di,offset input_filtered_keys
    mov    cx,0bh
    repne scasb
    or     cx,cx
    jne input_branch_0855
    cmp    al,07ah
    jae input_branch_0855
    call near ptr input_translate_ax
    call near ptr input_replay_advance
    pop    ds
    pop    di
    pop    es
    pop    cx
    pop    bx
    retf

_setup_input_peek:
    cli
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_08ab
    mov    ax,word ptr cs:[input_read_index]
    cmp    ax,word ptr cs:[input_write_index]
    jne input_branch_08ab
    sti
    jmp short _setup_input_peek

input_branch_08ab:
    call near ptr input_consume_record
    sti
    call near ptr input_replay_advance
    retf

_setup_input_key_down:
    push   bp
    mov    bp,sp
    push   bx
    push   cx
    push   di
    push   ds
    call near ptr input_replay_peek
    push   word ptr [bp+06h]
    push   cs
    call near ptr _setup_input_remap
    add    sp,02h
    xor    ah,ah
    mov    di,ax
    mov    cl,03h
    shr    di,cl
    mov    cl,al
    and    cl,07h
    mov    al,01h
    shl    al,cl
    and    al,byte ptr cs:[di+input_down_bits]
    pop    ds
    pop    di
    pop    cx
    pop    bx
    pop    bp
    retf

input_modifiers_ax:
    push   bx
    push   cx
    push   di
    mov    bx,ax
    push   ax
    push   cs
    call near ptr _setup_input_key_down
    add    sp,02h
    cmp    ax,00h
    je input_branch_0969
    mov    ax,bx
    xor    ah,ah
    mov    di,ax
    shr    di,1
    shr    di,1
    shr    di,1
    mov    ch,01h
    mov    cl,al
    and    cl,07h
    shl    ch,cl
    test   byte ptr cs:[input_down_control_alt_bits],04h
    jne input_branch_091a
    test   byte ptr cs:[input_down_right_control_bits],01h
    je input_branch_091d

input_branch_091a:
    or     ah,02h

input_branch_091d:
    test   byte ptr cs:[input_down_control_alt_bits],050h
    je input_branch_0928
    or     ah,04h

input_branch_0928:
    test   byte ptr cs:[input_down_shift_bits],010h
    jne input_branch_0938
    test   byte ptr cs:[input_down_control_alt_bits],02h
    je input_branch_093b

input_branch_0938:
    or     ah,01h

input_branch_093b:
    test   word ptr cs:[input_toggle_flags],01h
    je input_branch_094e
    test   byte ptr cs:[di+input_control_keys],ch
    je input_branch_094e
    xor    ah,01h

input_branch_094e:
    test   word ptr cs:[input_toggle_flags],02h
    je input_branch_0961
    test   byte ptr cs:[di+input_numlock_keys],ch
    je input_branch_0961
    xor    ah,01h

input_branch_0961:
    mov    al,0ffh
    cmp    ah,bh
    je input_branch_0969
    xor    ax,ax

input_branch_0969:
    or     ax,ax
    pop    di
    pop    cx
    pop    bx
    retf

_setup_10d2_096f:
    push   ax
    push   bx
    push   dx
    push   ds
    push   es
    mov    ax,040h
    mov    es,ax
    mov    al,es:017h
    test   al,040h
    je input_branch_0987
    or     word ptr cs:[input_toggle_flags],01h

input_branch_0987:
    test   al,020h
    je input_branch_0991
    or     word ptr cs:[input_toggle_flags],02h

input_branch_0991:
    test   al,02h
    je input_branch_099b
    or     byte ptr cs:[input_down_shift_bits],010h

input_branch_099b:
    and    al,01h
    shl    al,1
    mov    ah,al
    mov    al,es:018h
    shl    al,1
    shl    al,1
    and    al,0ch
    or     ah,al
    mov    al,es:096h
    test   al,08h
    je input_branch_09b8
    or     ah,040h

input_branch_09b8:
    mov    byte ptr cs:[input_down_control_alt_bits],ah
    test   al,04h
    je input_branch_09c7
    or     byte ptr cs:[input_down_right_control_bits],01h

input_branch_09c7:
    test   al,02h
    je input_branch_09d1
    mov    byte ptr cs:[input_extended_prefix],01h

input_branch_09d1:
    test   al,01h
    je input_branch_09db
    mov    byte ptr cs:[input_pause_prefix],02h

input_branch_09db:
    mov    ax,03509h
    int    021h
    mov    word ptr cs:[input_old_irq9],bx
    mov    word ptr cs:[input_state_0258],es
    mov    bx,cs
    mov    ds,bx
    mov    dx,offset _setup_input_irq9
    mov    ax,02509h
    int    021h
    mov    ax,03523h
    int    021h
    mov    word ptr cs:[input_old_ctrl_c],bx
    mov    word ptr cs:[input_state_025c],es
    mov    bx,cs
    mov    ds,bx
    mov    dx,offset _setup_input_ctrl_c
    mov    ax,02523h
    int    021h
    pop    es
    pop    ds
    pop    dx
    pop    bx
    pop    ax
    retf

_setup_input_enqueue:
    push   bp
    mov    bp,sp
    push   si
    push   bx
    mov    ax,word ptr cs:[input_write_index]
    mov    si,ax
    add    ax,02h
    and    ax,0ffh
    cmp    word ptr cs:[input_read_index],ax
    je input_branch_0a41
    mov    bx,word ptr [bp+06h]
    mov    word ptr cs:[si+input_ring],bx
    mov    word ptr cs:[input_write_index],ax
    xor    ax,ax
    pop    bx
    pop    si
    pop    bp
    retf

input_branch_0a41:
    mov    ax,01h
    pop    bx
    pop    si
    pop    bp
    retf

_setup_10d2_0a48:
    push   bp
    mov    bp,sp
    sub    sp,04h
    push   ax
    push   bx
    push   cx
    push   dx
    push   es
    push   di
    push   ds
    push   si
    pushf
    cli
    mov    ax,seg _setup_input_flags
    mov    ds,ax
    mov    ax,word ptr ds:[_setup_input_flags]
    mov    word ptr cs:[input_cached_flags],ax
    mov    ax,word ptr ds:[_setup_recording_input_x]
    mov    word ptr cs:[input_mouse_x],ax
    mov    ax,word ptr ds:[_setup_recording_input_y]
    mov    word ptr cs:[input_mouse_y],ax
    cmp    byte ptr ds:[_setup_recording_mode],01h
    jne input_branch_0a88
    mov    word ptr [bp-04h],04h
    cmp    byte ptr ds:[_setup_file_activity],00h
    je input_branch_0a88
    jmp near ptr input_branch_0d38

input_branch_0a88:
    mov    ax,word ptr [bp+06h]
    or     ax,ax
    jne input_branch_0ad4
    jmp near ptr input_branch_0d38

input_mouse_state:
    rept 2
        db 0
    endm

input_state_0a94:
    rept 2
        db 0
    endm

input_mouse_x:
    rept 2
        db 0
    endm

input_mouse_y:
    rept 2
        db 0
    endm

input_motion_deltas:
; Signed (dx,dy) pairs for internal directional keys.
    db 0ffh,0ffh,0ffh,000h,0ffh,001h,000h,000h,000h,000h,000h,0ffh,000h,000h,000h,001h
    db 000h,000h,000h,000h,001h,0ffh,001h,000h,001h,001h

input_motion_directions:
; 4x4 direction lookup used by absolute motion mode.
    db 008h,000h,002h,000h,008h,000h,006h,000h,004h,000h,003h,000h,008h,000h,005h,000h
    db 008h,000h,008h,000h,008h,000h,008h,000h,000h,000h,001h,000h,008h,000h,007h,000h

input_branch_0ad4:
    push   ds
    pop    es
    push   cs
    pop    ds
    test   word ptr cs:[input_cached_flags],01000h
    jne input_branch_0ae4
    jmp near ptr input_branch_0c3e

input_branch_0ae4:
    test   ah,04h
    je input_branch_0aec
    jmp near ptr input_branch_0c3e

input_branch_0aec:
    test   word ptr cs:[input_cached_flags],02000h
    je input_branch_0b01
    cmp    al,02bh
    je input_branch_0b05
    cmp    al,03dh
    je input_branch_0b05
    cmp    al,06ch
    je input_branch_0b05

input_branch_0b01:
    cmp    al,063h
    jne input_branch_0b1e

input_branch_0b05:
    mov    al,041h
    or     byte ptr es:[_setup_recording_input_flag],01h
    test   ah,08h
    jne input_branch_0b15
    jmp near ptr input_branch_0c39

input_branch_0b15:
    and    byte ptr es:[_setup_recording_input_flag],0feh
    jmp near ptr input_branch_0c39

input_branch_0b1e:
    cmp    al,068h
    jne input_branch_0b3b
    mov    al,042h
    or     byte ptr es:[_setup_recording_input_flag],02h
    test   ah,08h
    jne input_branch_0b32
    jmp near ptr input_branch_0c39

input_branch_0b32:
    and    byte ptr es:[_setup_recording_input_flag],0fdh
    jmp near ptr input_branch_0c39

input_branch_0b3b:
    test   ah,08h
    je input_branch_0b43
    jmp near ptr input_branch_0c3e

input_branch_0b43:
    cmp    al,061h
    je input_branch_0b68
    cmp    al,05bh
    jae input_branch_0b4e
    jmp near ptr input_branch_0c3e

input_branch_0b4e:
    cmp    al,067h
    jbe input_branch_0b55
    jmp near ptr input_branch_0c3e

input_branch_0b55:
    cmp    al,05dh
    jbe input_branch_0b68
    cmp    al,065h
    jae input_branch_0b68
    cmp    al,060h
    je input_branch_0b68
    cmp    al,062h
    je input_branch_0b68
    jmp near ptr input_branch_0c3e

input_branch_0b68:
    mov    ch,ah
    xor    ah,ah
    sub    al,05bh
    mov    bx,ax
    shl    bx,1
    add    bx,0a9ah
    mov    ax,word ptr [bx]
    mov    bl,ah
    cbw
    xchg   bx,ax
    cbw
    xchg   bx,ax
    test   ch,02h
    jne input_branch_0ba6
    mov    dx,01h
    test   ch,01h
    je input_branch_0b8e
    add    dx,03h

input_branch_0b8e:
    add    bx,dx
    mov    bl,byte ptr cs:[bx+input_motion_scale]
    xchg   bx,ax
    cbw
    xchg   bx,ax
    xchg bx,dx
    add    bx,ax
    mov    al,byte ptr cs:[bx+input_motion_scale]
    cbw
    xchg bx,dx
    jmp short input_branch_0bdb

input_branch_0ba6:
    and    bx,03h
    and    ax,03h
    shl    bx,1
    shl    bx,1
    or     bx,ax
    shl    bx,1
    mov    bx,word ptr cs:[bx+input_motion_directions]
    shl    bx,1
    shl    bx,1
    mov    ax,word ptr cs:[bx+input_state_0008]
    mov    bx,word ptr cs:[bx+input_state_000a]
    mov    word ptr cs:[input_mouse_x],ax
    mov    word ptr cs:[input_mouse_y],bx
    mov    ax,word ptr cs:[input_mouse_x]
    mov    bx,word ptr cs:[input_mouse_y]
    jmp short input_branch_0c10

input_branch_0bdb:
    add    word ptr cs:[input_mouse_x],ax
    jns input_branch_0be8
    xor    ax,ax
    mov    word ptr cs:[input_mouse_x],ax

input_branch_0be8:
    add    word ptr cs:[input_mouse_y],bx
    jns input_branch_0bf6
    xor    bx,bx
    mov    word ptr cs:[input_mouse_y],bx

input_branch_0bf6:
    mov    ax,word ptr cs:[input_mouse_x]
    mov    bx,word ptr cs:[input_mouse_y]
    cmp    ax,013fh
    jle input_branch_0c07
    mov    ax,013fh

input_branch_0c07:
    cmp    bx,0c7h
    jle input_branch_0c10
    mov    bx,0c7h

input_branch_0c10:
    mov    word ptr cs:[input_mouse_x],ax
    mov    word ptr cs:[input_mouse_y],bx
    mov    cx,seg _setup_input_flags
    mov    ds,cx
    mov    word ptr ds:[_setup_recording_input_x],ax
    mov    word ptr ds:[_setup_recording_input_y],bx
    cmp    word ptr ds:[_setup_input_mouse_hidden],00h
    jne input_branch_0c36
nosmart
    call far ptr _setup_1235_0008
smart
nosmart
    call far ptr _setup_1235_0068
smart

input_branch_0c36:
    mov    ax,02dh

input_branch_0c39:
    push   cs
    pop    ds
    mov    word ptr [bp+06h],ax

input_branch_0c3e:
    mov    si,word ptr cs:[input_write_index]
    mov    word ptr [bp-02h],si
    mov    di,word ptr cs:[input_read_index]
    push   ax
    push   cs
    call near ptr _setup_input_enqueue
    add    sp,02h
    or     ax,ax
    jne input_branch_0c68
    mov    ax,word ptr [bp+06h]
    cmp    al,02dh
    je input_branch_0c6b
    cmp    al,041h
    je input_branch_0c6b
    cmp    al,042h
    je input_branch_0c6b
    jmp short input_branch_0c93

input_branch_0c68:
    jmp near ptr input_branch_0d2f

input_branch_0c6b:
    push   word ptr cs:[input_mouse_x]
    push   cs
    call near ptr _setup_input_enqueue
    add    sp,02h
    or     ax,ax
    jne input_branch_0c68
    add    word ptr [bp-04h],02h
    push   word ptr cs:[input_mouse_y]
    push   cs
    call near ptr _setup_input_enqueue
    add    sp,02h
    or     ax,ax
    jne input_branch_0c68
    add    word ptr [bp-04h],02h

input_branch_0c93:
    mov    bx,0101h
    mov    ax,word ptr [bp+06h]
    cmp    al,02dh
    je input_branch_0cb9
    cmp    al,07fh
    je input_branch_0cb9
    test   ah,08h
    je input_branch_0cbe
    xor    bl,bl
    test   word ptr cs:[input_cached_flags],0800h
    jne input_branch_0cbe
    cmp    al,041h
    je input_branch_0cbe
    cmp    al,042h
    je input_branch_0cbe

input_branch_0cb9:
    mov    word ptr cs:[input_write_index],si

input_branch_0cbe:
    mov    di,ax
    and    di,07fh
    mov    cl,03h
    shr    di,cl
    mov    cl,al
    and    cl,07h
    shl    bx,cl
    not    bh
    test   byte ptr cs:[di+input_down_bits],bl
    je input_branch_0ce5
    test   word ptr cs:[input_cached_flags],01h
    jne input_branch_0ce5
    mov    word ptr cs:[input_write_index],si

input_branch_0ce5:
    and    byte ptr cs:[di+input_down_bits],bh
    or     byte ptr cs:[di+input_down_bits],bl
    mov    ax,seg _setup_input_flags
    mov    ds,ax
    cmp    byte ptr ds:[_setup_recording_mode],01h
    jne input_branch_0d2a
    mov    ax,word ptr [bp+06h]
    cmp    al,07dh
    je input_branch_0d2a
    mov    word ptr cs:[input_mouse_state],ax
    mov    ax,word ptr ds:[_setup_recording_reset]
    mov    word ptr cs:[input_state_0a94],ax
    xor    cx,cx
    push   cx
    push   word ptr [bp-04h]
    push   cs
    mov    bx,0a92h
    push   bx
    push   word ptr ds:[_setup_recording_file]
nosmart
    call far ptr _setup_file_write
smart
    add    sp,0ah
    mov    word ptr ds:[_setup_recording_reset],00h

input_branch_0d2a:
    mov    ax,01h
    jmp short input_branch_0d38

input_branch_0d2f:
    mov    ax,word ptr [bp-02h]
    mov    word ptr cs:[input_write_index],ax
    xor    ax,ax

input_branch_0d38:
    popf
    pop    si
    pop    ds
    pop    di
    pop    es
    pop    dx
    pop    cx
    pop    bx
    pop    ax
    mov    sp,bp
    pop    bp
    retf

_setup_input_irq9:
    push   ax
    push   bx
    push   cx
    push   di
    push   ds
    push   dx
    push   es
    push   si
    cld
    and    word ptr cs:[input_toggle_flags],0fffch
    mov    ax,040h
    mov    es,ax
    test   byte ptr es:017h,040h
    je input_branch_0d67
    or     word ptr cs:[input_toggle_flags],01h

input_branch_0d67:
    test   byte ptr es:017h,020h
    je input_branch_0d75
    or     word ptr cs:[input_toggle_flags],02h

input_branch_0d75:
    mov    byte ptr cs:[input_padding],01h
    test   byte ptr es:096h,010h
    jne input_branch_0d89
    mov    byte ptr cs:[input_padding],00h

input_branch_0d89:
    mov    ax,seg _setup_input_flags
    mov    ds,ax
    mov    dx,word ptr ds:[_setup_input_flags]
    mov    word ptr cs:[input_cached_flags],dx
    mov    ax,cs
    mov    ds,ax
    mov    es,ax
    cld
    xor    ah,ah
    mov    bx,0101h
    in     al,060h
    mov    bx,word ptr cs:[input_scan_history_index]
    mov    byte ptr cs:[bx+input_scan_history],al
    inc    bx
    and    bx,0fh
    mov    word ptr cs:[input_scan_history_index],bx
    mov    bx,0101h
    cmp    al,0e1h
    jne input_branch_0dc5
    mov    byte ptr cs:[input_pause_prefix],03h

input_branch_0dc5:
    cmp    byte ptr cs:[input_pause_prefix],00h
    je input_branch_0dde
    dec    byte ptr cs:[input_pause_prefix]
    test   dx,080h
    je input_branch_0ddb
    jmp near ptr input_branch_0f3a

input_branch_0ddb:
    jmp near ptr input_branch_0f4c

input_branch_0dde:
    cmp    al,0e0h
    jne input_branch_0deb
    mov    byte ptr cs:[input_extended_prefix],01h
    jmp near ptr input_branch_0f3a

input_branch_0deb:
    test   al,080h
    je input_branch_0df6
    xor    bl,bl
    and    al,07fh
    or     ah,08h

input_branch_0df6:
    cmp    byte ptr cs:[input_extended_prefix],00h
    je input_branch_0e24
    mov    byte ptr cs:[input_extended_prefix],00h
    mov    byte ptr cs:[input_ctrl_c_state],01h
    mov    di,07ch
    mov    cx,010h
    repne scasb
    jcxz input_branch_0e16
    jmp short input_branch_0e19

input_branch_0e16:
    jmp near ptr input_branch_0f4c

input_branch_0e19:
    mov    al,byte ptr [di+0fh]
    mov    byte ptr cs:[input_ctrl_c_state],00h
    jmp short input_branch_0e36

input_branch_0e24:
    cmp    al,07ah
    jne input_branch_0e2c
    mov    al,080h
    jmp short input_branch_0e36

input_branch_0e2c:
    mov    di,ax
    and    di,07fh
    mov    al,byte ptr cs:[di+input_scan_to_key]

input_branch_0e36:
    test   byte ptr cs:[input_down_right_control_bits],01h
    jne input_branch_0e5b
    test   byte ptr cs:[input_down_control_alt_bits],04h
    je input_branch_0e5e
    cmp    al,05ah
    jne input_branch_0e5b
    cmp    byte ptr cs:[input_padding],01h
    je input_branch_0e5b
    test   dx,080h
    jne input_branch_0e5b
    jmp near ptr input_branch_0f4c

input_branch_0e5b:
    or     ah,02h

input_branch_0e5e:
    test   byte ptr cs:[input_down_control_alt_bits],050h
    je input_branch_0e69
    or     ah,04h

input_branch_0e69:
    push   ax
    mov    ax,seg _setup_input_flags
    mov    ds,ax
    push   cs
    call near ptr _setup_input_remap
    add    sp,02h
    push   cs
    pop    ds
    test   byte ptr cs:[input_down_shift_bits],010h
    jne input_branch_0e88
    test   byte ptr cs:[input_down_control_alt_bits],02h
    je input_branch_0e8b

input_branch_0e88:
    or     ah,01h

input_branch_0e8b:
    mov    di,ax
    and    di,07fh
    shr    di,1
    shr    di,1
    shr    di,1
    mov    bx,ax
    and    bx,07fh
    and    bl,07h
    mov    ch,byte ptr cs:[bx+input_bit_masks]
    test   word ptr cs:[input_toggle_flags],01h
    je input_branch_0eb6
    test   byte ptr cs:[di+input_control_keys],ch
    je input_branch_0eb6
    xor    ah,01h

input_branch_0eb6:
    test   word ptr cs:[input_toggle_flags],02h
    je input_branch_0ec9
    test   byte ptr cs:[di+input_numlock_keys],ch
    je input_branch_0ec9
    xor    ah,01h

input_branch_0ec9:
    mov    byte ptr cs:[input_last_modifiers],ah
    cmp    ax,0668h
    je input_branch_0f3a
    cmp    ax,064ch
    je input_branch_0f3a
    cmp    ax,0420h
    jne input_branch_0ee9
    push   ax
    mov    ax,word ptr ds:[_setup_input_debug_a]
    xor    ax,01h
    push   ax
    add    sp,02h
    pop    ax

input_branch_0ee9:
    cmp    ax,0434h
    jne input_branch_0efa
    push   ax
    mov    ax,word ptr ds:[_setup_input_debug_b]
    xor    ax,01h
    push   ax
    add    sp,02h
    pop    ax

input_branch_0efa:
    push   ax
    push   cs
    call near ptr _setup_10d2_0a48
    pop    ax
    cmp    al,06eh
    jne input_branch_0f13
    cmp    word ptr cs:[input_state_007a],00h
    je input_branch_0f13
    push   ax
    call   Dword ptr cs:[input_escape_callback]
    pop    ax

input_branch_0f13:
    mov    di,offset input_filtered_keys
    mov    cx,0ah
    repne scasb
    or     cx,cx
    jne input_branch_0f3a
    mov    di,offset input_special_keys
    mov    cx,022h
    shr    cx,1
    repne scasw
    jcxz input_branch_0f34
    mov    bx,word ptr [di+020h]
    and    bx,dx
    je input_branch_0f34
    jmp short input_branch_0f3a

input_branch_0f34:
    test   dx,04h
    je input_branch_0f4c

input_branch_0f3a:
    pop    si
    pop    es
    pop    dx
    pop    ds
    pop    di
    pop    cx
    pop    bx
    pop    ax
    inc    word ptr cs:[input_irq_chain_count]
    jmp    Dword ptr cs:[input_old_irq9]

input_branch_0f4c:
    in     al,061h
    mov    ah,al
    or     al,080h
    out    061h,al
    xchg ah,al
    out    061h,al
    mov    ax,040h
    mov    es,ax
    mov    al,es:096h
    and    al,0fdh
    mov    es:096h,al
    mov    al,020h
    out    020h,al
    pop    si
    pop    es
    pop    dx
    pop    ds
    pop    di
    pop    cx
    pop    bx
    pop    ax
    iret

input_ctrl_c_state:
    rept 3
        db 0
    endm

_setup_input_ctrl_c:
    iret

_setup_10d2_0f78:
    push   ax
    push   dx
    push   ds
    lds    dx,Dword ptr cs:[input_old_ctrl_c]
    mov    ax,02523h
    int    021h
    lds    dx,Dword ptr cs:[input_old_irq9]
    mov    ax,02509h
    int    021h
    pop    ds
    pop    dx
    pop    ax
    retf
INPUT_TEXT ends
end
