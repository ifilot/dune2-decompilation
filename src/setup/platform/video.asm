; SETUP.EXE v1.0, 072A:0004..0051. Original handwritten hardware helpers.
; Far cdecl entry points; scratch AX/BX/CX/DX follow the original routines.
VIDEO_TEXT segment byte public 'CODE'
assume cs:VIDEO_TEXT
public _setup_video_mode3, _setup_screen_repeat, _setup_video_key_raw, _setup_screen_put
_setup_video_mode3 proc far
    push ax
    xor ax,ax
    mov al,3
    int 10h
    pop ax
    retf
_setup_video_mode3 endp
_setup_screen_repeat proc far
    push bp
    mov bp,sp
    mov ax,[bp+6]
    mov bx,[bp+8]
    mov cx,[bp+10]
    mov bh,0
    mov ah,9
    int 10h
    pop bp
    retf
_setup_screen_repeat endp
_setup_video_key_raw proc far
    xor ah,ah
    int 16h
    cmp al,0
    jne key_ready
    mov al,ah
    neg al
key_ready:
    cbw
    retf
_setup_video_key_raw endp
_setup_screen_put proc far
    push bp
    mov bp,sp
    mov ax,[bp+6]
    mov ah,9
    mov bx,[bp+8]
    mov bh,0
    mov cx,1
    int 10h
    mov bh,0
    mov ah,3
    int 10h
    mov ah,2
    mov bh,0
    inc dl
    int 10h
    pop bp
    retf
_setup_screen_put endp
VIDEO_TEXT ends
end
