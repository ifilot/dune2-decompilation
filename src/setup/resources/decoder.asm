; SETUP.EXE v1.0 compression routines, original hand-written 8086 ASM.
extrn _setup_decoder_normalize_axdx:far
DECODER_TEXT segment byte public 'CODE'
assume cs:DECODER_TEXT
public _setup_resource_decode4,_setup_resource_decode3
_setup_resource_decode4:
L000E:
    push bp
L000F:
    mov bp,sp
L0011:
    push bx
L0012:
    push cx
L0013:
    push di
L0014:
    push ds
L0015:
    push dx
L0016:
    push es
L0017:
    push si
L0018:
    mov ax,word ptr [bp+06h]
L001B:
    mov dx,word ptr [bp+08h]
L001E:
    call _setup_decoder_normalize_axdx
L0023:
    mov si,ax
L0025:
    mov ds,dx
L0027:
    mov ax,word ptr [bp+0ah]
L002A:
    mov dx,word ptr [bp+0ch]
L002D:
    call _setup_decoder_normalize_axdx
L0032:
    mov di,ax
L0034:
    mov es,dx
L0036:
    mov dx,word ptr [bp+0eh]
L0039:
    mov word ptr cs:decoder_start,di
L003E:
    add dx,di
L0040:
    mov word ptr cs:decoder_end,dx
L0045:
    cld
L0046:
    mov bx,si
L0048:
    mov dx,ds
L004A:
    mov bp,es
L004C:
    mov ax,cs:decoder_end
L0050:
    sub ax,di
L0052:
    je L00AB
L0054:
    mov cs:decoder_remaining,ax
L0058:
    mov si,bx
L005A:
    mov ds,dx
L005C:
    lodsb
L005D:
    or al,al
L005F:
    js L008C
L0061:
    mov ah,al
L0063:
    and ah,0fh
L0066:
    mov ch,al
L0068:
    mov cl,04h
L006A:
    shr ch,cl
L006C:
    mov cl,ch
L006E:
    xor ch,ch
L0070:
    add cx,03h
L0073:
    cmp cx,word ptr cs:decoder_remaining
L0078:
    jbe L007F
L007A:
    mov cx,word ptr cs:decoder_remaining
L007F:
    lodsb
L0080:
    mov bx,si
L0082:
    mov si,di
L0084:
    sub si,ax
L0086:
    mov ds,bp
L0088:
    rep movsb
L008A:
    jmp short L004C
L008C:
    test al,040h
L008E:
    jne L00B4
L0090:
    cmp al,080h
L0092:
    je L00AB
L0094:
    mov cl,al
L0096:
    and cx,03fh
L0099:
    cmp cx,word ptr cs:decoder_remaining
L009E:
    jbe L00A5
L00A0:
    mov cx,word ptr cs:decoder_remaining
L00A5:
    rep movsb
L00A7:
    mov bx,si
L00A9:
    jmp short L004C
L00AB:
    mov ax,di
L00AD:
    sub ax,word ptr cs:decoder_start
L00B2:
    jmp short L00FB
L00B4:
    mov cl,al
L00B6:
    and cx,03fh
L00B9:
    add cx,03h
L00BC:
    cmp al,0feh
L00BE:
    jne L00D7
L00C0:
    lodsw
L00C1:
    mov cx,ax
L00C3:
    lodsb
L00C4:
    mov bx,si
L00C6:
    cmp cx,word ptr cs:decoder_remaining
L00CB:
    jbe L00D2
L00CD:
    mov cx,word ptr cs:decoder_remaining
L00D2:
    rep stosb
L00D4:
    jmp near ptr L004C
L00D7:
    cmp al,0ffh
L00D9:
    jne L00DE
L00DB:
    lodsw
L00DC:
    mov cx,ax
L00DE:
    lodsw
L00DF:
    mov bx,si
L00E1:
    add ax,word ptr cs:decoder_start
L00E6:
    mov si,ax
L00E8:
    mov ds,bp
L00EA:
    cmp cx,word ptr cs:decoder_remaining
L00EF:
    jbe L00F6
L00F1:
    mov cx,word ptr cs:decoder_remaining
L00F6:
    rep movsb
L00F8:
    jmp near ptr L004C
L00FB:
    pop si
L00FC:
    pop es
L00FD:
    pop dx
L00FE:
    pop ds
L00FF:
    pop di
L0100:
    pop cx
L0101:
    pop bx
L0102:
    pop bp
L0103:
    retf
decoder_start dw 0
decoder_remaining dw 0
decoder_end dw 0
decoder_reserved0 dw 0
decoder_reserved1 dw 0
_setup_resource_decode3:
L010E:
    push bp
L010F:
    mov bp,sp
L0111:
    push bx
L0112:
    push cx
L0113:
    push di
L0114:
    push ds
L0115:
    push dx
L0116:
    push es
L0117:
    push si
L0118:
    cld
L0119:
    mov word ptr cs:decoder_count,00h
L0120:
    mov es,word ptr [bp+08h]
L0123:
    mov ds,word ptr [bp+06h]
L0126:
    xor cx,cx
L0128:
    xor di,di
L012A:
    xor si,si
L012C:
    add si,02h
L012F:
    mov bx,word ptr [si]
L0131:
    mov dx,word ptr [si+02h]
L0134:
    add si,04h
L0137:
    lodsw
L0138:
    add si,ax
L013A:
    mov cl,byte ptr [si]
L013C:
    inc si
L013D:
    or cl,cl
L013F:
    je L0155
L0141:
    js L015E
L0143:
    add word ptr cs:decoder_count,cx
L0148:
    call L0173
L014B:
    shr cx,1
L014D:
    rep movsw
L014F:
    adc cx,cx
L0151:
    rep movsb
L0153:
    jmp short L016B
L0155:
    mov cx,word ptr [si]
L0157:
    xchg cl,ch
L0159:
    add si,02h
L015C:
    jmp short L0160
L015E:
    neg cl
L0160:
    call L0173
L0163:
    lodsb
L0164:
    add word ptr cs:decoder_count,cx
L0169:
    rep stosb
L016B:
    mov ax,bx
L016D:
    or ax,dx
L016F:
    jne L013A
L0171:
    jmp short L018E
L0173:
    sub bx,cx
L0175:
    sbb dx,00h
L0178:
    push di
L0179:
    shr di,1
L017B:
    shr di,1
L017D:
    shr di,1
L017F:
    shr di,1
L0181:
    mov ax,es
L0183:
    add ax,di
L0185:
    mov es,ax
L0187:
    pop di
L0188:
    and di,0fh
L018B:
    ret
decoder_count dw 0
L018E:
    pop si
L018F:
    pop es
L0190:
    pop dx
L0191:
    pop ds
L0192:
    pop di
L0193:
    pop cx
L0194:
    pop bx
L0195:
    mov ax,cs:decoder_count
L0199:
    pop bp
L019A:
    retf
DECODER_TEXT ends
end
