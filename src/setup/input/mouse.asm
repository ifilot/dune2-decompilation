; mouse unit at109B:000C..0371.
_DATA segment word public 'DATA'
extrn _setup_recording_input_flag:byte
extrn _setup_overlay_loaded_flag:byte
extrn _setup_mouse_lock:byte
extrn _setup_recording_mode:byte
extrn _setup_file_activity:byte
extrn _setup_mouse_x_doubled:byte
extrn _setup_input_flags:byte
extrn _setup_input_mouse_hidden:byte
extrn _setup_mouse_global_08ce:byte
extrn _setup_mouse_global_08d2:byte
extrn _setup_mouse_global_08d0:byte
extrn _setup_mouse_global_08d4:byte
extrn _setup_recording_input_x:byte
extrn _setup_recording_input_y:byte
extrn _setup_mouse_hide_depth:byte
extrn _setup_mouse_last_x:byte
extrn _setup_mouse_last_y:byte
extrn _setup_mouse_region_flags:byte
extrn _setup_mouse_callback_buffer_segment:byte
extrn _setup_mouse_callback_buffer:byte
extrn _setup_mouse_position_callback:byte
extrn _setup_mouse_page_callback:byte
extrn _setup_mouse_region_left:byte
extrn _setup_mouse_region_right:byte
extrn _setup_mouse_region_top:byte
extrn _setup_mouse_region_bottom:byte
extrn _setup_mouse_x_max:byte
extrn _setup_mouse_y_max:byte
extrn _setup_overlay_input_flag:byte
_DATA ends
DGROUP group _DATA
extrn _setup_10d2_0a48:far
extrn _setup_1235_0008:far
extrn _setup_1235_0068:far
MOUSE_INPUT_TEXT segment byte public 'CODE'
assume cs:MOUSE_INPUT_TEXT, ds:DGROUP
public mouse_button_event
public _setup_mouse_callback
public _setup_109b_01db
public _setup_109b_0224
public _setup_109b_02bd
public _setup_mouse_inside
public _setup_mouse_interrupt_enable
public _setup_mouse_interrupt_disable
public _setup_mouse_callback_buffer_set
public _setup_mouse_callback_buffer_get

mouse_button_event:
    push   bp
    mov    bp,sp
    sub    sp,02h
    push   bx
    mov    word ptr [bp-02h],02dh
    mov    bx,word ptr [bp+04h]
    mov    ax,bx
    xor    bl,byte ptr ds:[_setup_recording_input_flag]
    je mouse_branch_004c
    mov    byte ptr ds:[_setup_recording_input_flag],al
    test   bl,02h
    je mouse_branch_0039
    mov    word ptr [bp-02h],042h
    test   al,02h
    jne mouse_branch_0039
    or     word ptr [bp-02h],0800h

mouse_branch_0039:
    test   bl,01h
    je mouse_branch_004c
    mov    word ptr [bp-02h],041h
    test   al,01h
    jne mouse_branch_004c
    or     word ptr [bp-02h],0800h

mouse_branch_004c:
    mov    ax,word ptr [bp-02h]
    pop    bx
    mov    sp,bp
    pop    bp
    ret

_setup_mouse_callback:
    push   bp
    mov    bp,sp
    sub    sp,04h
    push   ax
    push   bx
    push   cx
    push   dx
    push   ds
    push   si
    push   es
    push   di
    mov    word ptr [bp-04h],bx
    mov    word ptr [bp-02h],ax
    mov    ax,seg _setup_recording_input_flag
    mov    ds,ax
    cmp    byte ptr ds:[_setup_overlay_loaded_flag],00h
    jne mouse_branch_00ca
    cmp    byte ptr ds:[_setup_mouse_lock],00h
    je mouse_branch_00ca
    cmp    byte ptr ds:[_setup_recording_mode],01h
    jne mouse_branch_0089
    cmp    byte ptr ds:[_setup_file_activity],00h
    jne mouse_branch_00ca

