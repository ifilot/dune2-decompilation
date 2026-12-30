; The encoder for format 4, the counterpart of setup_resource_decode4
; (decoder.asm, where the commands of the format are listed).
;
; Segment 0FF2, 0008..01AE; hand-written assembly. DUNE2.EXE has only the
; decoder. In SETUP.EXE only setup_sprite_encode uses this one, and nothing
; calls that.
;
; How it works: at each place of the source it takes the first of these that
; applies: a fill for 65 or more equal bytes; the longest match with something
; that stands earlier in the source; one literal byte, added to the literal
; command that is open. The scratch words behind the code make it not
; reentrant.
extrn _setup_decoder_normalize_axdx:far
LCW_TEXT segment byte public 'CODE'
assume cs:LCW_TEXT
public _setup_0ff2_0008
smart

; [0FF2:0008] Pack a block of bytes.
;   unsigned far setup_0ff2_0008(void far *source, void far *target,
;       unsigned size);
; Returns the number of bytes written. Both pointers are normalized, so each
; side may have almost a segment. The target can become a little larger than
; the source: one byte for each 63 literal ones, and the end. Keeps every
; register except AX.
;
; ORIGINAL: to see whether a fill is worth trying it compares with the byte 64
; places on, also when that lies behind the source; the count that follows
; stops at the end.
; DEFECT: the end is tested only after a command is written, so with a size of
; 1 the byte behind the source is packed too.
_setup_0ff2_0008:
    push   bp
    mov    bp,sp
    push   bx
    push   cx
    push   di
    push   ds
    push   dx
    push   es
    push   si
    cld
    mov    ax,WORD PTR [bp+6h]
    mov    dx,WORD PTR [bp+8h]
    nosmart
    call far ptr _setup_decoder_normalize_axdx
    smart
    mov    si,ax
    mov    ds,dx
    mov    ax,WORD PTR [bp+0ah]
    mov    dx,WORD PTR [bp+0ch]
    nosmart
    call far ptr _setup_decoder_normalize_axdx
    smart
    mov    di,ax
    mov    es,dx
    mov    dx,WORD PTR [bp+0eh]
    cld

    ; BP = the end of the source, no longer the stack frame.
    mov    bp,si
    add    bp,dx

    ; It begins with an open literal command that holds the first byte.
    mov    WORD PTR cs:[lcw_literal_active],1h
    mov    WORD PTR cs:[lcw_destination_start],di
    mov    WORD PTR cs:[lcw_source_start],si
    mov    WORD PTR cs:[lcw_literal_command],di
    mov    al,81h
    stosb
    lodsb
    stosb

; The next command. ES = the source while it is searched; DI goes through the
; earlier bytes from the start.
lcw_find_next:
    mov    WORD PTR cs:[lcw_destination_cursor],di
    mov    di,es
    mov    WORD PTR cs:[lcw_destination_segment],di
    mov    di,ds
    mov    es,di
    mov    di,WORD PTR cs:[lcw_source_start]
    mov    WORD PTR cs:[lcw_match_length],1h

; A fill? Only if the byte 64 places on is the same as this one.
lcw_search:
    mov    al,BYTE PTR [si]
    cmp    al,BYTE PTR [si+40h]
    jne lcw_find_byte
    mov    bx,di
    mov    di,si
    mov    cx,bp
    sub    cx,di
    repe scasb
    dec    di
    mov    cx,di
    sub    cx,si

    ; CX = how many equal bytes there are; fewer than 65 are left to the
    ; match.
    cmp    cx,41h
    jb lcw_restore_search
    mov    WORD PTR cs:[lcw_literal_active],0h
    mov    si,di
    mov    es,WORD PTR cs:[lcw_destination_segment]
    mov    di,WORD PTR cs:[lcw_destination_cursor]

    ; Write FEh, count, value, and go on behind the run.
    mov    ah,al
    mov    al,0feh
    stosb
    xchg ax,cx
    stosw
    mov    al,ch
    stosb
    mov    WORD PTR cs:[lcw_destination_cursor],di
    mov    di,ds
    mov    es,di
    mov    di,bx
    jmp lcw_search
lcw_restore_search:
    mov    di,bx

