; Reconstructed 0817:000C..0472 pointer, overlap copy and clipped blit module.
; Writable CS scratch makes move non-reentrant. No special-segment dispatch.
_DATA segment word public 'DATA'
extrn _setup_blit_callback:dword
_DATA ends
DGROUP group _DATA
PTRCORE_TEXT segment byte public 'CODE'
assume cs:PTRCORE_TEXT, es:DGROUP
public _setup_pointer_normalize, _setup_pointer_alias, _setup_0817_007b, _setup_pointer_difference, _setup_pointer_move, _setup_pointer_swap32, _setup_pointer_swap16
copy_source dd 0
copy_source_end dd 0
copy_destination dd 0
copy_destination_end dd 0
copy_chunks dw 0
copy_remaining dw 0

_setup_pointer_normalize:
    push   bp
    mov    bp,sp
    mov    dx,word ptr [bp+08h]
    mov    ax,word ptr [bp+06h]
    mov    bx,ax
    mov    cl,04h
    shr    bx,cl
    add    dx,bx
    and    ax,0fh
    pop    bp
    retf

_setup_pointer_alias:
    push   bp
    mov    bp,sp
    mov    dx,word ptr [bp+08h]
    xor    bx,bx
    shl    dx,1
    rcl    bx,1
    shl    dx,1
    rcl    bx,1
    shl    dx,1
    rcl    bx,1
    shl    dx,1
    rcl    bx,1
    add    dx,word ptr [bp+06h]
    adc    bx,00h
    mov    ax,dx
    and    ax,0fh
    add    ax,0fff0h
    shr    bx,1
    rcr    dx,1
    shr    bx,1
    rcr    dx,1
    shr    bx,1
    rcr    dx,1
    shr    bx,1
    rcr    dx,1
    add    dx,0f001h
    cmp    ax,0ffffh
    jne L0079
    inc    dx
    sub    ax,010h
L0079:
    pop    bp
    retf

_setup_0817_007b:
    push   bp
    mov    bp,sp
    mov    dx,word ptr [bp+08h]
    xor    bx,bx
    shl    dx,1
    rcl    bx,1
    shl    dx,1
    rcl    bx,1
    shl    dx,1
    rcl    bx,1
    shl    dx,1
    rcl    bx,1
    add    dx,word ptr [bp+06h]
    adc    bx,00h
    add    dx,word ptr [bp+0ah]
    adc    bx,word ptr [bp+0ch]
    mov    ax,dx
    and    ax,0fh
    shr    bx,1
    rcr    dx,1
    shr    bx,1
    rcr    dx,1
    shr    bx,1
    rcr    dx,1
    shr    bx,1
    rcr    dx,1
    pop    bp
    retf

_setup_pointer_difference:
    push   bp
    mov    bp,sp
    mov    ax,word ptr [bp+08h]
    mov    dx,00h
    shl    ax,1
    rcl    dx,1
    shl    ax,1
    rcl    dx,1
    shl    ax,1
    rcl    dx,1
    shl    ax,1
    rcl    dx,1
    add    ax,word ptr [bp+06h]
    adc    dx,00h
    mov    bx,word ptr [bp+0ch]
    mov    cx,00h
    shl    bx,1
    rcl    cx,1
    shl    bx,1
    rcl    cx,1
    shl    bx,1
    rcl    cx,1
    shl    bx,1
    rcl    cx,1
    add    bx,word ptr [bp+0ah]
    adc    cx,00h
    sub    ax,bx
    sbb    dx,cx
    pop    bp
    retf

_setup_pointer_move:
; Arguments: destination, source, length. A length of one uses stale scratch
; pointers because the original skips initialization before its tiny-copy path.
    push   bp
    mov    bp,sp
    push   ds
    push   si
    push   di
    cld
    mov    ax,word ptr [bp+0eh]
    mov    dx,word ptr [bp+010h]
    sub    ax,02h
    sbb    dx,00h
    jae L010F
    jmp near ptr move_short_length
L010F:
    les    di,dword ptr [bp+0ah]
    push   ax
    push   bx
    mov    ax,es
    mov    bx,di
    shr    bx,1
    shr    bx,1
    shr    bx,1
    shr    bx,1
    add    ax,bx
    mov    es,ax
    and    di,0fh
    pop    bx
    pop    ax
    mov    word ptr cs:copy_source,di
    mov    word ptr cs:copy_source+2,es
    push   bx
    push   cx
    mov    bx,es
    xor    cx,cx
    shl    bx,1
    rcl    cx,1
    shl    bx,1
    rcl    cx,1
    shl    bx,1
    rcl    cx,1
    shl    bx,1
    rcl    cx,1
    add    bx,di
    adc    cx,00h
    add    bx,ax
    adc    cx,dx
    mov    di,bx
    and    di,0fh
    shr    cx,1
    rcr    bx,1
    shr    cx,1
    rcr    bx,1
    shr    cx,1
    rcr    bx,1
    shr    cx,1
    rcr    bx,1
    mov    es,bx
    pop    cx
    pop    bx
    mov    word ptr cs:copy_source_end,di
    mov    word ptr cs:copy_source_end+2,es
    les    di,dword ptr [bp+06h]
    push   ax
    push   bx
    mov    ax,es
    mov    bx,di
    shr    bx,1
    shr    bx,1
    shr    bx,1
    shr    bx,1
    add    ax,bx
    mov    es,ax
    and    di,0fh
    pop    bx
    pop    ax
    mov    word ptr cs:copy_destination,di
    mov    word ptr cs:copy_destination+2,es
    push   bx
    push   cx
    mov    bx,es
    xor    cx,cx
    shl    bx,1
    rcl    cx,1
    shl    bx,1
    rcl    cx,1
    shl    bx,1
    rcl    cx,1
    shl    bx,1
    rcl    cx,1
    add    bx,di
    adc    cx,00h
    add    bx,ax
    adc    cx,dx
    mov    di,bx
    and    di,0fh
    shr    cx,1
    rcr    bx,1
    shr    cx,1
    rcr    bx,1
    shr    cx,1
    rcr    bx,1
    shr    cx,1
    rcr    bx,1
    mov    es,bx
    pop    cx
    pop    bx
    mov    word ptr cs:copy_destination_end,di
    mov    word ptr cs:copy_destination_end+2,es
    mov    ax,word ptr [bp+0eh]
    mov    dx,word ptr [bp+010h]
    mov    bx,0ffe0h
    div    bx
    mov    cs:copy_chunks,ax
    mov    word ptr cs:copy_remaining,dx
    mov    ax,word ptr cs:copy_source+2
    cmp    ax,word ptr cs:copy_destination+2
    ja move_forward
    jb move_backward
    mov    ax,word ptr cs:copy_source
    cmp    ax,word ptr cs:copy_destination
    ja move_forward
    jb move_backward
    jne move_forward
    jmp near ptr move_done
