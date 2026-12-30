; The mouse library: the handler the INT 33h driver calls, setup and removal
; of the driver, a test of the pointer against a rectangle and the two
; routines that set and get the pointer record.
;
; Segment 109B, 000C..0370. The same source as
; src/dune2/engine/input/mousedrv.asm.
;
; Main data (DGROUP): the pointer position setup_recording_input_x and _y, the
; position last handled (setup_mouse_last_x and _y), the lock
; setup_input_mouse_hidden, the hide depth, the area of
; setup_overlay_1235_0191 (setup_mouse_region_...) and the pointer record
; setup_mouse_callback_buffer. The byte setup_overlay_input_flag is 1 when
; there is a mouse, setup_overlay_loaded_flag is 1 while the services of the
; pointer are off, setup_mouse_lock is 1 while the callback is enabled, and
; setup_recording_input_flag holds the buttons that are down.
; setup_mouse_global_08ce to 08d4 are the grid of the position: step and
; origin, in x and in y.
;
; How the routines relate: setup_109b_0224 installs setup_mouse_callback,
; setup_109b_02bd removes it. The callback reports button changes to
; setup_10d2_0a48 (keyboard.asm) through mouse_button_event and moves the
; pointer with the services of graphics/cursor.asm. setup_109b_01db enters the
; callback half way to redraw at a position set by the program.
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

; [109B:000C] near: int mouse_button_event(int buttons), called by the
; callback only. Turns a change of the buttons into a key code in AX: 41h or
; 42h, with 800h when the button went up; 2Dh when neither changed. Stores the
; new state in setup_recording_input_flag.
; DEFECT: when both change at once only the left one is reported.
mouse_button_event:
    push   bp
    mov    bp,sp
    sub    sp,02h
    push   bx
    mov    word ptr [bp-02h],02dh
    mov    bx,word ptr [bp+04h]
    mov    ax,bx

    ; BL = the buttons that changed, AL = the buttons now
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

; [109B:0054] far, the event handler of INT 33h (never called by C). The
; driver gives AX = events, BX = buttons, CX = x, DX = y; every register used
; is kept.
;
; Nothing is done when the pointer services are off or not enabled, or while a
; file call runs during a recording. Otherwise the button change goes to the
; input queue, but not in a replay nor with input flag 1000h (the keypad is
; the mouse). Unless the lock is taken or a recording is replayed, the
; position is then stored and the pointer redrawn. While recording, the button
; change is queued only there, behind the test of the lock.
; ORIGINAL: the lock is tested and then set, not in one step, and is cleared,
; not counted down.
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
    ; to screen coordinates, x not beyond the right edge
    cmp    word ptr ds:[_setup_mouse_x_doubled],01h
    jne mouse_branch_0092
    shr    cx,1

mouse_branch_0092:
    cmp    cx,013fh
    jbe mouse_branch_009b
    mov    cx,013fh

mouse_branch_009b:
    ; Queue the button change now, unless a recording or a replay is on or the
    ; keypad stands in for the mouse (bit 1000h of setup_input_flags)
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
    ; CX,DX = position. setup_109b_01db enters here.
    mov    word ptr ds:[_setup_input_mouse_hidden],01h

    ; each coordinate with a grid step is moved to a grid point: (value -
    ; origin) / step * step + origin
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
    ; store the position; while recording, queue the buttons now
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
    ; Redraw only when the pointer is shown and has moved. A pointer hidden by
    ; an area is not taken off the screen again; one that is on the screen is
    ; removed, then drawn at the new place unless it is inside the area of
    ; setup_overlay_1235_0191. Hiding by an area also counts the depth up, so
    ; such a pointer normally ends at the first test and stays hidden until
    ; setup_overlay_1235_028c.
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
    ; inside the area (edges included): the pointer stays hidden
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
    ; outside the area: draw the pointer at the new place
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

; [109B:01CF] Twelve bytes of data between the routines; no reference to them
; was found.
mouse_record_size:
    db 008h,000h,000h,000h

