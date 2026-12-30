; Complete low-level retrace unit, 12AB:000C..003D (49 bytes).
; Sample returns status bit3; wait consumes the opposite edge then target edge.
RETRACE_TEXT segment byte public 'CODE'
assume cs:RETRACE_TEXT
public _setup_12ab_000c,_setup_retrace_wait
_setup_12ab_000c proc far
    mov dx,03dah
    in al,dx
    and al,08h
    xor ah,ah
    retf
_setup_12ab_000c endp
_setup_retrace_wait proc far
    push bp
    mov bp,sp
    push ax
    push bx
    push dx
    mov bx,[bp+6]
    mov dx,03dah
    and bl,1
    shl bl,1
    shl bl,1
    shl bl,1
retrace_opposite:
    in al,dx
    and al,08h
    xor al,bl
    je retrace_opposite
retrace_target:
    in al,dx
    and al,08h
    xor al,bl
    jne retrace_target
    pop dx
    pop bx
    pop ax
    pop bp
    retf
_setup_retrace_wait endp
RETRACE_TEXT ends
end
