; DOS drive services, SETUP.EXE v1.0 100D:0000..0062.
; Original code is hand-written 8086 assembly; no C compiler claim is made.
; Registers and carry-sensitive service results are preserved exactly.
_DATA segment word public 'DATA'
extrn _setup_file_current_drive:byte
extrn _setup_file_highest_drive:byte
_DATA ends
DGROUP group _DATA
DRIVES_TEXT segment byte public 'CODE'
assume cs:DRIVES_TEXT,ds:DGROUP
public _setup_drive_initialize, _setup_100d_0031

; Remember the current drive, obtain the reported drive count, then descend
; past service 440E errors whose AL is15. AL/count arithmetic remains byte-wide.
_setup_drive_initialize proc far
    push ax
    push bx
    push dx
    mov ah,19h
    int 21h
    mov _setup_file_current_drive,al
    mov dl,al
    mov ah,0eh
    int 21h
    dec al
    xor ah,ah
    mov dx,ax
check_highest:
    mov bl,dl
    inc bl
    mov ax,440eh
    int 21h
    jnc highest_done
    cmp al,0fh
    jne highest_done
    dec dx
    jmp short check_highest
highest_done:
    mov ax,dx
    mov _setup_file_highest_drive,al
    pop dx
    pop bx
    pop ax
    retf
_setup_drive_initialize endp

; Query drive+1 through DOS440E. Carry: AL1 is accepted. No carry: AL0,
; or (AL-1)==the byte drive argument, is accepted. Other results return0.
; Preserve BX/DX, including a nested BX save across the interrupt.
_setup_100d_0031 proc far
    push bp
    mov bp,sp
    push bx
    push dx
    mov dx,[bp+6]
    push bx
    mov bl,dl
    inc bl
    mov ax,440eh
    int 21h
    pop bx
    jnc mapped_drive
    cmp al,1
    je eligible
    jmp short ineligible
mapped_drive:
    cmp al,0
    je eligible
    dec al
    cmp al,dl
    je eligible
ineligible:
    mov ax,0
    jmp short eligibility_done
eligible:
    mov ax,1
eligibility_done:
    pop dx
    pop bx
    pop bp
    retf
_setup_100d_0031 endp
DRIVES_TEXT ends
end