move_forward:
    lds    si,dword ptr cs:copy_source
    les    di,dword ptr cs:copy_destination
    cmp    word ptr cs:copy_chunks,00h
    je L025A
L0220:
    mov    cx,07ff0h
    rep movsw
    push   ax
    push   bx
    mov    ax,ds
    mov    bx,si
    shr    bx,1
    shr    bx,1
    shr    bx,1
    shr    bx,1
    add    ax,bx
    mov    ds,ax
    and    si,0fh
    pop    bx
    pop    ax
    push   ax
    push   bx
    mov    ax,es
    mov    bx,di
    shr    bx,1
    shr    bx,1
    shr    bx,1
    shr    bx,1
    add    ax,bx
    mov    es,ax
    and    di,0fh
    pop    bx
    pop    ax
    dec    word ptr cs:copy_chunks
    jne L0220
L025A:
    mov    cx,word ptr cs:copy_remaining
    shr    cx,1
    rep movsw
    rcl    cx,1
    rep movsb
    jmp near ptr move_done
move_backward:
    std
    lds    si,dword ptr cs:copy_source_end
    les    di,dword ptr cs:copy_destination_end
    cmp    word ptr cs:copy_chunks,00h
    jne L0280
    jmp near ptr L0315
L0280:
    push   ax
    push   bx
    mov    ax,ds
    xor    bx,bx
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    add    ax,si
    adc    bx,00h
    mov    si,ax
    and    si,0fh
    add    si,0fff0h
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    add    ax,0f001h
    cmp    si,0ffffh
    jne L02BF
    inc    ax
    sub    si,010h
L02BF:
    mov    ds,ax
    pop    bx
    pop    ax
    push   ax
    push   bx
    mov    ax,es
    xor    bx,bx
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    add    ax,di
    adc    bx,00h
    mov    di,ax
    and    di,0fh
    add    di,0fff0h
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    add    ax,0f001h
    cmp    di,0ffffh
    jne L0302
    inc    ax
    sub    di,010h
L0302:
    mov    es,ax
    pop    bx
    pop    ax
    mov    cx,07ff0h
    rep movsw
    dec    word ptr cs:copy_chunks
    je L0315
    jmp near ptr L0280
L0315:
    push   ax
    push   bx
    mov    ax,ds
    xor    bx,bx
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    add    ax,si
    adc    bx,00h
    mov    si,ax
    and    si,0fh
    add    si,0fff0h
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    add    ax,0f001h
    cmp    si,0ffffh
    jne L0354
    inc    ax
    sub    si,010h
L0354:
    mov    ds,ax
    pop    bx
    pop    ax
    push   ax
    push   bx
    mov    ax,es
    xor    bx,bx
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    shl    ax,1
    rcl    bx,1
    add    ax,di
    adc    bx,00h
    mov    di,ax
    and    di,0fh
    add    di,0fff0h
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    shr    bx,1
    rcr    ax,1
    add    ax,0f001h
    cmp    di,0ffffh
    jne L0397
    inc    ax
    sub    di,010h
L0397:
    mov    es,ax
    pop    bx
    pop    ax
    mov    cx,word ptr cs:copy_remaining
    shr    cx,1
    rep movsw
    rcl    cx,1
    inc    si
    inc    di
    rep movsb
move_done:
    cld
    pop    di
    pop    si
    pop    ds
    pop    bp
    retf
move_short_length:
    cmp    ax,0ffffh
    jne move_done
    lds    si,dword ptr cs:copy_source
    les    di,dword ptr cs:copy_destination
    movs   byte ptr es:[di],byte ptr ds:[si]
    jmp short move_done

_setup_pointer_swap32:
    push   bp
    mov    bp,sp
    mov    dx,word ptr [bp+06h]
    mov    ax,word ptr [bp+08h]
    xchg   al,ah
    xchg   dl,dh
    pop    bp
    retf

_setup_pointer_swap16:
    push   bp
    mov    bp,sp
    mov    ax,word ptr [bp+06h]
    xchg   al,ah
    pop    bp
    retf

PTRCORE_TEXT ends
end
