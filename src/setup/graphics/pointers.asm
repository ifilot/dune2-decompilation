; The far pointer library: normalizing a segment:offset pair, adding a long to
; it, the distance between two pointers, a copy that allows the blocks to
; overlap, and the reversal of the bytes of a long or a word.
;
; Segment 0817, 000C..03DA. The same source as
; src/dune2/engine/memory/farptr.asm. Only setup_0817_007b is called.
;
; Main data: six scratch variables of the copy, in the code segment.
;
; All routines are far and take their arguments on the stack in the C way. A
; far result comes back in DX:AX. A "linear address" below is segment * 16 +
; offset. A pointer with a segment from F000h on gets no special treatment
; here, unlike in memory/copy.asm.
_DATA segment word public 'DATA'
extrn _setup_blit_callback:dword
_DATA ends
DGROUP group _DATA
PTRCORE_TEXT segment byte public 'CODE'
assume cs:PTRCORE_TEXT, es:DGROUP
public _setup_pointer_normalize, _setup_pointer_alias, _setup_0817_007b, _setup_pointer_difference, _setup_pointer_move, _setup_pointer_swap32, _setup_pointer_swap16

; Scratch of setup_pointer_move, in the code segment: the move is not
; reentrant. The two "end" pointers are the address of the last word of a
; block (start + length - 2).
copy_source dd 0
copy_source_end dd 0
copy_destination dd 0
copy_destination_end dd 0
copy_chunks dw 0                        ; whole pieces of 0FFE0h bytes
copy_remaining dw 0                     ; bytes left after them

; [0817:0020] void far *setup_pointer_normalize(void far *pointer)
; Returns the same address with an offset below 16. Destroys BX, CL. Nothing
; in the program calls it.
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

; [0817:0036] void far *setup_pointer_alias(void far *pointer)
; Returns the same address with an offset at the top of the segment,
; FFEFh..FFFEh, so that a copy going downwards has the whole segment below it.
; The offset is never FFFFh, where a word would cross the end of the segment:
; that address is written with FFEFh in the next segment. Destroys BX. Nothing
; in the program calls it.
; ORIGINAL: for a linear address below 0FFF0h the segment subtraction wraps
; round 16 bits.
_setup_pointer_alias:
    push   bp
    mov    bp,sp
    mov    dx,word ptr [bp+08h]
    xor    bx,bx

    ; BX:DX = linear address of the pointer.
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

    ; AX = the biased offset, DX = the paragraph number less 0FFFh.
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

; [0817:007B] void far *setup_0817_007b(void far *pointer,
;     unsigned long displacement)
; Returns pointer + displacement, normalized. The sum is made in 32 bits, so a
; negative long moves the pointer down. Destroys BX.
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

    ; Add the displacement, then split into paragraph and rest.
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

; [0817:00B6] long far setup_pointer_difference(void far *first,
;     void far *second)
; Returns the linear address of first less that of second. Destroys BX, CX.
; Nothing in the program calls it.
_setup_pointer_difference:
    push   bp
    mov    bp,sp

    ; DX:AX = linear address of first.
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

    ; CX:BX = linear address of second.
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

; [0817:00F7] void far setup_pointer_move(void far *destination,
;     void far *source, long length)
; Copies length bytes and allows the blocks to overlap: upwards when the
; source lies above the destination, downwards when it lies below, nothing
; when they are the same. Keeps BP, DS, SI, DI; destroys AX, BX, CX, DX, ES;
; leaves the direction flag clear. Nothing in the program calls it.
; DEFECT: a length of 1 skips the setting up of the scratch pointers and
; copies one byte between the ones that the call before left.
_setup_pointer_move:
    push   bp
    mov    bp,sp
    push   ds
    push   si
    push   di
    cld

    ; DX:AX = length - 2, the distance from the first word to the last. A
    ; borrow means a length of 0 or 1.
    mov    ax,word ptr [bp+0eh]
    mov    dx,word ptr [bp+010h]
    sub    ax,02h
    sbb    dx,00h
    jae L010F
    jmp near ptr move_short_length
L010F:
    ; copy_source = the source, normalized.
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

    ; copy_source_end = source + length - 2, normalized. CX:BX = the linear
    ; address: segment * 16 + offset, plus the distance.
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

    ; Back to a segment and an offset below 16.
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

    ; The same for the destination: copy_destination, normalized.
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

    ; copy_destination_end = destination + length - 2, normalized.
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

    ; Back to a segment and an offset below 16.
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

    ; Split the length into whole pieces and the rest.
    mov    ax,word ptr [bp+0eh]
    mov    dx,word ptr [bp+010h]
    mov    bx,0ffe0h
    div    bx
    mov    cs:copy_chunks,ax
    mov    word ptr cs:copy_remaining,dx

    ; Choose the direction by comparing the normalized pointers, segment
    ; first. Equal pointers need no move.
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
    ; Upwards: each whole piece, then normalize both pointers again.
    mov    cx,07ff0h
    rep movsw

    ; DS:SI, normalized.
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

    ; ES:DI, normalized.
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
    ; The rest: words, then the odd byte (RCL picks up the carry of SHR).
    mov    cx,word ptr cs:copy_remaining
    shr    cx,1
    rep movsw
    rcl    cx,1
    rep movsb
    jmp near ptr move_done
move_backward:
    ; Downwards, from the last word of each block.
    std
    lds    si,dword ptr cs:copy_source_end
    les    di,dword ptr cs:copy_destination_end
    cmp    word ptr cs:copy_chunks,00h
    jne L0280
    jmp near ptr L0315
L0280:
    ; Before each piece both pointers are turned into the high offset form of
    ; setup_pointer_alias (the same arithmetic, written out).
    ; The source, DS:SI. BX:AX = its linear address.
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

    ; Back to segment:offset, with the offset near 0FFFFh.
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

    ; The destination, ES:DI, in the same way.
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

    ; Back to segment:offset, with the offset near 0FFFFh.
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

    ; Copy the piece downwards.
    mov    cx,07ff0h
    rep movsw
    dec    word ptr cs:copy_chunks
    je L0315
    jmp near ptr L0280
L0315:
    ; The rest, after the same change of form.
    ; The source, DS:SI.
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

    ; Back to segment:offset, with the offset near 0FFFFh.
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

    ; The destination, ES:DI, in the same way.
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

    ; Back to segment:offset, with the offset near 0FFFFh.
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

    ; Words, then the odd byte, as at L025A.
    mov    cx,word ptr cs:copy_remaining
    shr    cx,1
    rep movsw
    rcl    cx,1

    ; SI and DI are one byte below the last byte that is left.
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
    ; AX = length - 2: FFFFh stands for a length of 1.
    cmp    ax,0ffffh
    jne move_done
    lds    si,dword ptr cs:copy_source
    les    di,dword ptr cs:copy_destination
    movs   byte ptr es:[di],byte ptr ds:[si]
    jmp short move_done

; [0817:03C2] long far setup_pointer_swap32(long value)
; Returns value with its four bytes in reverse order. Nothing in the program
; calls it.
_setup_pointer_swap32:
    push   bp
    mov    bp,sp
    mov    dx,word ptr [bp+06h]
    mov    ax,word ptr [bp+08h]
    xchg   al,ah
    xchg   dl,dh
    pop    bp
    retf

; [0817:03D1] unsigned far setup_pointer_swap16(unsigned value)
; Returns value with its two bytes exchanged. Nothing in the program calls it.
_setup_pointer_swap16:
    push   bp
    mov    bp,sp
    mov    ax,word ptr [bp+06h]
    xchg   al,ah
    pop    bp
    retf

PTRCORE_TEXT ends
end
