; Hiding the mouse pointer and showing it again.
;
; Segment 1235, 0008..02CA. The same source as
; src/dune2/engine/input/mousehid.asm.
;
; Main data: the hide depth setup_cursor_hide_count, the saved background
; (setup_cursor_save_buffer, setup_cursor_saved_...), the area that hides the
; pointer (setup_cursor_update_flags and the four words behind it) and the
; lock setup_cursor_lock.
;
; Bits of setup_cursor_update_flags: 8000h an area is set, 4000h the area has
; hidden the pointer; the low byte counts the nesting.
;
; How the routines relate: setup_1235_0008 hides and setup_1235_0068 shows;
; they do the work. The four others take the lock and call them between
; setup_cursor_select and setup_cursor_commit, two routines of the graphics
; driver.
; ORIGINAL: the lock is tested and then counted up, not in one step.
_DATA segment word public 'DATA'
extrn _setup_overlay_loaded_flag:byte
extrn _setup_cursor_hide_count:word
extrn _setup_cursor_saved_x:word
extrn _setup_cursor_saved_y:word
extrn _setup_cursor_saved_width:word
extrn _setup_cursor_saved_height:word
extrn _setup_cursor_save_buffer:dword
extrn _setup_cursor_restore:dword
extrn _setup_cursor_width:word
extrn _setup_cursor_height:word
extrn _setup_recording_input_x:word
extrn _setup_recording_input_y:word
extrn _setup_cursor_hot_x:word
extrn _setup_cursor_hot_y:word
extrn _setup_cursor_save:dword
extrn _setup_cursor_sprite:dword
extrn _setup_cursor_lock:word
extrn _setup_cursor_page:dword
extrn _setup_cursor_select:dword
extrn _setup_cursor_commit:dword
extrn _setup_cursor_update_flags:word
extrn _setup_cursor_update_left:word
extrn _setup_cursor_update_top:word
extrn _setup_cursor_update_right:word
extrn _setup_cursor_update_bottom:word
_DATA ends
DGROUP group _DATA
extrn _setup_raster_draw:far
CURSOR_TEXT segment byte public 'CODE'
assume cs:CURSOR_TEXT,ds:DGROUP
public _setup_1235_0008,_setup_1235_0068,_setup_1235_0131,_setup_1235_0163,_setup_overlay_1235_0191,_setup_overlay_1235_028c

; [1235:0008] far: setup_1235_0008(), for callers that hold the lock or need
; none. When the pointer is on the screen, puts the saved background back;
; then counts the hide depth up. The depth does not wrap to 0. AX, BX, CX, DX,
; DI, DS and ES are kept; DS is loaded here. Nothing is done when the services
; are off.
_setup_1235_0008 proc far
    push   ax
    push   bx
    push   cx
    push   dx
    push   es
    push   di
    push   ds
    mov ax,_DATA
    mov    ds,ax
    cmp    byte ptr [_setup_overlay_loaded_flag],00h
    jne cursor_0060

    ; hidden already: only count
    cmp    word ptr [_setup_cursor_hide_count],00h
    jne cursor_0056

    ; AX,BX = column and row of the saved rectangle, CX,DX = its size
    mov    ax,[_setup_cursor_saved_x]
    mov    bx,word ptr [_setup_cursor_saved_y]
    mov    cx,word ptr [_setup_cursor_saved_width]
    mov    dx,word ptr [_setup_cursor_saved_height]
    cmp    cx,00h
    je cursor_0056
    cmp    word ptr [_setup_cursor_save_buffer+2],00h
    je cursor_0050
    push   word ptr [_setup_cursor_save_buffer+2]
    push   word ptr [_setup_cursor_save_buffer]
    push   dx
    push   cx
    push   bx
    push   ax
    call   Dword ptr [_setup_cursor_restore]
    add    sp,0ch
cursor_0050:
    mov    word ptr [_setup_cursor_saved_width],00h
cursor_0056:
    ; add, then add the carry: 0FFFFh becomes 1
    add    word ptr [_setup_cursor_hide_count],01h
    adc    word ptr [_setup_cursor_hide_count],00h
cursor_0060:
    pop    ds
    pop    di
    pop    es
    pop    dx
    pop    cx
    pop    bx
    pop    ax
    retf
_setup_1235_0008 endp

; [1235:0068] far: setup_1235_0068(). Counts the hide depth down; when it
; reaches 0, saves the screen under the pointer and draws the shape on the
; screen page. AX, BX, CX, DX, DI, DS and ES are kept; DS is loaded here.
; Nothing is done when the services are off or the pointer is shown.
_setup_1235_0068 proc far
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
    mov ax,_DATA
    mov    ds,ax
    cmp    byte ptr [_setup_overlay_loaded_flag],00h
    jne cursor_0093
    cmp    word ptr [_setup_cursor_hide_count],00h
    je cursor_0093
    dec    word ptr [_setup_cursor_hide_count]
    cmp    word ptr [_setup_cursor_hide_count],00h
    je cursor_0096
cursor_0093:
    jmp near ptr cursor_0126
