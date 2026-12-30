; Monochrome console unit 1212:0000..0237: 6 CS-data bytes and 561 code bytes.
; Register preservation, stack argument rewrites, and DF-sensitive string
; operations follow the original hand-written assembly.
_DATA segment word public 'DATA'
extrn _setup_console_border_characters:byte,_setup_console_border_steps:byte
_DATA ends
DGROUP group _DATA
CONSOLE_TEXT segment byte public 'CODE'
assume cs:CONSOLE_TEXT,ds:DGROUP
public _setup_console_set_position,_setup_console_clear,_setup_console_scroll,_setup_console_put_character,_setup_console_border,_setup_console_write_at,_setup_console_write
public _setup_console_x,_setup_console_y,_setup_console_offset
_setup_console_x dw 0
_setup_console_y dw 0
_setup_console_offset dw 0

; Program CRT cursor registers 0E/0F at ports 3B4/3B5. Address arithmetic
; multiplies signed AL of y by 80; CS x/y retain their full argument words.
_setup_console_set_position proc far
    push   bp
    mov    bp,sp
    push   ax
    push   bx
    push   dx
    mov    ax,word ptr [bp+08h]
    mov    ah,050h
    imul   ah
    add    ax,word ptr [bp+06h]
    mov    bx,ax
    mov    dx,03b4h
    mov    al,0eh
    out    dx,al
    inc    dx
    mov    al,bh
    out    dx,al
    dec    dx
    mov    al,0fh
    out    dx,al
    inc    dx
    mov    al,bl
    out    dx,al
    add    bx,bx
    mov    word ptr cs:[_setup_console_offset],bx
    mov    ax,word ptr [bp+06h]
    mov    cs:[_setup_console_x],ax
    mov    ax,word ptr [bp+08h]
    mov    cs:[_setup_console_y],ax
    pop    dx
    pop    bx
    pop    ax
    pop    bp
    retf
_setup_console_set_position endp

 ; Clear 2,000 words at B000:0000 and reset the cursor. Original DF is used.
_setup_console_clear proc far
    push   ax
    push   cx
    push   es
    push   di
    mov    ax,0b000h
    mov    es,ax
    mov    di,00h
    xor    ax,ax
    mov    cx,07d0h
    rep stosw
    push   ax
    push   ax
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
    pop    di
    pop    es
    pop    cx
    pop    ax
    retf
_setup_console_clear endp

 ; Each row copies 1,920 words upward, clears 80 words, and adjusts CS state.
_setup_console_scroll proc far
    push   bp
    mov    bp,sp
    push   ax
    push   bx
    push   cx
    push   es
    push   di
    push   ds
    push   si
    mov    ax,0b000h
    mov    ds,ax
    mov    es,ax
    mov    ax,word ptr [bp+06h]
    or     ax,ax
    je console_009f
    mov    bx,ax
    xor    ax,ax
console_0081:
    mov    cx,0780h
    xor    di,di
    mov    si,0a0h
    rep movsw
    dec    word ptr cs:[_setup_console_y]
    sub    word ptr cs:[_setup_console_offset],0a0h
    mov    cx,050h
    rep stosw
    dec    bx
    jne console_0081
console_009f:
    pop    si
    pop    ds
    pop    di
    pop    es
    pop    cx
    pop    bx
    pop    ax
    pop    bp
    retf
_setup_console_scroll endp

 ; Store character AL plus attribute low byte, then advance cursor x.
_setup_console_put_character proc far
    push   bp
    mov    bp,sp
    push   ax
    push   es
    push   di
    mov    di,word ptr cs:[_setup_console_offset]
    mov    ax,0b000h
    mov    es,ax
    mov    ax,word ptr [bp+06h]
    mov    ah,byte ptr [bp+08h]
    stosw
    push   word ptr cs:[_setup_console_y]
    inc    word ptr cs:[_setup_console_x]
    push   word ptr cs:[_setup_console_x]
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
    pop    di
    pop    es
    pop    ax
    pop    bp
    retf
_setup_console_put_character endp

 ; Draw using eight border glyphs selected by style&3 and signed step triples.