; A match: find the next earlier byte that is the same, and look first at the
; byte that would make the match longer than the best one so far. A match may
; reach into the bytes it produces. Of equal ones the last found wins.
lcw_find_byte:
    mov    cx,si
    sub    cx,di
    je lcw_emit
    repne scasb
    jne lcw_emit
    mov    bx,WORD PTR cs:[lcw_match_length]
    mov    ah,BYTE PTR [bx+si-1h]
    cmp    ah,BYTE PTR es:[bx+di-2h]
    jne lcw_find_byte
    mov    dx,si
    mov    bx,di
    dec    di
    mov    cx,bp
    sub    cx,si
    repe cmpsb
    jne lcw_match_end
    inc    di

; AX = the length of this match.
lcw_match_end:
    mov    si,dx
    mov    ax,di
    sub    ax,bx
    mov    di,bx
    cmp    ax,WORD PTR cs:[lcw_match_length]
    jb lcw_search
    mov    word ptr cs:[lcw_match_length],ax
    dec    bx
    mov    WORD PTR cs:[lcw_match_source],bx
    jmp lcw_search

; The search is over. Up to 2 bytes are not worth a match. 3 to 10 bytes from
; at most 4095 bytes back take two bytes, up to 64 take three, longer ones
; five.
lcw_emit:
    mov    cx,WORD PTR cs:[lcw_match_length]
    mov    es,WORD PTR cs:[lcw_destination_segment]
    mov    di,WORD PTR cs:[lcw_destination_cursor]
    cmp    cx,2h
    jbe lcw_literal
    cmp    cx,0ah
    ja lcw_absolute_match
    mov    ax,si
    sub    ax,WORD PTR cs:[lcw_match_source]
    cmp    ax,0fffh
    ja lcw_absolute_match

    ; 0cccpppp pppppppp: length less 3 and the distance, high byte first.
    mov    bl,cl
    sub    bl,3h
    mov    cl,4h
    shl    bl,cl
    add    ah,bl
    xchg ah,al
    jmp short lcw_write_offset

; 11cccccc: length less 3, then the position from the start.
lcw_absolute_match:
    cmp    cx,40h
    ja lcw_long_match
    sub    cl,3h
    or     cl,0c0h
    mov    al,cl
    stosb
    jmp short lcw_absolute_offset

; A literal byte: add it to the open command 10cccccc, or open one. A command
; holds at most 63 bytes.
lcw_literal:
    cmp    WORD PTR cs:[lcw_literal_active],0h
    jne lcw_append_literal
lcw_start_literal:
    mov    WORD PTR cs:[lcw_literal_command],di
    mov    al,80h
    stosb
lcw_append_literal:
    mov    bx,WORD PTR cs:[lcw_literal_command]
    cmp    BYTE PTR es:[bx],0bfh
    je lcw_start_literal
    inc    BYTE PTR es:[bx]
    lodsb
    stosb
    mov    WORD PTR cs:[lcw_literal_active],1h
    jmp short lcw_check_end

; FFh, length, position.
lcw_long_match:
    mov    al,0ffh
    stosb
    mov    ax,word ptr cs:[lcw_match_length]
    stosw

; The position counts from the start of the source, and so of the target when
; it is decoded.
lcw_absolute_offset:
    mov    ax,word ptr cs:[lcw_match_source]
    sub    ax,WORD PTR cs:[lcw_source_start]
lcw_write_offset:
    stosw
    add    si,WORD PTR cs:[lcw_match_length]
    mov    WORD PTR cs:[lcw_literal_active],0h
lcw_check_end:
    cmp    si,bp
    jae lcw_finish
    jmp lcw_find_next

; 80h ends the stream.
lcw_finish:
    mov    ax,80h
    stosb
    mov    ax,di
    sub    ax,WORD PTR cs:[lcw_destination_start]
    pop    si
    pop    es
    pop    dx
    pop    ds
    pop    di
    pop    cx
    pop    bx
    pop    bp
    retf

; Scratch: 1 while a literal command is open; start of the target and of the
; source; place of the open literal command; segment and offset at which the
; next command is written; length and place of the best match.
lcw_literal_active:
    dw 0
lcw_destination_start:
    dw 0
lcw_source_start:
    dw 0
lcw_literal_command:
    dw 0
lcw_destination_segment:
    dw 0
lcw_destination_cursor:
    dw 0
lcw_match_length:
    dw 0
lcw_match_source:
    dw 0
LCW_TEXT ends
end
