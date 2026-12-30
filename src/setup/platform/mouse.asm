; Is there a mouse driver? The file is one routine. The mouse itself is
; handled in input/mouse.asm.
;
; Segment 072F, 0155..0178, behind the display tests of hardware.asm. Not in
; DUNE2.EXE. The menus ask it (menus.c); setup_109b_0224 in input/mouse.asm
; makes the same test for itself.
DISPLAY_TEXT segment byte public 'CODE'
assume cs:DISPLAY_TEXT
public _setup_questions_mouse_probe

; [072F:0155] int far setup_questions_mouse_probe(void)
; Returns 1 when interrupt 33h leads somewhere, 0 when its vector is null or
; points at an IRET. Interrupt 33h itself is not called.
_setup_questions_mouse_probe proc far
    push bx
    push cx
    push dx
    push es

    ; ES:BX = the vector of interrupt 33h.
    mov ax,3533h
    int 21h
    mov ax,es
    or ax,bx
    jz mouse_absent

    ; CFh is the instruction IRET.
    mov bl,es:[bx]
    cmp bl,0CFh
    jz mouse_absent
    mov ax,1
    jmp short mouse_done
mouse_absent:
    mov ax,0
mouse_done:
    pop es
    pop dx
    pop cx
    pop bx
    retf
_setup_questions_mouse_probe endp
DISPLAY_TEXT ends
end