; Width/height below two are rejected unsigned. Save and restore cursor state.
_setup_console_border proc far
    push   bp
    mov    bp,sp
    push   ax
    push   bx
    push   cx
    push   ds
    push   si
    push   di
    mov ax,_DATA
    mov    ds,ax
    mov si,offset _setup_console_border_steps
    mov di,offset _setup_console_border_characters
    mov    cl,03h
    mov    ax,word ptr [bp+010h]
    and    ax,03h
    shl    ax,cl
    add    di,ax
    cmp    word ptr [bp+0ah],02h
    jb console_0179
    cmp    word ptr [bp+0ch],02h
    jb console_0179
    sub    word ptr [bp+0ah],02h
    sub    word ptr [bp+0ch],02h
    push   word ptr cs:[_setup_console_y]
    push   word ptr cs:[_setup_console_x]
    push   word ptr [bp+08h]
    push   word ptr [bp+06h]
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
console_0125:
    mov    cx,word ptr [bp+0ah]
    cmp    byte ptr [si+02h],01h
    je console_013a
    mov    cx,word ptr [bp+0ch]
    cmp    byte ptr [si+02h],02h
    je console_013a
    mov    cx,01h
console_013a:
    jcxz console_0168
console_013c:
    push   word ptr [bp+0eh]
    xor    ax,ax
    mov    al,byte ptr [di]
    push   ax
    push   cs
    call near ptr _setup_console_put_character
    add    sp,04h
    mov    al,byte ptr [si+01h]
    cbw
    add    ax,word ptr cs:[_setup_console_y]
    push   ax
    mov    al,byte ptr [si]
    cbw
    add    ax,word ptr cs:[_setup_console_x]
    dec    ax
    push   ax
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
    loop console_013c
console_0168:
    add    si,03h
    inc    di
    cmp    byte ptr [si+02h],0ffh
    jne console_0125
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
console_0179:
    pop    di
    pop    si
    pop    ds
    pop    cx
    pop    bx
    pop    ax
    pop    bp
    retf
_setup_console_border endp

 ; Render a NUL-terminated string with CR, column wrapping and row scrolling.
; The temporary BP frames rewrite pushed constant arguments exactly as original.
_setup_console_write_at proc far
    push   bp
    mov    bp,sp
    push   ax
    push   bx
    push   cx
    push   dx
    push   es
    push   di
    push   ds
    push   si
    cmp    word ptr [bp+08h],00h
    je console_0207
    push   word ptr [bp+0ch]
    push   word ptr [bp+0ah]
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
    lds    si,Dword ptr [bp+06h]
console_01a2:
    lodsb
    or     al,al
    je console_0207
    cmp    al,0dh
    je console_01d9
    xor    ah,ah
    push   word ptr [bp+0eh]
    push   ax
    push   cs
    call near ptr _setup_console_put_character
    add    sp,04h
    cmp    word ptr cs:[_setup_console_x],050h
    jb console_01e9
    inc    word ptr [bp+0ch]
    push   word ptr [bp+0ch]
    push   ax
    push   bp
    mov    bp,sp
    mov    word ptr [bp+02h],00h
    pop    bp
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
    jmp short console_01e9
console_01d9:
    inc    word ptr [bp+0ch]
    push   word ptr [bp+0ch]
    push   word ptr [bp+0ah]
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
console_01e9:
    cmp    word ptr cs:[_setup_console_y],019h
    jb console_0205
    push   ax
    push   bp
    mov    bp,sp
    mov    word ptr [bp+02h],01h
    pop    bp
    push   cs
    call near ptr _setup_console_scroll
    add    sp,02h
    dec    word ptr [bp+0ch]
console_0205:
    jmp short console_01a2
console_0207:
    pop    si
    pop    ds
    pop    di
    pop    es
    pop    dx
    pop    cx
    pop    bx
    pop    ax
    pop    bp
    retf
_setup_console_write_at endp

 ; Render at the saved cursor with fixed attribute two.
_setup_console_write proc far
    push   bp
    mov    bp,sp
    push   ax
    push   bp
    mov    bp,sp
    mov    word ptr [bp+02h],02h
    pop    bp
    push   word ptr cs:[_setup_console_y]
    push   word ptr cs:[_setup_console_x]
    push   word ptr [bp+08h]
    push   word ptr [bp+06h]
    push   cs
    call near ptr _setup_console_write_at
    add    sp,0ah
    pop    bp
    retf
_setup_console_write endp
CONSOLE_TEXT ends
end