cursor_0096:
    ; the rectangle to save: from the shape's left top corner, cut to the
    ; screen, in columns of 8 pixels
    ; ORIGINAL: the width is not reduced for columns left of 0.
    mov    cx,word ptr [_setup_cursor_width]
    mov    dx,word ptr [_setup_cursor_height]
    mov    ax,[_setup_recording_input_x]
    sub    ax,word ptr [_setup_cursor_hot_x]
    mov    word ptr [bp-02h],ax
    jns cursor_00ad
    mov    ax,00h
cursor_00ad:
    mov    bx,word ptr [_setup_recording_input_y]
    sub    bx,word ptr [_setup_cursor_hot_y]
    mov    word ptr [bp-04h],bx
    jns cursor_00bf
    add    dx,bx
    mov    bx,00h
cursor_00bf:
    ; AX = the column; CX and DX = width and height, less what lies beyond the
    ; right and the lower edge
    shr    ax,1
    shr    ax,1
    shr    ax,1
    mov    [_setup_cursor_saved_x],ax
    mov    word ptr [_setup_cursor_saved_y],bx
    add    ax,cx
    sub    ax,028h
    js cursor_00d5
    sub    cx,ax
cursor_00d5:
    add    bx,dx
    sub    bx,0c8h
    js cursor_00df
    sub    dx,bx
cursor_00df:
    ; save the background, if there is a buffer for it
    mov    word ptr [_setup_cursor_saved_width],cx
    mov    word ptr [_setup_cursor_saved_height],dx
    cmp    word ptr [_setup_cursor_save_buffer+2],00h
    je cursor_0107
    push   word ptr [_setup_cursor_save_buffer+2]
    push   word ptr [_setup_cursor_save_buffer]
    push   dx
    push   cx
    push   word ptr [_setup_cursor_saved_y]
    push   word ptr [_setup_cursor_saved_x]
    call   Dword ptr [_setup_cursor_save]
    add    sp,0ch
cursor_0107:
    ; setup_raster_draw(page 0, shape, x, y, window 0, flags 0), with x and y
    ; not cut
    mov    ax,00h
    push   ax
    push   ax
    push   word ptr [bp-04h]
    push   word ptr [bp-02h]
    push   word ptr [_setup_cursor_sprite+2]
    push   word ptr [_setup_cursor_sprite]
    mov    ax,00h
    push   ax
    call _setup_raster_draw
    add    sp,0eh
cursor_0126:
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
_setup_1235_0068 endp

; [1235:0131] far: void setup_1235_0131(). Takes the lock and hides the
; pointer once, between the two page window calls. ES and DI are kept. With
; the services off only the lock is taken and released.
_setup_1235_0131 proc far
    push   es
    push   di
cursor_0133:
    cmp    word ptr [_setup_cursor_lock],00h
    jne cursor_0133
    inc    word ptr [_setup_cursor_lock]
    cmp    byte ptr [_setup_overlay_loaded_flag],00h
    jne cursor_015c
    push   word ptr [_setup_cursor_page+2]
    push   word ptr [_setup_cursor_page]
    call   Dword ptr [_setup_cursor_select]
    add    sp,04h
    push   cs
    call near ptr _setup_1235_0008
    call   Dword ptr [_setup_cursor_commit]
cursor_015c:
    dec    word ptr [_setup_cursor_lock]
    pop    di
    pop    es
    retf
_setup_1235_0131 endp

; [1235:0163] far: void setup_1235_0163(). The reverse of setup_1235_0131.
_setup_1235_0163 proc far
    cmp    word ptr [_setup_cursor_lock],00h
    jne _setup_1235_0163
    inc    word ptr [_setup_cursor_lock]
    cmp    byte ptr [_setup_overlay_loaded_flag],00h
    jne cursor_018c
    push   word ptr [_setup_cursor_page+2]
    push   word ptr [_setup_cursor_page]
    call   Dword ptr [_setup_cursor_select]
    add    sp,04h
    push   cs
    call near ptr _setup_1235_0068
    call   Dword ptr [_setup_cursor_commit]
cursor_018c:
    dec    word ptr [_setup_cursor_lock]
    retf
_setup_1235_0163 endp

; [1235:0191] far: void setup_overlay_1235_0191(int x1, int y1, int x2, int
; y2). Says that the rectangle is about to be drawn on: hides the pointer if
; it is, or later moves (see input/mouse.asm), where its shape can touch the
; rectangle. Each call needs one setup_overlay_1235_028c. The rectangle is
; first turned into the positions of the pointer at which the shape reaches
; it. AX, BX, CX, DX, DI and ES are kept.
; ORIGINAL: x1 and y1 are cut to 0 by their sign, x2 and y2 are cut to the
; screen as unsigned numbers, so a negative one becomes the edge.
; DEFECT: a nested call keeps the larger left and top and the smaller right
; and bottom, so the areas are intersected and not joined.
_setup_overlay_1235_0191 proc far
    push   bp
    mov    bp,sp
    push   ax
    push   bx
    push   cx
    push   dx
    push   es
    push   di

    ; AX = x1 - 8 * (width in columns - 1) + hot x, at least 0
    mov    ax,[_setup_cursor_width]
    dec    ax
    shl    ax,1
    shl    ax,1
    shl    ax,1
    sub    ax,word ptr [_setup_cursor_hot_x]
    neg    ax
    add    ax,word ptr [bp+06h]
    jns cursor_01b2
    mov    ax,00h
