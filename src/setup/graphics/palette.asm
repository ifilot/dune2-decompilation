; Palette output: send the changed colours of a palette to the DAC of the VGA,
; and move one colour of a palette a step toward another.
;
; Segment 126E, 0000..00ED. The same source as
; src/dune2/engine/video/palstep.asm.
;
; Main data: setup_palette_current, the colours last sent to the DAC.
;
; How the routines relate: they do not call each other. A palette is 256
; colours of 3 bytes.
_DATA segment word public 'DATA'
extrn _setup_tick_parameter:word,_setup_palette_current:byte,_setup_recording_seed_b:word
_DATA ends
DGROUP group _DATA
DACCORE_TEXT segment byte public 'CODE'
assume cs:DACCORE_TEXT,ds:DGROUP
public _setup_126e_0000,_setup_palette_step_color

; [126E:0000] void far setup_126e_0000(const unsigned char far *palette)
; Writes to the DAC the colours that differ from the cache, and updates the
; cache. From the first colour that differs, up to 86 colours are sent in one
; go, without looking at them one by one; then the comparison goes on behind
; them. Each go first waits until the retrace bit changes to the state in
; setup_tick_parameter. If that is 0 (setup_retrace_sample saw the bit clear
; most of the time), the colours are sent when a retrace has just ended, not
; while it lasts. All registers it uses are kept; the direction flag is left
; clear.
; ORIGINAL: the C prototype and the callers also pass the first and last
; colour; they are not read.
_setup_126e_0000 proc far
    push   bp
    mov    bp,sp
    sub    sp,02h
    push   ax
    push   bx
    push   cx
    push   dx
    push   es
    push   di
    push   ds
    push   si
    cld

    ; BL = state of the retrace bit to wait for, 8 or 0.
    mov    bx,word ptr [_setup_tick_parameter]
    and    bl,01h
    shl    bl,1
    shl    bl,1
    shl    bl,1

    ; ES:DI = cache, DS:SI = the new palette.
    push   ds
    pop    es
    mov    di,offset _setup_palette_current
    lds    si,Dword ptr [bp+06h]
    mov    word ptr [bp-02h],0300h
dac_0029:
    mov    cx,word ptr [bp-02h]
    repe cmpsb
    je     dac_0090

    ; Step back to the byte that differs, CX = bytes from there on.
    dec    si
    dec    di
    inc    cx

    ; Round up to whole colours: AX = colours from this one to the end, DX =
    ; bytes of this colour in front of the differing byte.
    xor    dx,dx
    mov    ax,cx
    mov    cx,03h
    div    cx                           ; AX = colours, DX = bytes over
    or     dx,dx
    je     dac_0046
    neg    dx
    add    dx,03h
    inc    ax
dac_0046:
    ; CX = bytes to send, at most one chunk; remaining = what is left.
    mov    cx,ax
    add    cx,ax
    add    cx,ax
    mov    word ptr [bp-02h],00h
    cmp    cx,0102h
    jbe    dac_0061
    sub    cx,0102h
    mov    word ptr [bp-02h],cx
    mov    cx,0102h
dac_0061:
    ; To the start of the colour, and tell the DAC its number.
    sub    si,dx
    sub    di,dx
    neg    ax
    add    ax,0100h                     ; AL = first colour to write
    mov    dx,03c8h
    out    dx,al

    ; Wait for the retrace bit to change to the state in BL.
    mov    dx,03dah
dac_0071:
    ; First until it has the other state, then until it has this one.
    in     al,dx
    and    al,08h
    xor    al,bl
    je     dac_0071
dac_0078:
    in     al,dx
    and    al,08h
    xor    al,bl
    jne    dac_0078

    ; Send with interrupts off, copying each byte into the cache.
    mov    dx,03c9h
    pushf
    cli
dac_0084:
    lodsb
    stosb
    out    dx,al
    loop   dac_0084
    popf
    cmp    word ptr [bp-02h],00h
    jne    dac_0029
dac_0090:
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
_setup_126e_0000 endp

; [126E:009C] int far setup_palette_step_color(unsigned char far *palette,
;     int color, int goal)
; Moves each of the three components of colour number color one step toward
; that of colour number goal, both in the same palette. Returns 1 if any
; component differed, else 0. BX, CX, ES, DI and SI are kept. Nothing in the
; program calls it.
_setup_palette_step_color proc far
    push   bp
    mov    bp,sp
    sub    sp,02h
    push   bx
    push   cx
    push   es
    push   di
    push   si

    ; ES:DI = the colour, ES:SI = the goal; 3 bytes each.
    les    di,Dword ptr [bp+06h]
    mov    si,di
    mov    ax,word ptr [bp+0ah]
    add    di,ax
    add    di,ax
    add    di,ax
    mov    ax,word ptr [bp+0ch]
    add    si,ax
    add    si,ax
    add    si,ax
    mov    word ptr [bp-02h],00h
    mov    cx,03h
dac_00c6:
    mov    al,byte ptr es:[si]
    sub    al,byte ptr es:[di]          ; carry: goal below the component
    je     dac_00de
    mov    word ptr [bp-02h],01h

    ; Add 1; INC keeps the carry of the subtraction, and when it is set two
    ; DECs make the step a subtraction of 1.
    inc    byte ptr es:[di]
    jae    dac_00de
    dec    byte ptr es:[di]
    dec    byte ptr es:[di]
dac_00de:
    inc    di
    inc    si
    loop   dac_00c6
    mov    ax,word ptr [bp-02h]
    pop    si
    pop    di
    pop    es
    pop    cx
    pop    bx
    mov    sp,bp
    pop    bp
    retf
_setup_palette_step_color endp
DACCORE_TEXT ends
end
