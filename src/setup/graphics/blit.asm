; Clipped copy of a rectangle from one screen page to another. The file is one
; routine.
;
; Segment 0854, 000B..00A1. In DUNE2.EXE the same routine is page_copy_rect,
; src/dune2/engine/video/clipcopy.c, where it can be read in C.
_DATA segment word public 'DATA'
extrn _setup_blit_callback:dword
_DATA ends
DGROUP group _DATA
BLIT_TEXT segment byte public 'CODE'
assume cs:BLIT_TEXT,es:DGROUP
public _setup_pointer_blit_clipped

; [0854:000B] Clip a rectangle at the left and top of the screen and let the
; graphics driver copy it.
;   void far setup_pointer_blit_clipped(int source_x, int source_y,
;       int target_x, int target_y, int width, int height, int source_page,
;       int target_page);
; source_x, target_x and width count columns of 8 pixels, the others rows. A
; negative position on either side moves both positions and shortens the
; rectangle. Nothing is copied if a start column is past the right edge. Width
; and height are limited to the screen before the clipping.
;
; ORIGINAL: a rectangle that starts on the screen and reaches past its right
; or bottom edge is passed on as it is.
_setup_pointer_blit_clipped:
    push   bp
    mov    bp,sp
    push   si
    push   di
    mov    si,word ptr [bp+06h]
    mov    di,word ptr [bp+0ah]

    ; At most 40 columns and 200 rows. SI = source_x, DI = target_x.
    cmp    word ptr [bp+0eh],028h
    jle L03F1
    mov    word ptr [bp+0eh],028h
L03F1:
    cmp    word ptr [bp+010h],0c8h
    jle L03FD
    mov    word ptr [bp+010h],0c8h
L03FD:
    ; source_x below 0.
    or     si,si
    jge L0408
    sub    di,si
    add    word ptr [bp+0eh],si
    xor    si,si
L0408:
    cmp    si,028h
    jge L0412
    cmp    di,028h
    jl L0414
L0412:
    jmp short L046E
L0414:
    ; target_x below 0.
    or     di,di
    jge L041F
    sub    si,di
    add    word ptr [bp+0eh],di
    xor    di,di
L041F:
    ; source_y below 0.
    cmp    word ptr [bp+08h],00h
    jge L0436
    mov    ax,word ptr [bp+08h]
    sub    word ptr [bp+0ch],ax
    mov    ax,word ptr [bp+08h]
    add    word ptr [bp+010h],ax
    mov    word ptr [bp+08h],00h
L0436:
    ; target_y below 0.
    cmp    word ptr [bp+0ch],00h
    jge L044D
    mov    ax,word ptr [bp+0ch]
    sub    word ptr [bp+08h],ax
    mov    ax,word ptr [bp+0ch]
    add    word ptr [bp+010h],ax
    mov    word ptr [bp+0ch],00h
L044D:
    ; Pass all eight on to the driver.
    push   word ptr [bp+014h]
    push   word ptr [bp+012h]
    push   word ptr [bp+010h]
    push   word ptr [bp+0eh]
    push   word ptr [bp+0ch]
    push   di
    push   word ptr [bp+08h]
    push   si
    mov ax,seg _setup_blit_callback
    mov    es,ax
    call dword ptr es:_setup_blit_callback
    add    sp,010h
L046E:
    pop    di
    pop    si
    pop    bp
    retf
BLIT_TEXT ends
end
