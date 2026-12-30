; Complete cursor position/clamping unit, normalized 1261:000C..00CF.
; Physical unit bounds are exact; no external CS identity for wrappers found.
; Near helper consumes CX/DX. Far wrappers preserve them and hold cursor lock.
; Signed clamps store input globals before optional INT33 function04.
; Cursor redraw decision reads input globals again after the interrupt.
_DATA segment word public 'DATA'
extrn _setup_cursor_commit:dword
extrn _setup_cursor_lock:word
extrn _setup_cursor_page:dword
extrn _setup_cursor_select:dword
extrn _setup_mouse_bottom:word
extrn _setup_mouse_drawn_x:word
extrn _setup_mouse_drawn_y:word
extrn _setup_mouse_left:word
extrn _setup_mouse_right:word
extrn _setup_mouse_scale_mode:word
extrn _setup_mouse_top:word
extrn _setup_overlay_input_flag:byte
extrn _setup_recording_input_x:word
extrn _setup_recording_input_y:word
_DATA ends
DGROUP group _DATA
extrn _setup_1235_0008:far,_setup_1235_0068:far
MOUSE_POSITION_TEXT segment byte public 'CODE'
assume cs:MOUSE_POSITION_TEXT,ds:DGROUP
public _setup_mouse_apply,_setup_mouse_position,_setup_mouse_move
_setup_mouse_apply proc near
    cmp    cx,word ptr [_setup_mouse_left]
    jl     mouse_001e
    cmp    cx,word ptr [_setup_mouse_right]
    jle    mouse_0022
    mov    cx,word ptr [_setup_mouse_right]
    jmp short mouse_0022
mouse_001e:
    mov    cx,word ptr [_setup_mouse_left]
mouse_0022:
    mov    word ptr [_setup_recording_input_x],cx
    cmp    dx,word ptr [_setup_mouse_top]
    jl     mouse_0038
    cmp    dx,word ptr [_setup_mouse_bottom]
    jle    mouse_003c
    mov    dx,word ptr [_setup_mouse_bottom]
    jmp short mouse_003c
mouse_0038:
    mov    dx,word ptr [_setup_mouse_top]
mouse_003c:
    mov    word ptr [_setup_recording_input_y],dx
    cmp    byte ptr [_setup_overlay_input_flag],00h
    je     mouse_0055
    cmp    word ptr [_setup_mouse_scale_mode],01h
    jne    mouse_0050
    shl    cx,1
mouse_0050:
    mov    ax,04h
    int    033h
mouse_0055:
    mov    ax,[_setup_recording_input_x]
    cmp    word ptr [_setup_mouse_drawn_x],ax
    jne    mouse_0067
    mov    ax,[_setup_recording_input_y]
    cmp    word ptr [_setup_mouse_drawn_y],ax
    je     mouse_0084
mouse_0067:
    push   word ptr [_setup_cursor_page+2]
    push   word ptr [_setup_cursor_page]
    call   Dword ptr [_setup_cursor_select]
    add    sp,04h
    call _setup_1235_0008
    call _setup_1235_0068
    call   Dword ptr [_setup_cursor_commit]
mouse_0084:
    ret
_setup_mouse_apply endp
_setup_mouse_position proc far
    push   bp
    mov    bp,sp
    push   cx
    push   dx
    mov    cx,word ptr [bp+06h]
    mov    dx,word ptr [bp+08h]
mouse_0090:
    cmp    word ptr [_setup_cursor_lock],00h
    jne    mouse_0090
    inc    word ptr [_setup_cursor_lock]
    call near ptr _setup_mouse_apply
    dec    word ptr [_setup_cursor_lock]
    pop    dx
    pop    cx
    pop    bp
    retf
_setup_mouse_position endp
_setup_mouse_move proc far
    push   bp
    mov    bp,sp
    push   cx
    push   dx
    mov    cx,word ptr [bp+06h]
    mov    dx,word ptr [bp+08h]
mouse_00b1:
    cmp    word ptr [_setup_cursor_lock],00h
    jne    mouse_00b1
    inc    word ptr [_setup_cursor_lock]
    add    cx,word ptr [_setup_recording_input_x]
    add    dx,word ptr [_setup_recording_input_y]
    call near ptr _setup_mouse_apply
    dec    word ptr [_setup_cursor_lock]
    pop    dx
    pop    cx
    pop    bp
    retf
_setup_mouse_move endp
MOUSE_POSITION_TEXT ends
end
