; The vertical retrace bit of the display: read it, or wait until it changes
; to a given state.
;
; Segment 12AB, 000C..003C. The same source as
; src/dune2/engine/time/vretrace.asm.
;
; How the routines relate: they do not call each other. resources/sample.c
; reads the bit with setup_12ab_000c and stores in setup_retrace_status which
; state it saw more often; platform/tick_wait.c passes that, as
; setup_tick_parameter, to setup_retrace_wait.
RETRACE_TEXT segment byte public 'CODE'
assume cs:RETRACE_TEXT
public _setup_12ab_000c,_setup_retrace_wait

; [12AB:000C] int far setup_12ab_000c(void)
; Returns the retrace bit as it is now: 0 or 8. DX is not kept.
_setup_12ab_000c proc far
    mov dx,03dah
    in al,dx
    and al,08h
    xor ah,ah
    retf
_setup_12ab_000c endp

; [12AB:0015] void far setup_retrace_wait(int status)
; Waits for the bit to change to the state that bit 0 of status gives (1: set,
; 0: clear): first until it has the other state, then until it has the wanted
; one. AX, BX and DX are kept.
_setup_retrace_wait proc far
    push bp
    mov bp,sp
    push ax
    push bx
    push dx

    ; BL = the wanted value of the bit, 8 or 0.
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