cursor_01b2:
    ; BX = y1 - rows + hot y, at least 0
    mov    bx,word ptr [_setup_cursor_height]
    sub    bx,word ptr [_setup_cursor_hot_y]
    neg    bx
    add    bx,word ptr [bp+08h]
    jns cursor_01c4
    mov    bx,00h
cursor_01c4:
    ; CX = x2 + hot x, DX = y2 + hot y, at most the screen's edge
    mov    cx,word ptr [bp+0ah]
    add    cx,word ptr [_setup_cursor_hot_x]
    cmp    cx,013fh
    jb cursor_01d4
    mov    cx,013fh
cursor_01d4:
    mov    dx,word ptr [bp+0ch]
    add    dx,word ptr [_setup_cursor_hot_y]
    cmp    dx,0c7h
    jb cursor_01e4
    mov    dx,0c7h
cursor_01e4:
    cmp    word ptr [_setup_cursor_lock],00h
    jne cursor_01e4
    inc    word ptr [_setup_cursor_lock]

    ; the first area is taken as it is; a later one narrows it
    cmp    word ptr [_setup_cursor_update_flags],00h
    jne cursor_0205
    mov    [_setup_cursor_update_left],ax
    mov    word ptr [_setup_cursor_update_top],bx
    mov    word ptr [_setup_cursor_update_right],cx
    mov    word ptr [_setup_cursor_update_bottom],dx
cursor_0205:
    cmp    ax,word ptr [_setup_cursor_update_left]
    jb cursor_020e
    mov    [_setup_cursor_update_left],ax
cursor_020e:
    cmp    bx,word ptr [_setup_cursor_update_top]
    jb cursor_0218
    mov    word ptr [_setup_cursor_update_top],bx
cursor_0218:
    cmp    cx,word ptr [_setup_cursor_update_right]
    ja cursor_0222
    mov    word ptr [_setup_cursor_update_right],cx
cursor_0222:
    cmp    dx,word ptr [_setup_cursor_update_bottom]
    ja cursor_022c
    mov    word ptr [_setup_cursor_update_bottom],dx
cursor_022c:
    ; hide now when the pointer is inside and not hidden by the area yet
    test   word ptr [_setup_cursor_update_flags],04000h
    jne cursor_0270
    mov    ax,[_setup_recording_input_x]
    mov    bx,word ptr [_setup_recording_input_y]
    cmp    ax,word ptr [_setup_cursor_update_left]
    jb cursor_0270
    cmp    ax,word ptr [_setup_cursor_update_right]
    ja cursor_0270
    cmp    bx,word ptr [_setup_cursor_update_top]
    jb cursor_0270
    cmp    bx,word ptr [_setup_cursor_update_bottom]
    ja cursor_0270
    push   word ptr [_setup_cursor_page+2]
    push   word ptr [_setup_cursor_page]
    call   Dword ptr [_setup_cursor_select]
    add    sp,04h
    push   cs
    call near ptr _setup_1235_0008
    call   Dword ptr [_setup_cursor_commit]
    or     word ptr [_setup_cursor_update_flags],04000h
cursor_0270:
    ; mark the area as set and count the level in the low byte
    or     word ptr [_setup_cursor_update_flags],08000h
    add    byte ptr [_setup_cursor_update_flags],01h
    adc    byte ptr [_setup_cursor_update_flags],00h
    dec    word ptr [_setup_cursor_lock]
    pop    di
    pop    es
    pop    dx
    pop    cx
    pop    bx
    pop    ax
    pop    bp
    retf
_setup_overlay_1235_0191 endp

; [1235:028C] far: void setup_overlay_1235_028c(). Ends one level of
; setup_overlay_1235_0191; with the last one the area is cleared and, if it
; hid the pointer, the pointer is shown. AX is kept.
_setup_overlay_1235_028c proc far
    push   ax
cursor_028d:
    cmp    word ptr [_setup_cursor_lock],00h
    jne cursor_028d
    inc    word ptr [_setup_cursor_lock]

    ; AL = level; without one, or with more left, only store it
    mov    ax,[_setup_cursor_update_flags]
    cmp    al,00h
    je cursor_02c2
    dec    al
    jne cursor_02c2
    test   ax,04000h
    je cursor_02bf
    push   word ptr [_setup_cursor_page+2]
    push   word ptr [_setup_cursor_page]
    call   Dword ptr [_setup_cursor_select]
    add    sp,04h
    push   cs
    call near ptr _setup_1235_0068
    call   Dword ptr [_setup_cursor_commit]
cursor_02bf:
    mov    ax,00h
cursor_02c2:
    mov    [_setup_cursor_update_flags],ax
    dec    word ptr [_setup_cursor_lock]
    pop    ax
    retf
_setup_overlay_1235_028c endp
CURSOR_TEXT ends
end
