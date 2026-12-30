; Drive services of DOS: which drive is current, which is the last one, and
; whether a drive letter is the one in use for its drive.
;
; Segment 100D, 0000..0061. The same source as
; src/dune2/engine/files/dosdrive.asm.
;
; Main data: setup_file_current_drive and setup_file_highest_drive.
;
; How the routines relate: they do not call each other. The start-up code
; (engine/lifecycle.c) calls setup_drive_initialize; the file search of
; files.c goes down from the highest drive and asks setup_100d_0031 for each.
_DATA segment word public 'DATA'
extrn _setup_file_current_drive:byte
extrn _setup_file_highest_drive:byte
_DATA ends
DGROUP group _DATA
DRIVES_TEXT segment byte public 'CODE'
assume cs:DRIVES_TEXT,ds:DGROUP
public _setup_drive_initialize, _setup_100d_0031

; [100D:0000] void far setup_drive_initialize(void)
; Sets setup_file_current_drive and setup_file_highest_drive. The second is
; found by going down from the last drive letter that DOS reports until
; function 440Eh does not answer "invalid drive". No register is changed.
; ORIGINAL: the search has no lower limit.
_setup_drive_initialize proc far
    push ax
    push bx
    push dx
    mov ah,19h
    int 21h
    mov _setup_file_current_drive,al

    ; Selecting the current drive again changes nothing and returns the number
    ; of drive letters. DX = index of the last one.
    mov dl,al
    mov ah,0eh
    int 21h
    dec al
    xor ah,ah
    mov dx,ax
check_highest:
    ; Success and every error but "invalid drive" end the search.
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

; [100D:0031] int far setup_100d_0031(int drive)
; drive counts from 0 (A:). Returns 1 if the drive letter is the one in use
; for its drive. For a drive with several letters, such as a single diskette
; drive used as A: and B:, function 440Eh returns the letter in use; for a
; drive with one letter it returns 0, which also gives 1. So does an "invalid
; function" error; other errors give 0.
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
    ; AL is 0, or the letter in use counted from 1 (A:).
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
