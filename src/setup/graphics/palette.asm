; Complete DAC/color-step/random unit, 126E:0000..0115.
; Palette ABI consumes only the far pointer, scanning all768 bytes.
; Changed ranges round to complete colors and emit at most258 bytes per edge.
; CLI protects transfer; PUSHF/POPF restores caller IF. DF remains clear.
; Step-color uses unsigned byte differences and returns AX0/1.
; RNG mutates exactly the three contiguous bytes15F2..15F4.
_DATA segment word public 'DATA'
extrn _setup_tick_parameter:word,_setup_palette_current:byte,_setup_recording_seed_b:word
_DATA ends
DGROUP group _DATA
DACCORE_TEXT segment byte public 'CODE'
assume cs:DACCORE_TEXT,ds:DGROUP
public _setup_126e_0000,_setup_palette_step_color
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
    mov    bx,word ptr [_setup_tick_parameter]
    and    bl,01h
    shl    bl,1
    shl    bl,1
    shl    bl,1
    push   ds
    pop    es
    mov    di,offset _setup_palette_current
    lds    si,Dword ptr [bp+06h]
    mov    word ptr [bp-02h],0300h
dac_0029:
    mov    cx,word ptr [bp-02h]
    repe cmpsb
    je     dac_0090
    dec    si
    dec    di
    inc    cx
    xor    dx,dx
    mov    ax,cx
    mov    cx,03h
    div    cx
    or     dx,dx
    je     dac_0046
    neg    dx
    add    dx,03h
    inc    ax
dac_0046:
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
    sub    si,dx
    sub    di,dx
    neg    ax
    add    ax,0100h
    mov    dx,03c8h
    out    dx,al
    mov    dx,03dah
dac_0071:
    in     al,dx
    and    al,08h
    xor    al,bl
    je     dac_0071
dac_0078:
    in     al,dx
    and    al,08h
    xor    al,bl
    jne    dac_0078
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
_setup_palette_step_color proc far
    push   bp
    mov    bp,sp
    sub    sp,02h
    push   bx
    push   cx
    push   es
    push   di
    push   si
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
    sub    al,byte ptr es:[di]
    je     dac_00de
    mov    word ptr [bp-02h],01h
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