mouse_record:
    rept 8
        db 0
    endm

; [109B:01DB] far: setup_109b_01db(). Draws the pointer again when
; setup_recording_input_x, setup_recording_input_y differ from the position
; last handled. It jumps into the callback at mouse_branch_00cd with the same
; registers pushed and leaves through the end of the callback.
; ORIGINAL: the lock is not tested on this way, and is cleared at the end.
; ORIGINAL: only 2 bytes of locals are made here; the callback's button word
; is not set. It is read only while recording, and the call in
; input/keyboard.asm is made during a replay.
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

    ; has the pointer moved by a pixel or more, in x or in y?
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
    ; CX, DX = the position, as the callback has it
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

; [109B:0224] far: setup_109b_0224(). Looks for a mouse driver, resets it,
; puts the pointer in the middle of the screen and installs the callback. AX =
; 1 when a driver is there, 0 when not. The pointer starts hidden (depth 1)
; and, with a driver, with the services off (setup_overlay_loaded_flag = 1)
; until the graphics driver is started.
_setup_109b_0224:
    push   bx
    push   cx
    push   dx
    push   es
    mov    ax,03533h
    int    021h

    ; the state without a driver; ES:BX = the vector of interrupt 33h
    mov    word ptr ds:[_setup_recording_input_x],0a0h
    mov    word ptr ds:[_setup_recording_input_y],064h
    mov    word ptr ds:[_setup_mouse_hide_depth],01h
    mov    word ptr ds:[_setup_mouse_region_flags],00h
    mov    word ptr ds:[_setup_mouse_x_max],013fh
    mov    word ptr ds:[_setup_mouse_y_max],0c7h

    ; no driver: the vector is null or points at an IRET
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
    ; reset the driver; its answer tells if there is a mouse
    mov    ax,00h
    int    033h
    cmp    ax,0ffffh
    jne mouse_branch_025f
    mov    word ptr ds:[_setup_mouse_x_doubled],00h

    ; the driver reports the middle of the screen as 160 or as twice that
    mov    ax,03h
    int    033h
    cmp    cx,0a0h
    je mouse_branch_028a
    mov    word ptr ds:[_setup_mouse_x_doubled],01h

mouse_branch_028a:
    ; the pointer to the middle, in the driver's own x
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

    ; the callback, for movement and every button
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

; [109B:02BD] far: setup_109b_02bd(). Takes the callback out of the driver
; (event mask 0).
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

; [109B:02DA] far: int setup_mouse_inside(int left, int top, int right, int
; bottom). AX = 1 when the pointer is inside, edges included, signed
; comparisons; else 0. Waits for the lock and holds it while reading. Nothing
; in the program calls it.
_setup_mouse_inside:
    push   bp
    mov    bp,sp
    push   bx
    push   cx
    push   dx
    push   di
    push   si

    ; CX..SI = left..right, DX..DI = top..bottom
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

    ; AX, BX = the pointer; compare with the four edges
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

; [109B:0323] far: setup_mouse_interrupt_enable(), enables interrupts. Nothing
; in the program calls it.
_setup_mouse_interrupt_enable:
    sti
    retf

; [109B:0325] far: setup_mouse_interrupt_disable(), disables interrupts.
; Nothing in the program calls it.
_setup_mouse_interrupt_disable:
    cli
    retf

; [109B:0327] far: setup_mouse_callback_buffer_set(void far *record). Stores
; the far pointer of the pointer record; when there was one before, its 16
; bytes are copied to the new one. The graphics driver gets the address of
; this routine and of the next (setup_app_graphics_linkage in
; globals/mouse.asm), but no code of the program calls them: the pointer stays
; 0, and nothing shows the layout of the record. Clears the direction flag and
; disables interrupts for the time of the change; the flags are restored.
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

    ; no old record: nothing to copy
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

; [109B:035F] far: void far *setup_mouse_callback_buffer_get(). Returns the
; pointer of the record in DX:AX.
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