mouse_branch_0089:
    cmp    word ptr ds:[_setup_mouse_x_doubled],01h
    jne mouse_branch_0092
    shr    cx,1

mouse_branch_0092:
    cmp    cx,013fh
    jbe mouse_branch_009b
    mov    cx,013fh

mouse_branch_009b:
    cmp    byte ptr ds:[_setup_recording_mode],00h
    jne mouse_branch_00bc
    test   word ptr ds:[_setup_input_flags],01000h
    jne mouse_branch_00bc
    push   word ptr [bp-04h]
    call near ptr mouse_button_event
    add    sp,02h
    push   ax
nosmart
    call far ptr _setup_10d2_0a48
smart
    add    sp,02h

mouse_branch_00bc:
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je mouse_branch_00ca
    cmp    word ptr ds:[_setup_input_mouse_hidden],00h
    je mouse_branch_00cd

mouse_branch_00ca:
    jmp near ptr mouse_branch_01c3

mouse_branch_00cd:
    mov    word ptr ds:[_setup_input_mouse_hidden],01h
    cmp    word ptr ds:[_setup_mouse_global_08ce],00h
    je mouse_branch_00f3
    mov    ax,cx
    mov    cx,dx
    sub    ax,word ptr ds:[_setup_mouse_global_08d2]
    mov    bx,word ptr ds:[_setup_mouse_global_08ce]
    cwd
    idiv   bx
    imul   bx
    add    ax,word ptr ds:[_setup_mouse_global_08d2]
    mov    dx,cx
    mov    cx,ax

mouse_branch_00f3:
    cmp    word ptr ds:[_setup_mouse_global_08d0],00h
    je mouse_branch_010f
    mov    ax,dx
    sub    ax,word ptr ds:[_setup_mouse_global_08d4]
    mov    bx,word ptr ds:[_setup_mouse_global_08d0]
    cwd
    idiv   bx
    imul   bx
    add    ax,word ptr ds:[_setup_mouse_global_08d4]
    mov    dx,ax

mouse_branch_010f:
    mov    word ptr ds:[_setup_recording_input_x],cx
    mov    word ptr ds:[_setup_recording_input_y],dx
    cmp    byte ptr ds:[_setup_recording_mode],02h
    je mouse_branch_013f
    cmp    byte ptr ds:[_setup_recording_mode],00h
    je mouse_branch_013f
    test   word ptr ds:[_setup_input_flags],01000h
    jne mouse_branch_013f
    push   word ptr [bp-04h]
    call near ptr mouse_button_event
    add    sp,02h
    push   ax
nosmart
    call far ptr _setup_10d2_0a48
smart
    add    sp,02h

mouse_branch_013f:
    cmp    word ptr ds:[_setup_mouse_hide_depth],00h
    jne mouse_branch_01b5
    cmp    word ptr ds:[_setup_mouse_last_x],cx
    jne mouse_branch_0152
    cmp    word ptr ds:[_setup_mouse_last_y],dx
    je mouse_branch_01b5

mouse_branch_0152:
    mov    ax,word ptr ds:[_setup_mouse_region_flags]
    and    ax,0c000h
    cmp    ax,0c000h
    je mouse_branch_017d
    push   word ptr ds:[_setup_mouse_callback_buffer_segment]
    push   word ptr ds:[_setup_mouse_callback_buffer]
    call   Dword ptr ds:[_setup_mouse_position_callback]
    add    sp,04h
nosmart
    call far ptr _setup_1235_0008
smart
    call   Dword ptr ds:[_setup_mouse_page_callback]
    test   word ptr ds:[_setup_mouse_region_flags],08000h
    je mouse_branch_019d

