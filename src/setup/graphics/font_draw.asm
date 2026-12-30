; Drawing of a text in the current font, glyph by glyph, with its line breaks.
; The glyphs themselves are drawn by the graphics driver.
;
; Segment 127F, 0006..00F1. The same source as
; src/dune2/engine/text/textdraw.asm.
;
; Main data: setup_font_current; setup_width_base and
; setup_geometry_y_spacing, added to each glyph width and line height;
; setup_font_draw_colors.
;
; How it works: the two colours are handed to the driver as its colours 0 and
; 1 (setup_palette_callback16), then setup_font_glyph_callback is called for
; each character.
_DATA segment word public 'DATA'
extrn _setup_font_current:dword,_setup_palette_callback16:dword,_setup_font_glyph_callback:dword
extrn _setup_geometry_y_spacing:word,_setup_width_base:word
_DATA ends
DGROUP group _DATA
FONT_DRAW_TEXT segment byte public 'CODE'
assume cs:FONT_DRAW_TEXT,ds:DGROUP
public _setup_font_draw_colors,_setup_font_draw

; The background and the foreground colour of the text being drawn, in the
; code segment.
_setup_font_draw_colors db 0,0

; [127F:0008] void far setup_font_draw(const char far *text, int x, int y,
;     int foreground, int background)
; Draws a text that ends with a 0 byte at (x, y) of the screen. A negative x
; or y counts as 0; nothing is drawn if x or y is off the screen, or if there
; is no current font. A carriage return starts a new line at the first x, and
; so does a glyph that would pass the right edge. Drawing stops below the last
; row. All registers it uses are kept.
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

    ; ES:DI = the font; take its width table and the glyph height.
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

    ; ES:SI = the text, BX = x, CX = y, clamped and checked.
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

    ; Store the colours and give them to the driver as the colours 0 to 1:
    ; setup_palette_callback16(setup_font_draw_colors, 0, 1).
    mov    ax,word ptr [bp+0eh]
    mov    cs:[_setup_font_draw_colors+1],al
    mov    ax,word ptr [bp+010h]
    mov    cs:[_setup_font_draw_colors],al
    mov    ax,01h                       ; last colour index
    push   ax
    xor    ax,ax                        ; first colour index
    push   ax
    push   cs
    mov ax,offset _setup_font_draw_colors
    push   ax
    call   Dword ptr [_setup_palette_callback16]
    add    sp,08h
font_0080:
    ; One character. A carriage return: back to the first x, one line down.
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
    ; [bp-4] = width of this glyph + setup_width_base; DX = x after it.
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

    ; Past the right edge: wrap. Below the screen: stop.
    cmp    dx,0140h
    jbe    font_00ca
    mov    bx,word ptr [bp-0ah]
    add    cx,word ptr [bp-06h]
    add    cx,word ptr [_setup_geometry_y_spacing]
font_00ca:
    cmp    cx,0c8h
    jae    font_00e7

    ; setup_font_glyph_callback(character, x, y). x and y are the pushed BX
    ; and CX, so only the character is removed after the call, then both come
    ; back.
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
