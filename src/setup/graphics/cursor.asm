; Software cursor hide/show and update-region suppression, 1235:0008..02CB.
; Recovered mnemonic assembly: complete 707-byte original unit, no code-byte DBs.
; Raw entry points save caller registers and explicitly restore DGROUP in DS.
; Wrappers expose callback volatile registers; show/end do not preserve ES.
; Count overflow deliberately folds FFFF->1; nesting byte FF->1.
; Callback addresses/data selectors are ordinary symbolic OMF fixups.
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
    cmp    word ptr [_setup_cursor_hide_count],00h
    jne cursor_0056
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

; Clip a 320x200 cursor rectangle in eight-pixel horizontal units.
; Signed coordinate overflow and nonpositive sizes remain observable.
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

; Intersect the update region with nesting bounds; hide only on containment.
; Spin lock is interrupt-visible and is not an atomic exchange.
_setup_overlay_1235_0191 proc far
    push   bp
    mov    bp,sp
    push   ax
    push   bx
    push   cx
    push   dx
    push   es
    push   di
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
    mov    bx,word ptr [_setup_cursor_height]
    sub    bx,word ptr [_setup_cursor_hot_y]
    neg    bx
    add    bx,word ptr [bp+08h]
    jns cursor_01c4
    mov    bx,00h
cursor_01c4:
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

_setup_overlay_1235_028c proc far
    push   ax
cursor_028d:
    cmp    word ptr [_setup_cursor_lock],00h
    jne cursor_028d
    inc    word ptr [_setup_cursor_lock]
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
