; DOS direct-console printer0FF0:0008..0028.
; NUL terminates, DL=FF retains DOS AH06 input semantics; no filtering.
DOS_TEXT segment byte public 'CODE'
assume cs:DOS_TEXT
public _setup_dos_text_print
_setup_dos_text_print:
 push bp
 mov bp,sp
 push ax
 push di
 push ds
 push dx
 push si
 cld
 lds si,dword ptr [bp+6]
text_next:
 lodsb
 or al,al
 jz text_done
 mov dl,al
 mov ah,6
 int 21h
 jmp short text_next
text_done:
 pop si
 pop dx
 pop ds
 pop di
 pop ax
 pop bp
 retf
DOS_TEXT ends
end