mouse_branch_017d:
    cmp    cx,word ptr ds:[_setup_mouse_region_left]
    jb mouse_branch_019d
    cmp    cx,word ptr ds:[_setup_mouse_region_right]
    ja mouse_branch_019d
    cmp    dx,word ptr ds:[_setup_mouse_region_top]
    jb mouse_branch_019d
    cmp    dx,word ptr ds:[_setup_mouse_region_bottom]
    ja mouse_branch_019d
    or     word ptr ds:[_setup_mouse_region_flags],04000h
    jmp short mouse_branch_01b5

mouse_branch_019d:
    push   word ptr ds:[_setup_mouse_callback_buffer_segment]
    push   word ptr ds:[_setup_mouse_callback_buffer]
    call   Dword ptr ds:[_setup_mouse_position_callback]
    add    sp,04h
nosmart
    call far ptr _setup_1235_0068
smart
    call   Dword ptr ds:[_setup_mouse_page_callback]

mouse_branch_01b5:
    mov    word ptr ds:[_setup_mouse_last_x],cx
    mov    word ptr ds:[_setup_mouse_last_y],dx
    mov    word ptr ds:[_setup_input_mouse_hidden],00h

mouse_branch_01c3:
    pop    di
    pop    es
    pop    si
    pop    ds
    pop    dx
    pop    cx
    pop    bx
    pop    ax
    mov    sp,bp
    pop    bp
    retf

mouse_record_size:
    db 008h,000h,000h,000h

mouse_record:
    rept 8
        db 0
    endm

_setup_109b_01db:
    push   bp
    mov    bp,sp
    sub    sp,02h
    push   ax
    push   bx
    push   cx
    push   dx
    push   ds
    push   si
    push   es
    push   di
    mov    cx,word ptr ds:[_setup_recording_input_x]
    mov    ax,word ptr ds:[_setup_mouse_last_x]
    sub    ax,cx
    jae mouse_branch_01f6
    neg    ax

mouse_branch_01f6:
    cmp    ax,01h
    jge mouse_branch_020d
    mov    cx,word ptr ds:[_setup_recording_input_y]
    mov    ax,word ptr ds:[_setup_mouse_last_y]
    sub    ax,cx
    jae mouse_branch_0208
    neg    ax

mouse_branch_0208:
    cmp    ax,01h
    jl mouse_branch_0218

mouse_branch_020d:
    mov    cx,word ptr ds:[_setup_recording_input_x]
    mov    dx,word ptr ds:[_setup_recording_input_y]
    jmp near ptr mouse_branch_00cd

mouse_branch_0218:
    pop    di
    pop    es
    pop    si
    pop    ds
    pop    dx
    pop    cx
    pop    bx
    pop    ax
    mov    sp,bp
    pop    bp
    retf

_setup_109b_0224:
    push   bx
    push   cx
    push   dx
    push   es
    mov    ax,03533h
    int    021h
    mov    word ptr ds:[_setup_recording_input_x],0a0h
    mov    word ptr ds:[_setup_recording_input_y],064h
    mov    word ptr ds:[_setup_mouse_hide_depth],01h
    mov    word ptr ds:[_setup_mouse_region_flags],00h
    mov    word ptr ds:[_setup_mouse_x_max],013fh
    mov    word ptr ds:[_setup_mouse_y_max],0c7h
    mov    ax,es
    or     ax,bx
    je mouse_branch_025f
    mov    bl,byte ptr es:[bx]
    cmp    bl,0cfh
    jne mouse_branch_0269

mouse_branch_025f:
    mov    ax,00h
    mov    byte ptr ds:[_setup_overlay_input_flag],00h
    jmp short mouse_branch_02b8

mouse_branch_0269:
    mov    ax,00h
    int    033h
    cmp    ax,0ffffh
    jne mouse_branch_025f
    mov    word ptr ds:[_setup_mouse_x_doubled],00h
    mov    ax,03h
    int    033h
    cmp    cx,0a0h
    je mouse_branch_028a
    mov    word ptr ds:[_setup_mouse_x_doubled],01h

