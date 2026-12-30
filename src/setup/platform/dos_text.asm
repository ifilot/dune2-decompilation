; Text output through DOS. The file is one routine.
;
; Segment 0FF0, 0008..0027. The same source as
; src/dune2/engine/text/dosprint.asm. The messages at the start and the end of
; the program and those about errors go through it.
DOS_TEXT segment byte public 'CODE'
assume cs:DOS_TEXT
public _setup_dos_text_print

; [0FF0:0008] void far setup_dos_text_print(const char far *message)
; Writes a text that ends with a 0 byte, character by character, with DOS
; function 06h, which does not check for Ctrl-C. No register is changed; the
; direction flag is left clear.
; ORIGINAL: for the character FFh that function reads the keyboard instead of
; writing.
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
