; The keyboard and the input queue: the interrupt that turns scan codes into
; key words, the queue of key and mouse button events, the routines that read
; it, the translation of a key into a character, moving the pointer with the
; keypad, and the recording and replay of input.
;
; Segment 10D2, 0002..0F92. The same source as
; src/dune2/engine/input/keyboard.asm: apart from addresses the bytes are
; equal. That file has names for the labels that are only offsets here. SETUP
; reads its keys with setup_key_read; the recording, the replay and the keypad
; as a mouse are not used.
;
; THE KEY WORD. All events are one word: the key number in the low byte, what
; was held with it in the high byte.
;   00FFh  key number (below)
;   0100h  Shift; reversed by Caps Lock for a letter and by Num Lock for a
;          digit of the keypad
;   0200h  either Ctrl key
;   0400h  either Alt key
;   0800h  the key or button was let go
;   8000h  never set here; setup_input_translate gives 0 for a word that has it
; A mouse button follows the same form: 0041h is the left button going down,
; 0841h the same button going up.
;
; KEY NUMBERS name the place of a key on the keyboard, not a scan code and not
; a character. The left column is the number of the first key.
;   01h  ` 1 2 3 4 5 6 7 8 9 0 - =     0Fh  Backspace
;   10h  Tab q w e r t y u i o p [ ] \ (1Dh)
;   1Eh  Caps Lock, a s d f g h j k l ; ' (29h)      2Bh  Enter
;   2Ch  left Shift     2Eh  z x c v b n m , . / (37h)
;   39h  right Shift    3Ah  left Ctrl    3Ch  left Alt   3Dh  Space
;   3Eh  right Alt      40h  right Ctrl
;   4Bh  Insert     4Ch  Delete   4Fh  Left    50h  Home   51h  End
;   53h  Up         54h  Down     55h  Page Up 56h  Page Down
;   59h  Right
;   5Ah  Num Lock   keypad: 5Bh 7   5Ch 4   5Dh 1   5Fh /   60h 8
;        61h 5   62h 2   63h 0   64h *   65h 9   66h 6   67h 3   68h .
;        69h -   6Ah +   6Ch Enter
;   6Eh  Escape     70h..7Bh  F1..F12
;   7Ch  Print Screen   7Dh  Scroll Lock
; Numbers that are no key:
;   2Dh  KEY_NONE, no key, only a place of the pointer
;   41h  the left mouse button       42h  the right mouse button
;   43h, 44h  read like buttons, but no code makes them
;   7Fh  KEY_UNKNOWN, a scan code without a key
;   80h  the byte FAh, with which the keyboard answers
; In the queue 41h and 42h are followed by two more words, the x and y of the
; pointer at the time of the event.
;
; THE OPTION BITS, setup_input_flags at DS:0F60 (setup_10d2_04ad sets,
; setup_10d2_04e9 clears). They start as 0011h.
;   0001h  INPUT_REPEATS, queue the repeats of a held key too
;   0002h  INPUT_ENHANCED_KEYS, leave the keys only an enhanced keyboard has
;          as they are
;   0004h  INPUT_KEYS_TO_BIOS, give every key but Pause to the BIOS as well
;   0800h  INPUT_RELEASES, queue keys let go too, not only keys pressed
;          (buttons always do both)
;   1000h  INPUT_KEYPAD_MOUSE, the keypad moves the pointer, keypad 0 and .
;          are the buttons; mouse.asm then reports no buttons
;   2000h  INPUT_ENTER_CLICKS, with 1000h: Enter, Space and keypad Enter are
;          the left button too
;   0200h  INPUT_KEYPAD_CURSOR, the keypad gives cursor codes whatever Num
;          Lock says (but see input_translate_ax)
;   the others pass one group of keys to the BIOS:
;   0008h  Ctrl+S                0010h  Ctrl+Alt with - or +
;   0020h  Ctrl+C                0040h  Scroll Lock
;   0080h  Pause, Ctrl+Num Lock  0100h  no effect, see input_special_keys
;   0400h  Alt+Tab, Alt+Escape, Ctrl+Escape
;
; Main data, all but the first two lines in the code segment
;   DS:0F60 to 0F6D     option bits, recording mode (0 off, 1 record, 2
;                       replay), file of the recording, and one record of it:
;                       key word, ticks, x, y, and a mark for the end
;   DS:0F5C, 0F5E       the switches for sound effects and music
;   input_ring          the queue, 128 words; two byte offsets read and write
;                       it, equal when empty
;   input_down_bits     one bit for each key number, held down
;   input_toggle_flags  Caps Lock and Num Lock
;
; How the routines relate
;   in      setup_input_irq9 and the mouse callback (mouse.asm) hand a key
;           word to setup_10d2_0a48; that moves the pointer, or queues the
;           word with setup_input_enqueue, keeps the down bits and writes the
;           recording.
;   out     look without waiting: setup_input_ascii_poll, setup_input_key_poll,
;           setup_input_ready. Take, waiting if need be: setup_key_read
;           (character), setup_input_key_read (character and modifiers),
;           setup_input_peek (key word as it is). setup_input_key_down asks for
;           a key held now.
;   replay  input_replay_peek puts the key of the recording into the queue
;           when its time has come, input_replay_advance reads the next one.
;
; The direction flag is cleared before each string instruction, except in
; setup_input_remap, which takes it clear from its caller.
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

; [10D2:0002] Pixels the pointer goes for one press of a keypad key, by
; direction -1, 0, 1: three bytes plain, three with Shift.
input_motion_scale:
    db 0ffh,000h,001h,0f0h,000h,010h

; [10D2:0008] Where Ctrl with a keypad key puts the pointer: x and y for each
; of the eight directions, clockwise from up, and the centre.
input_state_0008:
    db 0a0h,000h

input_state_000a:
    db 000h,000h,03fh,001h,000h,000h,03fh,001h,045h,000h,03fh,001h,089h,000h,0a0h,000h
    db 089h,000h,000h,000h,089h,000h,000h,000h,045h,000h,000h,000h,000h,000h,0a0h,000h
    db 045h,000h

; [10D2:002C] Bit n of a byte.
input_bit_masks:
    db 001h,002h,004h,008h,010h,020h,040h,080h

; [10D2:0034] 17 key words the interrupt passes to the BIOS as well when an
; option bit is set (low byte first), and the 17 option bits: Ctrl+S, with
; Shift; Ctrl+Alt+-, Ctrl+Alt+Shift+=; Ctrl+Alt+keypad +, -; Ctrl+C, with
; Shift; Scroll Lock, with Shift; Ctrl+Num Lock, with Shift; Ctrl+key 00h;
; Alt+Tab; Alt+Escape, Ctrl+Escape; Print Screen.
; DEFECT: the search takes a hit on the last word for no hit, so the bit 0100h
; of Print Screen has no effect; and key 00h, with 0100h too, is never made.
input_special_keys:
    db 020h,002h,020h,003h,00ch,006h,00dh,007h,06ah,006h,069h,006h,030h,002h,030h,003h
    db 07dh,000h,07dh,001h,05ah,002h,05ah,003h,000h,002h,010h,004h,06eh,004h,06eh,002h
    db 07ch,000h

; [10D2:0056] The option bit for each of them, two words to a line of the
; table above.
input_special_masks:
    db 008h,000h,008h,000h,010h,000h,010h,000h,010h,000h,010h,000h,020h,000h,020h,000h
    db 040h,000h,040h,000h,080h,000h,080h,000h,000h,001h,000h,004h,000h,004h,000h,004h
    db 000h,001h

; [10D2:0078] Far pointer to a routine the interrupt calls for Escape, pressed
; or let go; none while the segment is 0. No code of the program sets it.
input_escape_callback:
    rept 2
        db 0
    endm

input_state_007a:
    rept 2
        db 0
    endm

; [10D2:007C] The keys only an enhanced keyboard has, three tables side by
; side: the scan code behind E0h, the key number, and the key of the older
; keyboard in the same role.
; DEFECT: a hit on the last column counts as no hit; it is Ctrl+Break, whose
; code E0h 46h is swallowed for that reason.
;   columns: right Alt, right Ctrl, Insert, Delete, Left, Home, End, Up;
;            Down, Page Up, Page Down, Right, keypad /, keypad Enter,
;            Print Screen, Ctrl+Break
input_extended_scans:
    db 038h,01dh,052h,053h,04bh,047h,04fh,048h,050h,049h,051h,04dh,035h,01ch,037h,046h

input_remap_scans:
    db 03eh,040h,04bh,04ch,04fh,050h,051h,053h,054h,055h,056h,059h,05fh,06ch,07ch,000h

input_remap_keys:
    db 03ch,03ah,063h,068h,05ch,05bh,05dh,060h,062h,065h,067h,066h,037h,02bh,07ch,000h

; [10D2:00AC] 1: the BIOS reports an enhanced keyboard. It must follow the
; table: setup_input_remap counts back from here.
input_padding:
    rept 1
        db 0
    endm

; [10D2:00AD] The queue: 128 words, then the byte offsets at which the next
; word is read and written. One word always stays free.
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

; [10D2:01B1] A copy of setup_input_flags, taken when a routine starts; the
; lock state, brought up to date by the interrupt; the copy of it that the
; translation uses, taken by the routines that poll or read a character.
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

; [10D2:01B7] Scan code 00h..58h to key number. ORIGINAL: a higher code is not
; refused; it reads the tables behind.
input_scan_to_key:
    db 07fh,06eh,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00fh,010h
    db 011h,012h,013h,014h,015h,016h,017h,018h,019h,01ah,01bh,01ch,02bh,03ah,01fh,020h
    db 021h,022h,023h,024h,025h,026h,027h,028h,029h,001h,02ch,01dh,02eh,02fh,030h,031h
    db 032h,033h,034h,035h,036h,037h,039h,064h,03ch,03dh,01eh,070h,071h,072h,073h,074h
    db 075h,076h,077h,078h,079h,05ah,07dh,05bh,060h,065h,069h,05ch,061h,066h,06ah,05dh
    db 062h,067h,063h,068h,07fh,07fh,07fh,07ah,07bh

; [10D2:0210] One bit for each key number: the 26 letters. Caps Lock reverses
; Shift for them, and Ctrl makes control codes of them.
input_control_keys:
    db 000h,000h,0feh,087h,0ffh,0c0h,01fh,000h,000h,000h,000h,000h,000h,000h,000h,000h

; [10D2:0220] The same for the digits and the point of the keypad, for which
; Num Lock reverses Shift.
input_numlock_keys:
    db 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,038h,0efh,001h,000h,000h

; [10D2:0230] One bit for each key number, set while the key or button is held
; down. The bytes with names of their own hold the Shift, Ctrl and Alt keys.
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

; [10D2:0240] The last 16 scan codes, the count of interrupts passed on, and
; the place of the next scan code. Written only, never read, but for the place
; itself.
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

; [10D2:0254] 1: the scan code before was E0h.
input_extended_prefix:
    rept 1
        db 0
    endm

; [10D2:0255] Bytes of a Pause sequence (E1h) still to come.
input_pause_prefix:
    rept 1
        db 0
    endm

; [10D2:0256] The vectors of interrupts 9 and 23h before the start.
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

; [10D2:025E] Keys that are not events of their own: Caps Lock, left and right
; Shift, left Ctrl, left and right Alt, right Ctrl, Num Lock and the answer
; byte of the keyboard. The reading routines, all but setup_input_peek, pass
; over them, and the interrupt always gives them to the BIOS. The searches
; take a hit on the last byte for no hit; a search for 80h ends at the first.
input_filtered_keys:
    db 01eh,02ch,039h,03ah,03ch,03eh,040h,05ah,080h,080h,080h

; [10D2:0269] High byte of the last key word made. Written only.
input_last_modifiers:
    rept 1
        db 0
    endm

; [10D2:026A] near; key word in AX, its character in AX. AL is the character,
; or for a key without one 256 minus the second byte the BIOS gives for it
; (Alt+F1..F10 98h down, Ctrl A2h down, Shift ACh down, plain C5h down); a key
; with neither gives its number with bit 7 set, the keys 41h..4Ah their number
; plus 85h, which is C6h for the left button. AH stays as it was. For a key
; let go, or a word with bit 8000h, AX is 0. Keeps the other registers.
;
; DEFECT: it reads the option bits through DS after it has loaded DS with CS,
; so it gets 2400h, the word at 10D2:0F60, which is code of setup_input_irq9,
; and not setup_input_flags; INPUT_KEYPAD_CURSOR is not seen here.
; DEFECT: with Num Lock on, a key 4Bh..59h (the cursor keys of an enhanced
; keyboard, when INPUT_ENHANCED_KEYS leaves them as they are) is looked up
; 0Fh..01h bytes in front of a table with an index that wraps at 256, so its
; character is a byte of the code further down.
input_translate_ax:
    ; A key let go, or a word with bit 8000h, has no character.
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
    ; Copy the option bits, then sort by key number: Escape, the keys with a
    ; character table, the keypad and what lies above it.
    push   cs
    pop    ds
    push   ax
    mov    ax,word ptr ds:[_setup_input_flags] ; DS = CS, see above
    mov    word ptr cs:[input_cached_flags],ax
    pop    ax
    cmp    al,06eh
    jne input_branch_0291
    jmp near ptr input_branch_0341

input_branch_0291:
    cmp    al,03eh
    jae input_branch_02d9

    ; Keys 00h..3Dh: a character table. BX = key number.
    mov    bx,ax
    and    bx,03fh
    test   ah,01h
    jne input_branch_02b4
    mov    al,byte ptr cs:[bx+input_ascii_plain]
    jmp short input_branch_02b9

    ; Never reached: the two tables for Caps Lock.
    mov    al,byte ptr cs:[bx+input_ascii_alt]
    jmp short input_branch_02b9
    mov    al,byte ptr cs:[bx+input_ascii_alt_shift]
    jmp short input_branch_02b9

input_branch_02b4:
    mov    al,byte ptr cs:[bx+input_ascii_shift]

input_branch_02b9:
    ; Ctrl with a letter: 1 for A up to 26 for Z.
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
    ; Keys 4Bh..6Dh: the cursor keys and the keypad.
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
    ; BL counts from 4Bh; this table begins with key 5Ah.
    sub    bl,0fh
    mov    al,byte ptr cs:[bx+input_keypad_numeric]
    jmp short input_branch_0343

input_branch_030b:
    cmp    al,070h
    jb input_branch_033d
    cmp    al,079h
    ja input_branch_033d

    ; F1 to F10: BH = the code of F1, which the modifiers decide, and the
    ; codes go down from there.
    mov    bl,al
    sub    bl,070h
    mov    bh,0c5h                      ; plain
    test   ah,07h
    je input_branch_032f
    mov    bh,098h                      ; Alt
    test   ah,04h
    jne input_branch_032f
    mov    bh,0a2h                      ; Ctrl
    test   ah,02h
    jne input_branch_032f
    mov    bh,0ach                      ; Shift

input_branch_032f:
    sub    bh,bl
    mov    al,bh
    jmp short input_branch_0343

input_branch_0335:
    ; 41h..4Ah, the mouse buttons first: C6h and on.
    cmp    al,041h
    jb input_branch_033d
    add    al,085h
    jmp short input_branch_0343

input_branch_033d:
    ; No character: the key number with bit 7 set.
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

; [10D2:0348] Characters by key number 00h..3Dh. A row holds the keys
; 00h..0Fh, 10h..1Fh, 20h..2Fh and 30h..3Dh.
input_ascii_plain:
    db 000h,060h,031h,032h,033h,034h,035h,036h,037h,038h,039h,030h,02dh,03dh,000h,008h
    db 009h,071h,077h,065h,072h,074h,079h,075h,069h,06fh,070h,05bh,05dh,05ch,000h,061h
    db 073h,064h,066h,067h,068h,06ah,06bh,06ch,03bh,027h,000h,00dh,000h,02dh,07ah,078h
    db 063h,076h,062h,06eh,06dh,02ch,02eh,02fh,000h,000h,000h,000h,000h,020h

; [10D2:0386] The same with Shift.
input_ascii_shift:
    db 000h,07eh,021h,040h,023h,024h,025h,05eh,026h,02ah,028h,029h,05fh,02bh,000h,008h
    db 009h,051h,057h,045h,052h,054h,059h,055h,049h,04fh,050h,07bh,07dh,07ch,000h,041h
    db 053h,044h,046h,047h,048h,04ah,04bh,04ch,03ah,022h,000h,00dh,000h,02dh,05ah,058h
    db 043h,056h,042h,04eh,04dh,03ch,03eh,03fh,000h,000h,000h,000h,000h,020h

; [10D2:03C4] For Caps Lock with Shift: input_ascii_shift with small letters.
; The instruction that reads it is never reached; the program turns the Shift
; bit round for the keys of input_control_keys instead.
input_ascii_alt:
    db 000h,07eh,021h,040h,023h,024h,025h,05eh,026h,02ah,028h,029h,05fh,02bh,000h,008h
    db 009h,071h,077h,065h,072h,074h,079h,075h,069h,06fh,070h,07bh,07dh,07ch,000h,061h
    db 073h,064h,066h,067h,068h,06ah,06bh,06ch,03ah,022h,000h,00dh,000h,02dh,07ah,078h
    db 063h,076h,062h,06eh,06dh,03ch,03eh,03fh,000h,000h,000h,000h,000h,020h

; [10D2:0402] For Caps Lock alone: input_ascii_plain with capital letters.
; Never reached either.
input_ascii_alt_shift:
    db 000h,060h,031h,032h,033h,034h,035h,036h,037h,038h,039h,030h,02dh,03dh,000h,008h
    db 009h,051h,057h,045h,052h,054h,059h,055h,049h,04fh,050h,05bh,05dh,05ch,000h,041h
    db 053h,044h,046h,047h,048h,04ah,04bh,04ch,03bh,027h,000h,00dh,000h,02dh,05ah,058h
    db 043h,056h,042h,04eh,04dh,02ch,02eh,02fh,000h,000h,000h,000h,000h,020h

; [10D2:0440] Keys 4Bh..6Dh as cursor keys: 256 minus the BIOS code, or the
; sign of the key.
input_keypad_navigation:
    db 0aeh,0adh,000h,000h,0b5h,0b9h,0b1h,000h,0b8h,0b0h,0b7h,0afh,000h,000h,0b3h,000h
    db 0b9h,0b5h,0b1h,000h,02fh,0b8h,0b4h,0b0h,0aeh,02ah,0b7h,0b3h,0afh,0adh,02dh,02bh
    db 000h,00dh,000h                   ; 6B: -, keypad Enter, -

; [10D2:0463] Keys 5Ah..6Dh with Num Lock on.
input_keypad_numeric:
    db 000h,037h,034h,031h,000h,02fh,038h,035h,032h,030h,02ah,039h,036h,033h,02eh,02dh
    db 02bh,000h,00dh,000h              ; 6A: +, -, Enter, -

; [10D2:0477] unsigned far setup_input_translate(unsigned key)
; The character of a key word, see input_translate_ax. Nothing in the program
; calls it.
_setup_input_translate:
    push   bp
    mov    bp,sp
    mov    ax,word ptr [bp+06h]
    call near ptr input_translate_ax
    pop    bp
    retf

; [10D2:0482] far, called with a key word on the stack, also from inside this
; file with push cs and a near call; DS = DGROUP. Returns in AX the key word
; with a key only an enhanced keyboard has replaced by the key of the older
; keyboard in the same role (table at 007C): the cursor keys become keypad
; keys, right Ctrl and Alt the left ones. With INPUT_ENHANCED_KEYS the word
; comes back as it was.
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

    ; CX = the rows behind the hit. The byte after the third table less CX and
    ; 1 is the same row of that table.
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

; [10D2:04AD] int far setup_10d2_04ad(int flags)
; Turns option bits on and returns all of them. When INPUT_RELEASES is on
; afterwards, whoever asked for it, all keys count as up.
_setup_10d2_04ad:
    push   bp
    mov    bp,sp
    mov    ax,word ptr [bp+06h]
    or     word ptr ds:[_setup_input_flags],ax
    mov    ax,word ptr ds:[_setup_input_flags]
    test   ax,0800h
    je input_branch_04e7

    ; All keys up. (DS = CS is not used.)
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

; [10D2:04E9] int far setup_10d2_04e9(int flags)
; Turns option bits off and returns the others.
_setup_10d2_04e9:
    push   bp
    mov    bp,sp
    mov    ax,word ptr [bp+06h]
    not    ax
    and    word ptr ds:[_setup_input_flags],ax
    mov    ax,word ptr ds:[_setup_input_flags]
    pop    bp
    retf

; [10D2:04FA] near, DS = DGROUP. In a replay: put the next recorded key word
; at the place the queue is read, or 0 while its time has not come or when the
; recording has ended, and return the same in AX. A recorded KEY_NONE is not
; given out: when its time has come the next record is read and the result is
; 0. (The pointer was moved when the KEY_NONE itself was read.) Outside a
; replay it does nothing and AX stays as it was.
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

; [10D2:0532] near, DS = DGROUP; keeps the registers it uses. In a replay:
; read the next record into setup_recording_command and
; setup_recording_parameter and carry out its side effects: the down bit of
; the key, for a button the held buttons, and for a button or KEY_NONE the
; place of the pointer. When the recording is at its end, or cannot be read,
; the replay is stopped.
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
    ; The first half of the record: key word and ticks.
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

    ; Set or clear the down bit: BL = the bit of a key pressed, 0 for one let
    ; go; BH = what clears it; DI = its byte. (The two instructions with CL
    ; before the AND have no effect.)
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

    ; 41h..43h also change the held buttons, bit 0 to 2.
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
    ; The second half: the place of the pointer.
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

    ; Stop. The routine takes a file name too, not used for this.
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

; [10D2:0635] The length of half a record, 4, as a long; then room for one
; record: key word, ticks since the last one, and for KEY_NONE and the buttons
; x and y.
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

; [10D2:0641] int far setup_input_ascii_poll(void)
; The character of the next event, which stays in the queue, or 0; it does not
; wait. Events without a character are taken out on the way: Shift, Ctrl, Alt
; and the lock keys, everything let go, and the keys from F11 on. A mouse
; button going down counts (C6h or C7h). Nothing in the program calls it.
; DEFECT: in a replay an event that is taken out here moves the read offset
; only; the replay does not go on to its next key. The loop then looks at
; whatever old word is next in the ring. setup_input_key_poll does the same.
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
    ; Is there an event? In a replay always: the peek put one there.
    cli
    mov    ax,word ptr cs:[input_read_index]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_0661
    cmp    ax,word ptr cs:[input_write_index]
    je input_branch_06a2

input_branch_0661:
    ; AX = the key word; 0 in a replay: its time has not come.
    mov    si,ax
    mov    ax,word ptr cs:[si+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_0673
    or     ax,ax
    je input_branch_06a4

input_branch_0673:
    ; CX is 0 when the key is not in the list.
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
    ; Out with it; a button has x and y behind it.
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
    ; The lock state the translation goes by.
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

; [10D2:06BE] int far setup_input_key_poll(void)
; Like setup_input_ascii_poll, but AH keeps the modifiers of the key word, and
; a key or button let go is not taken out: it stays the next event and gives
; 0. Does not wait. DEFECT in a replay: see setup_input_ascii_poll. Nothing in
; the program calls it.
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
    ; Is there an event? In a replay always: the peek put one there.
    cli
    mov    ax,word ptr cs:[input_read_index]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_06de
    cmp    ax,word ptr cs:[input_write_index]
    je input_branch_0713

input_branch_06de:
    ; AX = the key word; 0 in a replay: its time has not come.
    mov    si,ax
    mov    ax,word ptr cs:[si+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_06f0
    or     ax,ax
    je input_branch_0715

input_branch_06f0:
    ; Leave it in the queue, unless it is in the list or F11 or higher. CX is
    ; 0 when the key is not in the list.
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
    ; Out with it. No button gets here: 41h is not in the list.
    add    si,02h
    and    si,0ffh
    mov    word ptr cs:[input_read_index],si
    sti
    jmp short input_branch_06cb

input_branch_0713:
    xor    ax,ax

input_branch_0715:
    ; The lock state the translation goes by.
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

; [10D2:072D] int far setup_input_ready(void)
; Nonzero when the queue holds an event; in a replay the next key word if its
; time has come. Takes nothing out. Nothing in the program calls it.
_setup_input_ready:
    pushf
    cli
    mov    ax,word ptr cs:[input_read_index]
    xor    ax,word ptr cs:[input_write_index]
    popf
    call near ptr input_replay_peek
    retf

; [10D2:073D] void far setup_10d2_073d(void)
; Empties the queue. The down bits stay.
_setup_10d2_073d:
    push   ax
    pushf
    cli
    mov    ax,word ptr cs:[input_read_index]
    mov    word ptr cs:[input_write_index],ax
    popf
    pop    ax
    retf

; [10D2:074B] near; AX = the byte offset at which the queue is read,
; interrupts off. Takes one event out of the queue and returns its key word in
; AX, in a replay that of the recording instead (the queue is left alone). The
; key word is kept in setup_recording_command; the position that comes with a
; button goes to setup_recording_x and _y and for the left and right button to
; setup_input_click_x and _y too.
input_consume_record:
    push   ds
    push   di

    ; DI follows the queue; it becomes the new read offset at the end.
    mov    di,ax
    mov    ax,seg _setup_input_flags
    mov    ds,ax

    ; The key word, from the queue or from the recording.
    mov    ax,word ptr cs:[di+input_ring]
    cmp    byte ptr ds:[_setup_recording_mode],02h
    jne input_branch_0763
    mov    ax,word ptr ds:[_setup_recording_command]

input_branch_0763:
    mov    word ptr ds:[_setup_recording_command],ax
    add    di,02h
    and    di,0ffh

    ; The left and the right button: x and y follow.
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
    ; 43h and 44h: the same, but not a click.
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
    ; A replay does not use up the queue.
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je input_branch_07f5
    mov    word ptr cs:[input_read_index],di

input_branch_07f5:
    pop    di
    pop    ds
    ret

; [10D2:07F8] int far setup_key_read(void)
; Waits for a key and takes it out of the queue: its character in AL, AH is 0.
; Passes over what setup_input_ascii_poll passes over; a mouse button going
; down ends the wait as well.
; DEFECT: in a replay the wait does not read on, so a recorded key it passes
; over would come back for ever.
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

    ; Neither a key of the list, nor one let go, nor F11 and higher.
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

; [10D2:0849] int far setup_input_key_read(void)
; Like setup_key_read, but AH keeps the modifiers, and a key or button let go
; ends the wait with 0. Nothing in the program calls it.
; DEFECT: DS is loaded with CS, but the recording variables are in DGROUP: the
; byte at 10D2:0F62, FDh, in the code of setup_input_irq9, is tested in place
; of setup_recording_mode, here and in input_replay_advance. So neither the
; wait nor the step to the next record takes notice of a replay.
_setup_input_key_read:
    push   bx
    push   cx
    push   es
    push   di
    push   ds
    cld
    mov    ax,cs
    mov    es,ax
    mov    ds,ax                        ; see DEFECT above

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

    ; Neither a key of the list nor F11 and higher.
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

; [10D2:0895] int far setup_input_peek(void)
; Waits for an event of any kind and takes it out of the queue; returns the
; key word as it is.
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

; [10D2:08B3] int far setup_input_key_down(int key)
; Nonzero (one bit) while the key or mouse button of that number is held down.
; A key of the enhanced keyboard is asked for as the older key in its role,
; unless INPUT_ENHANCED_KEYS is on. Modifiers in the high byte of the argument
; are ignored.
_setup_input_key_down:
    push   bp
    mov    bp,sp
    push   bx
    push   cx
    push   di
    push   ds
    call near ptr input_replay_peek

    ; The bit AL of the byte DI, by the number of the key.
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

; [10D2:08E3] far; AX = key word. Nothing in the program calls it. Whether the
; key is held down with just the Shift, Ctrl and Alt keys of the key word: AH
; = these bits and AL = FFh if so, AX = 0 if not. The locks reverse Shift as
; in the interrupt.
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

    ; DI and CH = byte and bit of the key, for the tables of the keys the
    ; locks act on; AH collects the modifiers held.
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

    ; Ctrl, Alt and Shift, on either side of the keyboard.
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
    ; Caps Lock reverses Shift for a letter, Num Lock for a digit of the
    ; keypad.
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
    ; BH = the modifiers asked for.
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

; [10D2:096F] void far setup_10d2_096f(void)
; Takes the state of the locks and of Shift, Ctrl and Alt from the BIOS and
; puts the handlers of this file on interrupts 9 and 23h. Keeps all registers.
; DEFECT: a left Alt key already held sets the down bit of key 3Bh, which no
; key has, not that of 3Ch, so it is not noticed.
_setup_10d2_096f:
    push   ax
    push   bx
    push   dx
    push   ds
    push   es
    mov    ax,040h
    mov    es,ax
    mov    al,es:017h

    ; The locks.
    test   al,040h
    je input_branch_0987
    or     word ptr cs:[input_toggle_flags],01h

input_branch_0987:
    test   al,020h
    je input_branch_0991
    or     word ptr cs:[input_toggle_flags],02h

input_branch_0991:
    ; The keys held: AH = the byte of the keys 38h..3Fh, from right Shift (bit
    ; 1), left Ctrl (bit 2) and left Alt (bit 3).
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

    ; The keys only an enhanced keyboard has, and a scan code of more than one
    ; byte that has just begun.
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
    ; Keep the two vectors and set ours.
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

; [10D2:0A17] far, called with push cs and a near call; one word on the stack.
; Appends it to the queue; AX is 0, or 1 when the queue is full and the word
; was not taken. The caller has turned the interrupts off.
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

; [10D2:0A48] void far setup_10d2_0a48(int key)
; Take note of an event: a key word from the interrupt, one from the mouse
; callback, or one the program makes up. In turn:
;   - with INPUT_KEYPAD_MOUSE, keypad keys (and with INPUT_ENTER_CLICKS
;     Enter and Space) become buttons and moves of the pointer; not
;     with Alt;
;   - the word is queued, a button with the place of the pointer;
;     KEY_NONE and KEY_UNKNOWN never stay in the queue, a key let go
;     only with INPUT_RELEASES, a repeat only with INPUT_REPEATS. If the
;     queue has no room for all words, none is kept and all that follows
;     is skipped;
;   - the down bit of the key is set or cleared;
;   - during a recording the event is written to the file, also one that
;     did not stay in the queue; Scroll Lock is not written.
; While recording, all events during a file call are dropped. Keeps all
; registers and the flags; the 1 or 0 put into AX at the end is lost.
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

    ; Copies of the option bits and of the place of the pointer.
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

; [10D2:0A92] The record written to the recording: key word, ticks, and the
; pointer. The pointer is worked on here in any case.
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

; [10D2:0A9A] Direction (x, y) of the keys 5Bh..67h, two signed bytes each.
input_motion_deltas:
    db 0ffh,0ffh,0ffh,000h,0ffh,001h,000h,000h,000h,000h,000h,0ffh,000h,000h,000h,001h
    db 000h,000h,000h,000h,001h,0ffh,001h,000h,001h,001h

; [10D2:0AB4] Index into the points at 0008 by (y and 3) * 4 + (x and 3), so
; -1 stands in the last column and row. Words; the columns are x 0, 1, 2 (does
; not occur) and -1.
input_motion_directions:
    db 008h,000h,002h,000h,008h,000h,006h,000h,004h,000h,003h,000h,008h,000h,005h,000h
    db 008h,000h,008h,000h,008h,000h,008h,000h,000h,000h,001h,000h,008h,000h,007h,000h

input_branch_0ad4:
    push   ds
    pop    es
    push   cs
    pop    ds

    ; From here ES = DGROUP and DS = CS. Without INPUT_KEYPAD_MOUSE, or with
    ; Alt held, a key is just queued.
    test   word ptr cs:[input_cached_flags],01000h
    jne input_branch_0ae4
    jmp near ptr input_branch_0c3e

input_branch_0ae4:
    test   ah,04h
    je input_branch_0aec
    jmp near ptr input_branch_0c3e

input_branch_0aec:
    ; The keys that are the left button: keypad 0, and with INPUT_ENTER_CLICKS
    ; Enter, Space and keypad Enter.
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
    ; Queue it as the button, pressed or let go.
    mov    al,041h
    or     byte ptr es:[_setup_recording_input_flag],01h
    test   ah,08h
    jne input_branch_0b15
    jmp near ptr input_branch_0c39

input_branch_0b15:
    and    byte ptr es:[_setup_recording_input_flag],0feh
    jmp near ptr input_branch_0c39

input_branch_0b1e:
    ; Keypad . is the right button.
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
    ; A direction moves the pointer when pressed, not when let go.
    test   ah,08h
    je input_branch_0b43
    jmp near ptr input_branch_0c3e

input_branch_0b43:
    ; The keys left are 7 4 1, 8 5 2, 9 6 3 of the keypad.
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
    ; CH = modifiers, AX = x and BX = y of the direction, -1..1.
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

    ; DX = the middle of the row of steps: plain, or with Shift.
    mov    dx,01h
    test   ch,01h
    je input_branch_0b8e
    add    dx,03h

input_branch_0b8e:
    ; AX and BX = the steps in x and y.
    add    bx,dx
    mov    bl,byte ptr cs:[bx+input_motion_scale]
    xchg   bx,ax
    cbw
    xchg   bx,ax
    xchg bx,dx                          ; DX = step in y
    add    bx,ax
    mov    al,byte ptr cs:[bx+input_motion_scale]
    cbw
    xchg bx,dx
    jmp short input_branch_0bdb

input_branch_0ba6:
    ; Ctrl: go to one of the nine points.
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
    ; Add the step and keep the pointer on the screen: 0 at the left and the
    ; top, then the limits at the right and the bottom.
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
    ; Move the pointer, and draw it anew unless its services are busy.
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
    ; The key has become a move: what is left is KEY_NONE.
    mov    ax,02dh

input_branch_0c39:
    ; Buttons arrive here too, with AL changed and AH as it was.
    push   cs
    pop    ds
    mov    word ptr [bp+06h],ax

input_branch_0c3e:
    ; SI = where this event starts in the queue, to take it back.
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
    ; Two more words, x and y, in the queue and in the record.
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
    ; BL = the bit to set, 0 for a key let go; BH = what clears it.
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
    ; DI = byte, CL = bit of the key.
    mov    di,ax
    and    di,07fh
    mov    cl,03h
    shr    di,cl
    mov    cl,al
    and    cl,07h
    shl    bx,cl
    not    bh

    ; Pressed and already down: a repeat.
    test   byte ptr cs:[di+input_down_bits],bl
    je input_branch_0ce5
    test   word ptr cs:[input_cached_flags],01h
    jne input_branch_0ce5
    mov    word ptr cs:[input_write_index],si

input_branch_0ce5:
    and    byte ptr cs:[di+input_down_bits],bh
    or     byte ptr cs:[di+input_down_bits],bl

    ; Recording: write key word, ticks and perhaps the position.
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
    ; No room in the queue: take back what was written of this event, AX = 0.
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

; [10D2:0D45] Interrupt 9: a scan code has come from the keyboard. Makes the
; key word, hands it to setup_10d2_0a48, and ends either in the old handler
; (input_branch_0f3a: the BIOS sees the key) or by itself (input_branch_0f4c).
; The BIOS gets the keys of input_filtered_keys, those of input_special_keys
; whose option bit is on, Ctrl+Alt+Delete, and with INPUT_KEYS_TO_BIOS the
; others too. Pause goes by its own option bit in any case, and a code behind
; E0h that is not in the table is dropped. DX holds the option bits
; throughout.
; DEFECT: with Num Lock on, Ctrl+Alt+Delete does not get to the BIOS. Delete
; has become the point of the keypad (unless INPUT_ENHANCED_KEYS is on), Num
; Lock adds the Shift bit to it, and the comparison at input_branch_0ec9
; fails; the key is then swallowed. With Shift held as well it works.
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

    ; The locks as the BIOS has them.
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
    ; Which keyboard the BIOS has found.
    mov    byte ptr cs:[input_padding],01h
    test   byte ptr es:096h,010h
    jne input_branch_0d89
    mov    byte ptr cs:[input_padding],00h

input_branch_0d89:
    ; DX = the option bits; DS = ES = CS from here on.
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

    ; Read the scan code and note it in the history.
    in     al,060h
    mov    bx,word ptr cs:[input_scan_history_index]
    mov    byte ptr cs:[bx+input_scan_history],al
    inc    bx
    and    bx,0fh
    mov    word ptr cs:[input_scan_history_index],bx
    mov    bx,0101h

    ; Pause sends E1 1D 45, and E1 9D C5: all six bytes go one way.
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
    ; E0h: remember it for the code that follows.
    cmp    al,0e0h
    jne input_branch_0deb
    mov    byte ptr cs:[input_extended_prefix],01h
    jmp near ptr input_branch_0f3a

input_branch_0deb:
    ; AH collects the high byte of the key word.
    test   al,080h
    je input_branch_0df6
    xor    bl,bl
    and    al,07fh
    or     ah,08h

input_branch_0df6:
    ; Behind E0h: search the table. A code that is not there, such as the
    ; Shift codes the keyboard adds by itself, is dropped.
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
    ; Any other code: the table by scan code gives the key number.
    cmp    al,07ah
    jne input_branch_0e2c
    mov    al,080h
    jmp short input_branch_0e36

input_branch_0e2c:
    mov    di,ax
    and    di,07fh
    mov    al,byte ptr cs:[di+input_scan_to_key]

input_branch_0e36:
    ; Ctrl. With Num Lock, on the older keyboard, it is the Pause key.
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
    ; Alt.
    test   byte ptr cs:[input_down_control_alt_bits],050h
    je input_branch_0e69
    or     ah,04h

input_branch_0e69:
    ; The keys of an enhanced keyboard become those of the older one
    ; (setup_input_remap), then Shift.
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
    ; DI and CH = byte and bit of the key: do the locks act on it?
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

    ; Ctrl+Alt+Delete belongs to the BIOS; it is no event.
    cmp    ax,0668h
    je input_branch_0f3a
    cmp    ax,064ch
    je input_branch_0f3a

    ; ORIGINAL: Alt+S and Alt+M compute the reverse of the sound and the music
    ; switch and drop it. (DS = CS, so it would be the wrong word as well.)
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
    ; Queue the key word, or move the pointer with it.
    push   ax
    push   cs
    call near ptr _setup_10d2_0a48
    pop    ax

    ; Escape: call the routine that was registered, if any.
    cmp    al,06eh
    jne input_branch_0f13
    cmp    word ptr cs:[input_state_007a],00h
    je input_branch_0f13
    push   ax
    call   Dword ptr cs:[input_escape_callback]
    pop    ax

input_branch_0f13:
    ; Does the BIOS get the key?
    mov    di,offset input_filtered_keys
    mov    cx,0ah
    repne scasb
    or     cx,cx
    jne input_branch_0f3a

    ; A hit at DI-2; its option bit stands one table further on.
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
    ; Tell the keyboard that its byte was taken.
    in     al,061h
    mov    ah,al
    or     al,080h
    out    061h,al
    xchg ah,al
    out    061h,al

    ; The BIOS does not see this key: clear its mark of E0h.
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

; [10D2:0F74] 1 while the interrupt looks up a scan code behind E0h, and
; afterwards if it is not in the table. Never read. Two bytes unused.
input_ctrl_c_state:
    rept 3
        db 0
    endm

; [10D2:0F77] Interrupt 23h, which DOS calls for Ctrl+C: go on.
_setup_input_ctrl_c:
    iret

; [10D2:0F78] void far setup_10d2_0f78(void)
; Puts back the two vectors that setup_10d2_096f replaced.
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
