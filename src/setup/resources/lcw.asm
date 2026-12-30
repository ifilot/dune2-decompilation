; LCW encoder0FF2:0008..019F and16-byte CS scratch019F..01AF.
extrn _setup_decoder_normalize_axdx:far
LCW_TEXT segment byte public 'CODE'
assume cs:LCW_TEXT
public _setup_0ff2_0008
smart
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
    ; BP is the wrapped source-end offset, replacing the stack frame.
    mov    bp,si
    add    bp,dx
    mov    WORD PTR cs:[lcw_literal_active],1h
    mov    WORD PTR cs:[lcw_destination_start],di
    mov    WORD PTR cs:[lcw_source_start],si
    mov    WORD PTR cs:[lcw_literal_command],di
    mov    al,81h
    stosb
    lodsb
    stosb
lcw_find_next:
    mov    WORD PTR cs:[lcw_destination_cursor],di
    mov    di,es
    mov    WORD PTR cs:[lcw_destination_segment],di
    mov    di,ds
    mov    es,di
    mov    di,WORD PTR cs:[lcw_source_start]
    mov    WORD PTR cs:[lcw_match_length],1h
lcw_search:
    ; Probe64 bytes ahead before bounded run search; caller supplies padding.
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
    cmp    cx,41h
    jb lcw_restore_search
    mov    WORD PTR cs:[lcw_literal_active],0h
    mov    si,di
    mov    es,WORD PTR cs:[lcw_destination_segment]
    mov    di,WORD PTR cs:[lcw_destination_cursor]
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
lcw_find_byte:
    ; Search prior source for the longest match; matches may overlap.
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
lcw_emit:
    ; Prefer3..10 byte relative matches within4095 bytes; otherwise absolute.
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
    mov    bl,cl
    sub    bl,3h
    mov    cl,4h
    shl    bl,cl
    add    ah,bl
    xchg ah,al
    jmp short lcw_write_offset
lcw_absolute_match:
    cmp    cx,40h
    ja lcw_long_match
    sub    cl,3h
    or     cl,0c0h
    mov    al,cl
    stosb
    jmp short lcw_absolute_offset
lcw_literal:
    ; Literal commands encode1..63 bytes; split before command reachesBF.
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
lcw_long_match:
    ; FF,length16,sourceOffset16 represents matches longer than64.
    mov    al,0ffh
    stosb
    mov    ax,word ptr cs:[lcw_match_length]
    stosw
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
lcw_finish:
    ;80 terminates; return wrapped destination offset delta inAX.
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
