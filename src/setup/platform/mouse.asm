; SETUP.EXE v1.0 mouse driver presence check, 072F:0155..0179.
; Query INT33 vector. A null vector or an IRET-only handler is absent.
DISPLAY_TEXT segment byte public 'CODE'
assume cs:DISPLAY_TEXT
public _setup_questions_mouse_probe
_setup_questions_mouse_probe proc far
    push bx
    push cx
    push dx
    push es
    mov ax,3533h
    int 21h
    mov ax,es
    or ax,bx
    jz mouse_absent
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