mouse_branch_028a:
    mov    cx,0a0h
    mov    dx,064h
    mov    byte ptr ds:[_setup_overlay_input_flag],01h
    mov    byte ptr ds:[_setup_overlay_loaded_flag],01h
    cmp    word ptr ds:[_setup_mouse_x_doubled],01h
    jne mouse_branch_02a3
    shl    cx,1

mouse_branch_02a3:
    mov    ax,04h
    int    033h
    mov    ax,0ch
    mov    cx,01fh
    push   cs
    pop    es
    mov    dx,offset _setup_mouse_callback
    int    033h
    mov    ax,01h

mouse_branch_02b8:
    pop    es
    pop    dx
    pop    cx
    pop    bx
    retf

_setup_109b_02bd:
    push   ax
    push   cx
    push   dx
    push   es
    cmp    byte ptr ds:[_setup_overlay_input_flag],00h
    je mouse_branch_02d5
    mov    ax,0ch
    mov    cx,00h
    push   cs
    pop    es
    mov    dx,offset _setup_mouse_callback
    int    033h

mouse_branch_02d5:
    pop    es
    pop    dx
    pop    cx
    pop    ax
    retf

_setup_mouse_inside:
    push   bp
    mov    bp,sp
    push   bx
    push   cx
    push   dx
    push   di
    push   si
    mov    cx,word ptr [bp+06h]
    mov    si,word ptr [bp+0ah]
    mov    dx,word ptr [bp+08h]
    mov    di,word ptr [bp+0ch]

mouse_branch_02ee:
    cmp    word ptr ds:[_setup_input_mouse_hidden],00h
    jne mouse_branch_02ee
    inc    word ptr ds:[_setup_input_mouse_hidden]
    mov    ax,word ptr ds:[_setup_recording_input_x]
    mov    bx,word ptr ds:[_setup_recording_input_y]
    cmp    ax,cx
    jl mouse_branch_0315
    cmp    ax,si
    jg mouse_branch_0315
    cmp    bx,dx
    jl mouse_branch_0315
    cmp    bx,di
    jg mouse_branch_0315
    mov    ax,01h
    jmp short mouse_branch_0318

mouse_branch_0315:
    mov    ax,00h

mouse_branch_0318:
    dec    word ptr ds:[_setup_input_mouse_hidden]
    pop    si
    pop    di
    pop    dx
    pop    cx
    pop    bx
    pop    bp
    retf

_setup_mouse_interrupt_enable:
    sti
    retf

_setup_mouse_interrupt_disable:
    cli
    retf

_setup_mouse_callback_buffer_set:
    push   bp
    mov    bp,sp
    push   ax
    push   bx
    push   cx
    push   ds
    push   si
    push   es
    push   di
    pushf
    cld
    les    di,Dword ptr [bp+06h]
    mov    ax,seg _setup_recording_input_flag
    mov    ds,ax
    cli
    mov    si,word ptr ds:[_setup_mouse_callback_buffer]
    mov    cx,word ptr ds:[_setup_mouse_callback_buffer_segment]
    mov    word ptr ds:[_setup_mouse_callback_buffer],di
    mov    word ptr ds:[_setup_mouse_callback_buffer_segment],es
    jcxz mouse_branch_0355
    mov    ds,cx
    mov    cx,010h
    rep movsb

mouse_branch_0355:
    popf
    pop    di
    pop    es
    pop    si
    pop    ds
    pop    cx
    pop    bx
    pop    ax
    pop    bp
    retf

_setup_mouse_callback_buffer_get:
    push   ds
    pushf
    mov    ax,seg _setup_recording_input_flag
    mov    ds,ax
    cli
    mov    ax,word ptr ds:[_setup_mouse_callback_buffer]
    mov    dx,word ptr ds:[_setup_mouse_callback_buffer_segment]
    popf
    pop    ds
    retf
MOUSE_INPUT_TEXT ends
end
