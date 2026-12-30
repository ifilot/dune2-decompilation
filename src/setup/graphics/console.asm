; Text console on a monochrome display adapter: 80 by 25 characters with its
; buffer at B000:0000 and its cursor set through ports 3B4h and 3B5h. The
; menus of SETUP do not use it; they draw through graphics/screen.c.
;
; Segment 1212, 0000..0236. The same source as
; src/dune2/engine/text/monotext.asm.
;
; Main data: the column, row and buffer offset of the cursor, in the code
; segment; the box characters and the path of a box, in DGROUP.
;
; How the routines relate: setup_console_border and setup_console_write_at
; write their characters with setup_console_put_character, which moves the
; cursor with setup_console_set_position; setup_console_write_at scrolls with
; setup_console_scroll; setup_console_write calls setup_console_write_at with
; the cursor position; setup_console_clear homes the cursor.
;
; A constant is passed as push ax, push bp, mov bp,sp, mov [bp+2],constant,
; pop bp: that is what TASM makes of "push constant" for the 8086.
_DATA segment word public 'DATA'
extrn _setup_console_border_characters:byte,_setup_console_border_steps:byte
_DATA ends
DGROUP group _DATA
CONSOLE_TEXT segment byte public 'CODE'
assume cs:CONSOLE_TEXT,ds:DGROUP
public _setup_console_set_position,_setup_console_clear,_setup_console_scroll,_setup_console_put_character,_setup_console_border,_setup_console_write_at,_setup_console_write
public _setup_console_x,_setup_console_y,_setup_console_offset

; Cursor: column, row, and its byte offset in video memory.
_setup_console_x dw 0
_setup_console_y dw 0
_setup_console_offset dw 0

; [1212:0006] setup_console_set_position(column, row)
; Sets the cursor of the adapter and the three words above. All registers it
; uses are kept.
_setup_console_set_position proc far
    push   bp
    mov    bp,sp
    push   ax
    push   bx
    push   dx

    ; BX = row * 80 + column, the cell of the cursor.
    mov    ax,word ptr [bp+08h]
    mov    ah,050h
    imul   ah
    add    ax,word ptr [bp+06h]
    mov    bx,ax

    ; Write its two bytes to the cursor registers.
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
    add    bx,bx                        ; 2 bytes for each cell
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

; [1212:0044] void far setup_console_clear(void)
; Fills the screen with zero words (character 0, attribute 0) and puts the
; cursor at column 0, row 0. The direction flag is the caller's. Nothing in
; the program calls it.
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

    ; setup_console_set_position(0, 0)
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

; [1212:0065] setup_console_scroll(lines)
; Moves the screen up by that many rows, one at a time, clears the last row
; and takes the row and offset of the cursor up with it. The cursor of the
; adapter is not moved. The direction flag is the caller's.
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
    ; Rows 1..24 to rows 0..23; DI is then at the last row.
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

; [1212:00A8] setup_console_put_character(character, attribute)
; Writes one cell at the cursor and moves the cursor one column on, without a
; check for the end of the row. The direction flag is the caller's.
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

    ; setup_console_set_position(column + 1, row)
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

; [1212:00DA] void far setup_console_border(int column, int row, int width,
;     int height, int attribute, int style)
; Draws a frame with the line characters of one of four styles (bits 0 and 1
; of style). Nothing happens if width or height is below 2 (unsigned). The
; cursor is put back where it was. The direction flag is not used. Nothing in
; the program calls it.
_setup_console_border proc far
    push   bp
    mov    bp,sp
    push   ax
    push   bx
    push   cx
    push   ds
    push   si
    push   di

    ; DS:SI = the path, DS:DI = the 8 characters of the style.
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
    sub    word ptr [bp+0ah],02h        ; cells between the corners
    sub    word ptr [bp+0ch],02h

    ; Save the cursor on the stack: these two words stay there until the last
    ; call of this routine takes them as its arguments. Then go to the top
    ; left corner.
    push   word ptr cs:[_setup_console_y]
    push   word ptr cs:[_setup_console_x]
    push   word ptr [bp+08h]
    push   word ptr [bp+06h]
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
console_0125:
    ; One record of the path for each of the 4 corners and 4 edges; CX = its
    ; number of cells.
    mov    cx,word ptr [bp+0ah]
    cmp    byte ptr [si+02h],01h
    je console_013a
    mov    cx,word ptr [bp+0ch]
    cmp    byte ptr [si+02h],02h
    je console_013a
    mov    cx,01h                       ; 0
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

    ; Step from the cell just written. setup_console_put_character has moved
    ; one column on, hence the DEC.
    mov    al,byte ptr [si+01h]         ; row step
    cbw
    add    ax,word ptr cs:[_setup_console_y]
    push   ax
    mov    al,byte ptr [si]             ; column step
    cbw
    add    ax,word ptr cs:[_setup_console_x]
    dec    ax
    push   ax
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
    loop console_013c
console_0168:
    add    si,03h                       ; next record and its character
    inc    di
    cmp    byte ptr [si+02h],0ffh
    jne console_0125

    ; setup_console_set_position with the saved column and row.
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

; [1212:0181] void far setup_console_write_at(char far *text, int column,
;     int row, int attribute)
; Writes a text that ends with a 0 byte. A carriage return goes to the next
; row at the starting column; a text that reaches the right edge goes on at
; column 0 of the next row; below the last row the screen scrolls. A pointer
; with a zero segment is ignored. The direction flag is the caller's. The
; argument row is used to count the rows.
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

    ; setup_console_set_position(column, row)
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

    ; setup_console_put_character(character, attribute)
    xor    ah,ah
    push   word ptr [bp+0eh]
    push   ax
    push   cs
    call near ptr _setup_console_put_character
    add    sp,04h

    ; At the right edge: column 0 of the next row.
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
    ; A carriage return: the starting column of the next row.
    inc    word ptr [bp+0ch]
    push   word ptr [bp+0ch]
    push   word ptr [bp+0ah]
    push   cs
    call near ptr _setup_console_set_position
    add    sp,04h
console_01e9:
    ; Below the last row: scroll by one, and count the row back.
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

; [1212:0211] void far setup_console_write(char far *text)
; setup_console_write_at at the cursor position, with attribute 2. Nothing in
; the program calls it.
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
