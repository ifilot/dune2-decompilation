; Small routines for the text screen and the keyboard, through the BIOS. The
; boxes and texts of the menus are drawn with the second and fourth
; (graphics/screen.c).
;
; Segment 072A, 0004..0050; hand-written assembly. None of them is in
; DUNE2.EXE. BX, CX and DX are not kept, except by setup_video_mode3. All use
; screen page 0.
VIDEO_TEXT segment byte public 'CODE'
assume cs:VIDEO_TEXT
public _setup_video_mode3, _setup_screen_repeat, _setup_video_key_raw, _setup_screen_put

; [072A:0004] void far setup_video_mode3(void)
; Selects text mode 3, 80 by 25 characters in colour, which clears the screen.
; Keeps every register.
_setup_video_mode3 proc far
    push ax
    xor ax,ax
    mov al,3
    int 10h
    pop ax
    retf
_setup_video_mode3 endp

; [072A:000D] void far setup_screen_repeat(int character, int attribute,
;     int count)
; Writes a character count times from the cursor on. The cursor stays.
_setup_screen_repeat proc far
    push bp
    mov bp,sp
    mov ax,[bp+6]
    mov bx,[bp+8]
    mov cx,[bp+10]
    mov bh,0
    mov ah,9
    int 10h
    pop bp
    retf
_setup_screen_repeat endp

; [072A:0021] int far setup_video_key_raw(void)
; Waits for a key and returns its character, or minus its scan code for a key
; without one. Nothing in the program calls it; the keys are read by
; input/keyboard.asm.
; ORIGINAL: the byte is extended with its sign, so a character from 80h on
; comes back negative too.
_setup_video_key_raw proc far
    xor ah,ah
    int 16h
    cmp al,0
    jne key_ready
    mov al,ah
    neg al
key_ready:
    cbw
    retf
_setup_video_key_raw endp

; [072A:002F] void far setup_screen_put(int character, int attribute)
; Writes one character and moves the cursor one column to the right. It does
; not go to the next row at the end of one.
_setup_screen_put proc far
    push bp
    mov bp,sp
    mov ax,[bp+6]
    mov ah,9
    mov bx,[bp+8]
    mov bh,0
    mov cx,1
    int 10h
    mov bh,0

    ; Read the cursor into DH, DL and move it.
    mov ah,3
    int 10h
    mov ah,2
    mov bh,0
    inc dl
    int 10h
    pop bp
    retf
_setup_screen_put endp
VIDEO_TEXT ends
end
