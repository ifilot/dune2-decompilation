; Complete font string drawing unit, 127F:0006..00F2.
; Two mutable CS color bytes precede the full234-byte mnemonic renderer.
; Cache font segment/base, width-table offset and height before palette callback.
; Glyph ABI: character word on stack, BX=x/CX=y, not ordinary C parameters.
; Initial signed clamps and subsequent unsigned wrap checks are intentional.
; CR adjusts cached line height/current spacing and resets starting X.
_DATA segment word public 'DATA'
extrn _setup_font_current:dword,_setup_palette_callback16:dword,_setup_font_glyph_callback:dword
extrn _setup_geometry_y_spacing:word,_setup_width_base:word
_DATA ends
DGROUP group _DATA
FONT_DRAW_TEXT segment byte public 'CODE'
assume cs:FONT_DRAW_TEXT,ds:DGROUP
public _setup_font_draw_colors,_setup_font_draw
_setup_font_draw_colors db 0,0
_setup_font_draw proc far
    push   bp
    mov    bp,sp
    sub    sp,0ah
    push   ax
    push   bx
    push   cx
    push   dx
    push   es
    push   di
    push   si
    les    di,Dword ptr [_setup_font_current]
    mov    ax,es
    or     ax,di
    je     font_0049
    mov    word ptr [bp-02h],es
    mov    ax,word ptr es:[di+08h]
    mov    word ptr [bp-08h],ax
    mov    bx,word ptr es:[di+04h]
    xor    ah,ah
    mov    al,byte ptr es:[bx+di+04h]
    mov    word ptr [bp-06h],ax
    les    si,Dword ptr [bp+06h]
    mov    bx,word ptr [bp+0ah]
    cmp    bx,00h
    jge    font_0043
    xor    bx,bx
font_0043:
    cmp    bx,0140h
    jb     font_004c
font_0049:
    jmp near ptr font_00e7
font_004c:
    mov    word ptr [bp-0ah],bx
    mov    cx,word ptr [bp+0ch]
    cmp    cx,00h
    jge    font_0059
    xor    cx,cx
font_0059:
    cmp    cx,0c8h
    jge    font_0049
    mov    ax,word ptr [bp+0eh]
    mov    cs:[_setup_font_draw_colors+1],al
    mov    ax,word ptr [bp+010h]
    mov    cs:[_setup_font_draw_colors],al
    mov    ax,01h
    push   ax
    xor    ax,ax
    push   ax
    push   cs
    mov ax,offset _setup_font_draw_colors
    push   ax
    call   Dword ptr [_setup_palette_callback16]
    add    sp,08h
font_0080:
    cmp    byte ptr es:[si],00h
    je     font_00e7
    cmp    byte ptr es:[si],0dh
    jne    font_0099
    mov    bx,word ptr [bp-0ah]
    add    cx,word ptr [bp-06h]
    add    cx,word ptr [_setup_geometry_y_spacing]
    inc    si
    jmp short font_0080
font_0099:
    push   es
    xor    ah,ah
    mov    al,byte ptr es:[si]
    mov    es,word ptr [bp-02h]
    push   bx
    mov    bx,word ptr [bp-08h]
    add    bx,ax
    xor    ah,ah
    mov    al,byte ptr es:[bx+di]
    pop    bx
    add    ax,word ptr [_setup_width_base]
    mov    word ptr [bp-04h],ax
    mov    dx,bx
    add    dx,ax
    pop    es
    cmp    dx,0140h
    jbe    font_00ca
    mov    bx,word ptr [bp-0ah]
    add    cx,word ptr [bp-06h]
    add    cx,word ptr [_setup_geometry_y_spacing]
font_00ca:
    cmp    cx,0c8h
    jae    font_00e7
    push   cx
    push   bx
    mov    al,byte ptr es:[si]
    xor    ah,ah
    push   ax
    call   Dword ptr [_setup_font_glyph_callback]
    add    sp,02h
    pop    bx
    pop    cx
    add    bx,word ptr [bp-04h]
    inc    si
    jmp short font_0080
font_00e7:
    pop    si
    pop    di
    pop    es
    pop    dx
    pop    cx
    pop    bx
    pop    ax
    mov    sp,bp
    pop    bp
    retf
_setup_font_draw endp
FONT_DRAW_TEXT ends
end
