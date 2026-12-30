; The decoders of the two compressed forms of resources: format 4, back
; references and runs, and format 3, runs alone. resources/load.c picks one by
; the number in the file.
;
; Segment 1292, 000E..019A. The same source as
; src/dune2/engine/files/decode.asm. The encoder for format 4 is in lcw.asm.
;
; Main data: the scratch words of both, in the code segment, so neither
; decoder is reentrant.
;
; How the routines relate: both are called from C, and setup_resource_decode4
; also from graphics/raster.asm; it normalizes its two pointers with
; setup_decoder_normalize_axdx (memory/copy.asm).
extrn _setup_decoder_normalize_axdx:far
DECODER_TEXT segment byte public 'CODE'
assume cs:DECODER_TEXT
public _setup_resource_decode4,_setup_resource_decode3

; [1292:000E] unsigned far setup_resource_decode4(void far *source,
;     void far *target, unsigned limit)
; Decodes a format 4 stream (GUESS: the form usually called LCW or "format
; 80") and returns the number of bytes written, at most limit. A command and
; what follows it:
;   0cccpppp pppppppp   copy c+3 bytes from p bytes back
;   80h                 end of the stream
;   10cccccc            c literal bytes follow
;   11cccccc pos        copy c+3 bytes from position pos of the target
;   FEh count value     fill count bytes with value
;   FFh count pos       copy count bytes from position pos
; count and pos are words, low byte first; positions count from the start of
; the target. A command that would pass the limit is cut short. Keeps all
; registers but AX; leaves the direction flag clear. Neither pointer is
; normalized again, so each side stays in one segment.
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
    ; DS:SI = source, ES:DI = target.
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
    ; The limit gives the offset at which the output ends.
    mov dx,word ptr [bp+0eh]
L0039:
    mov word ptr cs:decoder_start,di
L003E:
    add dx,di
L0040:
    mov word ptr cs:decoder_end,dx
L0045:
    ; From here BP is the target segment, not the frame pointer.
    cld
L0046:
    mov bx,si                           ; DX:BX keeps the source pointer
L0048:
    mov dx,ds
L004A:
    mov bp,es
L004C:
    ; room = the bytes still allowed; stop when none are.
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
    ; 0cccpppp pppppppp: copy c+3 bytes from p bytes back. CX = the count.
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
    ; AX = p, the distance back; copy from the target.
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
    ; Bit 7 set: a copy or fill, the end, or literal bytes.
    test al,040h
L008E:
    jne L00B4
L0090:
    cmp al,080h
L0092:
    je L00AB
L0094:
    ; 10cccccc: c literal bytes.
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
    ; The end: AX = bytes written.
    mov ax,di
L00AD:
    sub ax,word ptr cs:decoder_start
L00B2:
    jmp short L00FB
L00B4:
    ; 11cccccc: CX = c+3, the count of the plain copy.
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
    ; FEh: fill CX bytes with one value.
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
    ; FFh: a copy with a count of its own.
    cmp al,0ffh
L00D9:
    jne L00DE
L00DB:
    lodsw
L00DC:
    mov cx,ax
L00DE:
    ; The source of the copy is the target itself, at a position.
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

; Scratch of setup_resource_decode4. The last two words are not used.
decoder_start dw 0
decoder_remaining dw 0
decoder_end dw 0
decoder_reserved0 dw 0
decoder_reserved1 dw 0

; [1292:010E] unsigned far setup_resource_decode3(unsigned source_segment,
;     unsigned target_segment)
; Decodes a format 3 stream; both buffers start at offset 0 of their segment.
; The stream starts with a word (skipped), a 32-bit length of the output, a
; word n and n more bytes (skipped). Then runs, by their first byte:
;   0          a count word, high byte first, and a value
;   80h..FFh   negative: that many times the byte that follows
;   01h..7Fh   that many literal bytes
; Returns the sum of the run lengths (16 bits). Keeps all registers but AX;
; leaves the direction flag clear.
; ORIGINAL: decoding stops only when the length is used up exactly; a run that
; passes the end makes the count wrap round.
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
    ; Skip the first word, read the length, skip the n bytes.
    add si,02h
L012F:
    mov bx,word ptr [si]                ; DX:BX = bytes left
L0131:
    mov dx,word ptr [si+02h]
L0134:
    add si,04h
L0137:
    lodsw
L0138:
    add si,ax
L013A:
    ; CX is 0 here: it was used up by the run before.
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
    ; Literal bytes: words, then the odd one.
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
    ; A repeated byte.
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

; Called before each run is written: takes its length CX from the bytes left
; in DX:BX and moves ES:DI on to an offset below 16. Changes AX.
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

; Bytes of all runs so far.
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
