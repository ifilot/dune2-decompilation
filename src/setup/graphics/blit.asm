; Reconstructed 0817:000C..0472 pointer, overlap copy and clipped blit module.
; Writable CS scratch makes move non-reentrant. No special-segment dispatch.
_DATA segment word public 'DATA'
extrn _setup_blit_callback:dword
_DATA ends
DGROUP group _DATA
BLIT_TEXT segment byte public 'CODE'
assume cs:BLIT_TEXT,es:DGROUP
public _setup_pointer_blit_clipped
_setup_pointer_blit_clipped:
    push   bp
    mov    bp,sp
    push   si
    push   di
    mov    si,word ptr [bp+06h]
    mov    di,word ptr [bp+0ah]
    cmp    word ptr [bp+0eh],028h
    jle L03F1
    mov    word ptr [bp+0eh],028h
L03F1:
    cmp    word ptr [bp+010h],0c8h
    jle L03FD
    mov    word ptr [bp+010h],0c8h
L03FD:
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
    or     di,di
    jge L041F
    sub    si,di
    add    word ptr [bp+0eh],di
    xor    di,di
L041F:
    cmp    word ptr [bp+08h],00h
    jge L0436
    mov    ax,word ptr [bp+08h]
    sub    word ptr [bp+0ch],ax
    mov    ax,word ptr [bp+08h]
    add    word ptr [bp+010h],ax
    mov    word ptr [bp+08h],00h
L0436:
    cmp    word ptr [bp+0ch],00h
    jge L044D
    mov    ax,word ptr [bp+0ch]
    sub    word ptr [bp+08h],ax
    mov    ax,word ptr [bp+0ch]
    add    word ptr [bp+010h],ax
    mov    word ptr [bp+0ch],00h
L044D:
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
