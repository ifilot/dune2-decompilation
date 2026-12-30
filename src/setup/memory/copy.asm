; The copy of a far block of any length, and the normalizing of a far pointer.
; A pointer whose segment is F000h or above is not an address: it stands for a
; place in the pool in extended memory (pool.c). The copy hands such a pointer
; to the pool routines and the normalizers leave it as it is.
;
; Segment 1201, 000E..010F. The same source as
; src/dune2/engine/memory/memxfer.asm.
;
; How the routines relate: setup_decoder_normalize_axdx is the arithmetic of
; setup_memory_normalize_pointer with register arguments, for the decoder and
; the encoder (resources/decoder.asm, resources/lcw.asm).
extrn _setup_pool_copy_from_extended:far, _setup_pool_copy_extended:far, _setup_pool_copy_to_extended:far
MEMOPS_TEXT segment byte public 'CODE'
assume cs:MEMOPS_TEXT
public _setup_memory_copy, _setup_memory_normalize_pointer, _setup_decoder_normalize_axdx

; [1201:000E] void far setup_memory_copy(void far *source,
;     void far *destination, unsigned long size)
; Copies size bytes, upwards. All registers are kept; the direction flag is
; cleared for a copy within conventional memory.
; ORIGINAL: blocks that overlap are not provided for.
_setup_memory_copy proc far
    push bp
    mov bp,sp
    push ax
    push bx
    push cx
    push dx
    push ds
    push si
    push es
    push di

    ; CX = which of the two pointers are places in the pool.
    xor cx,cx
    mov ax,[bp+8]
    cmp ax,0f000h
    jb copy_check_destination
    or cx,1
copy_check_destination:
    mov ax,[bp+12]
    cmp ax,0f000h
    jb copy_route
    or cx,2
copy_route:
    cmp cx,0
    je copy_conventional

    ; The same three arguments for the pool routine.
    push word ptr [bp+16]
    push word ptr [bp+14]
    push word ptr [bp+12]
    push word ptr [bp+10]
    push word ptr [bp+8]
    push word ptr [bp+6]
    cmp cx,1
    jne copy_to_extended

    ; DEFECT: CX is 1 here, so the copy from pool to pool is never reached and
    ; CX = 3 goes to setup_pool_copy_to_extended.
    cmp cx,3
    je copy_between_extended
    call _setup_pool_copy_from_extended
    add sp,12
    jmp short copy_done
copy_between_extended:
    call _setup_pool_copy_extended
    add sp,12
    jmp short copy_done
copy_to_extended:
    call _setup_pool_copy_to_extended
    add sp,12
    jmp short copy_done
copy_conventional:
    ; Both in conventional memory. DS:SI and ES:DI = the pointers, normalized.
    cld
    mov cl,4
    mov ax,[bp+6]
    mov si,ax
    shr ax,cl
    add ax,[bp+8]
    mov ds,ax
    and si,15
    mov ax,[bp+10]
    mov di,ax
    shr ax,cl
    add ax,[bp+12]
    mov es,ax
    and di,15

    ; BX = number of 32768 byte pieces, CX = the rest in words, carry = the
    ; odd byte.
    mov cx,[bp+14]
    mov bx,[bp+16]
    shl cx,1
    rcl bx,1
    shr cx,1
    shr cx,1
    rep movsw
    adc cx,0
    rep movsb
    or bx,bx
    je copy_done
copy_large_chunk:
    ; The whole pieces, with both pointers normalized before each.
    mov cl,4
    mov dx,si
    shr dx,cl
    mov ax,ds
    add ax,dx
    mov ds,ax
    and si,15
    mov dx,di
    shr dx,cl
    mov ax,es
    add ax,dx
    mov es,ax
    and di,15
    mov cx,4000h
    rep movsw
    dec bx
    jne copy_large_chunk
copy_done:
    pop di
    pop es
    pop si
    pop ds
    pop dx
    pop cx
    pop bx
    pop ax
    pop bp
    retf
_setup_memory_copy endp

; [1201:00D8] void far *setup_memory_normalize_pointer(void far *pointer)
; Returns the same address with an offset below 16; a place in the pool comes
; back unchanged. Changes AX, DX and the flags only.
_setup_memory_normalize_pointer proc far
    push bp
    mov bp,sp
    mov ax,[bp+6]
    mov dx,[bp+8]
    cmp dx,0f000h
    jae normalize_stack_done
    push ax
    shr ax,1
    shr ax,1
    shr ax,1
    shr ax,1
    add dx,ax
    pop ax
    and ax,15
normalize_stack_done:
    mov sp,bp
    pop bp
    retf
_setup_memory_normalize_pointer endp

; [1201:00FA] The same for a pointer in DX:AX (segment:offset), result in
; DX:AX. Not callable from C. Changes the flags besides.
_setup_decoder_normalize_axdx proc far
    cmp dx,0f000h
    jae normalize_register_done
    push ax
    shr ax,1
    shr ax,1
    shr ax,1
    shr ax,1
    add dx,ax
    pop ax
    and ax,15
normalize_register_done:
    retf
_setup_decoder_normalize_axdx endp
MEMOPS_TEXT ends
end
