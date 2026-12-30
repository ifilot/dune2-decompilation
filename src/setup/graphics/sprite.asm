; setup_sprite_encode, which makes a sprite from a rectangle of a page. The
; file is this one routine. Nothing in the program calls it, and DUNE2.EXE,
; which can only draw sprites, does not have it.
;
; Segment 11CB, 0004..036C; hand-written assembly.
;
; Main data
;   sprite_color_indices, sprite_palette
;                the colours found so far, in the code segment, for a sprite
;                with a palette of its own
;   setup_sprite_scratch
;                the rows before they are packed; its size is
;                setup_sprite_scratch_capacity
; The form of a sprite is described in raster.asm, which draws them; the rows
; are packed with setup_0ff2_0008 (resources/lcw.asm).
_DATA segment word public 'DATA'
extrn _setup_geometry_enabled:byte
extrn _setup_sprite_scan_offsets:byte
extrn _setup_sprite_encoded_size:byte
extrn _setup_sprite_scratch_capacity:byte
extrn _setup_sprite_scratch:byte
extrn _setup_sprite_scratch_segment:byte
_DATA ends
DGROUP group _DATA
extrn _setup_resource_slot_even:far
extrn _setup_memory_allocate:far
extrn _setup_0ff2_0008:far
extrn _setup_memory_reallocate:far
SPRITE_TEXT segment byte public 'CODE'
assume cs:SPRITE_TEXT, ds:DGROUP
public _setup_sprite_encode

; [11CB:0004] For each colour of the screen its number in the palette of the
; sprite, 0 while it has none.
sprite_color_indices:
    rept 256
        db 0
    endm

; [11CB:0104] The palette of the sprite; colour 0 is not used.
sprite_palette:
    rept 16
        db 0
    endm

; [11CB:0114] Make a sprite of a rectangle of the page that is drawn on.
;   void far *far setup_sprite_encode(int x, int y, int width, int height,
;       int flags);
; flags 1h gives the sprite a palette of its own, 2h leaves its rows unpacked.
; Returns the sprite in a block of its own, or 0 when there is no memory; its
; size goes to setup_sprite_encoded_size. Colour 0 becomes clear. Keeps every
; register except AX and DX. Nothing in the program calls it.
;
; ORIGINAL: a palette has room for 15 colours. Every further colour is given
; number 1, that of the first one found.
; DEFECT: the rows are packed straight into the block, which has room for them
; only as they are. Rows that do not pack well are written past its end before
; the size is looked at.
_setup_sprite_encode:
    push   bp
    mov    bp,sp
    sub    sp,014h
    push   bx
    push   cx
    push   ds
    push   es
    push   di
    push   si
    cld
    mov    word ptr [bp-010h],ds

    ; ES:DI = the top left corner: the segment of the page, the offset of row
    ; y plus x.
    push   word ptr ds:[_setup_geometry_enabled]
nosmart
    call far ptr _setup_resource_slot_even
smart
    pop    ax
    mov    es,dx
    mov    di,word ptr [bp+06h]
    mov    bx,word ptr [bp+08h]
    shl    bx,1
    lds    si,Dword ptr ds:[_setup_sprite_scan_offsets]
    mov    ax,word ptr [bx+si]
    add    di,ax
    mov    word ptr [bp-0ah],di
    mov    word ptr [bp-08h],es

    ; First pass: count the bytes of the rows in [bp-02h]. A pixel takes one,
    ; a run of clear pixels two for every 255 of them or part of that.
    mov    word ptr [bp-02h],00h
    mov    dx,word ptr [bp+0ch]

sprite_branch_014e:
    mov    cx,word ptr [bp+0ah]
    add    word ptr [bp-02h],cx
    push   di

sprite_branch_0155:
    jcxz sprite_branch_015d
    xor    ax,ax
    repne scasb
    je sprite_branch_0167

sprite_branch_015d:
    pop    di
    add    di,0140h
    dec    dx
    jne sprite_branch_014e
    jmp short sprite_branch_0189

sprite_branch_0167:
    ; A run: two bytes in place of BX pixels.
    add    word ptr [bp-02h],02h
    mov    bx,cx
    jcxz sprite_branch_0173
    repe scasb
    jne sprite_branch_0174

sprite_branch_0173:
    inc    bx

sprite_branch_0174:
    sub    bx,cx
    sub    word ptr [bp-02h],bx

sprite_branch_0179:
    cmp    bx,0ffh
    jle sprite_branch_0155
    sub    bx,0ffh
    add    word ptr [bp-02h],02h
    jmp short sprite_branch_0179

sprite_branch_0189:
    mov    ax,word ptr [bp-02h]

    ; [bp-14h] = the size of the rows; the whole has a header of 10 bytes and
    ; perhaps the 16 of the palette.
    mov    word ptr [bp-014h],ax
    add    word ptr [bp-02h],0ah
    test   word ptr [bp+0eh],01h
    je sprite_branch_019e
    add    word ptr [bp-02h],010h

sprite_branch_019e:
    mov    ds,word ptr [bp-010h]

    ; setup_memory_allocate(size, 0): size is a long.
    mov    ax,00h
    push   ax
    xor    ax,ax
    push   ax
    push   word ptr [bp-02h]
nosmart
    call far ptr _setup_memory_allocate
smart
    add    sp,06h
    or     dx,dx
    jne sprite_branch_01c0
    mov    word ptr ds:[_setup_sprite_encoded_size],00h
    jmp near ptr sprite_branch_0363

sprite_branch_01c0:
    mov    word ptr [bp-06h],ax
    mov    word ptr [bp-04h],dx
    les    di,Dword ptr [bp-06h]
    lds    si,Dword ptr [bp-0ah]
    mov    ax,word ptr [bp+0eh]
    and    ax,03h

    ; The header: flags, height, width, height again, size of the sprite, size
    ; of the unpacked rows.
    stosw
    mov    ax,word ptr [bp+0ch]
    stosb
    mov    ax,word ptr [bp+0ah]
    stosw
    mov    ax,word ptr [bp+0ch]
    stosb
    mov    ax,word ptr [bp-02h]
    stosw
    mov    ax,word ptr [bp-014h]
    stosw
    test   word ptr [bp+0eh],01h
    je sprite_branch_020d
    add    di,010h

    ; No colour has a number yet; the first one gets 1, kept in [bp-12h].
    mov    bx,0ffh

sprite_branch_01f4:
    mov    byte ptr cs:[bx+sprite_color_indices],00h
    dec    bx
    jns sprite_branch_01f4
    mov    byte ptr [bp-012h],01h
    mov    bx,0fh

sprite_branch_0204:
    mov    byte ptr cs:[bx+sprite_palette],00h
    dec    bx
    jns sprite_branch_0204

sprite_branch_020d:
    ; Second pass: write the rows.
    mov    dx,word ptr [bp+0ch]

sprite_branch_0210:
    mov    cx,word ptr [bp+0ah]
    push   si

sprite_branch_0214:
    lodsb
    or     al,al
    je sprite_branch_025c
    test   word ptr [bp+0eh],01h
    je sprite_branch_024f

    ; A colour that is new gets the next number. With 15 in use it gets 1.
    xor    bx,bx
    mov    bl,al
    cmp    byte ptr cs:[bx+sprite_color_indices],00h
    je sprite_branch_0233
    mov    al,byte ptr cs:[bx+sprite_color_indices]
    jmp short sprite_branch_024f

sprite_branch_0233:
    cmp    byte ptr [bp-012h],010h
    jne sprite_branch_023d
    mov    al,01h
    jmp short sprite_branch_024f

sprite_branch_023d:
    mov    bl,byte ptr [bp-012h]
    mov    byte ptr cs:[bx+sprite_palette],al
    xchg al,bl
    mov    byte ptr cs:[bx+sprite_color_indices],al
    inc    byte ptr [bp-012h]

sprite_branch_024f:
    stosb
    loop sprite_branch_0214

sprite_branch_0252:
    pop    si
    add    si,0140h
    dec    dx
    jne sprite_branch_0210
    jmp short sprite_branch_028b

sprite_branch_025c:
    ; Clear pixels: BX = how many follow each other in this row.
    mov    bx,01h
    dec    cx
    jcxz sprite_branch_026b

sprite_branch_0262:
    cmp    byte ptr [si],00h
    jne sprite_branch_026b
    inc    si
    inc    bx
    loop sprite_branch_0262

sprite_branch_026b:
    cmp    bx,0ffh
    jle sprite_branch_027d
    xor    al,al
    stosb
    mov    al,0ffh
    stosb
    sub    bx,0ffh
    jmp short sprite_branch_026b

sprite_branch_027d:
    or     bl,bl
    je sprite_branch_0287
    xor    al,al
    stosb
    mov    al,bl
    stosb

sprite_branch_0287:
    jcxz sprite_branch_0252
    jmp short sprite_branch_0214

sprite_branch_028b:
    test   word ptr [bp+0eh],02h
    je sprite_branch_0295
    jmp near ptr sprite_branch_0337

sprite_branch_0295:
    mov    ds,word ptr [bp-010h]

    ; Too large for the scratch area: leave the rows as they are, flag 2h.
    mov    ax,word ptr [bp-02h]
    cmp    ax,word ptr ds:[_setup_sprite_scratch_capacity]
    jle sprite_branch_02ab
    les    di,Dword ptr [bp-06h]
    or     word ptr es:[di],02h
    jmp near ptr sprite_branch_0337

sprite_branch_02ab:
    mov    ds,word ptr [bp-010h]

    ; Copy the rows to the scratch area.
    les    di,Dword ptr ds:[_setup_sprite_scratch]
    lds    si,Dword ptr [bp-06h]
    test   word ptr [bp+0eh],01h
    je sprite_branch_02bf
    add    si,010h

sprite_branch_02bf:
    add    si,0ah
    mov    word ptr [bp-0eh],si
    mov    word ptr [bp-0ch],ds
    mov    cx,word ptr [bp-014h]
    shr    cx,1
    rep movsw
    adc    cx,00h
    rep movsb
    mov    ds,word ptr [bp-010h]

    ; Pack them from there to their place in the sprite:
    ; setup_0ff2_0008(scratch, rows, size). AX = the packed size.
    mov    bx,word ptr ds:[_setup_sprite_scratch_segment]
    mov    si,word ptr ds:[_setup_sprite_scratch]
    les    di,Dword ptr [bp-0eh]
    push   word ptr [bp-014h]
    push   es
    push   di
    push   bx
    push   si
nosmart
    call far ptr _setup_0ff2_0008
smart
    add    sp,0ah
    cmp    word ptr [bp-014h],ax
    jle sprite_branch_031a
    les    di,Dword ptr [bp-06h]

    ; Smaller: give back the rest of the block.
    xchg   word ptr [bp-014h],ax
    sub    ax,word ptr [bp-014h]
    sub    word ptr [bp-02h],ax
    xor    dx,dx
    push   dx
    push   word ptr [bp-02h]
    push   es
    push   di
nosmart
    call far ptr _setup_memory_reallocate
smart
    add    sp,08h
    mov    word ptr [bp-06h],ax
    mov    word ptr [bp-04h],dx
    jmp short sprite_branch_0337

sprite_branch_031a:
    ; Not smaller: put the rows back and set flag 2h.
    lds    si,Dword ptr ds:[_setup_sprite_scratch]
    les    di,Dword ptr [bp-0eh]
    mov    cx,word ptr [bp-014h]
    shr    cx,1
    rep movsw
    adc    cx,00h
    rep movsb
    mov    ds,word ptr [bp-010h]
    les    di,Dword ptr [bp-06h]
    or     word ptr es:[di],02h

sprite_branch_0337:
    les    di,Dword ptr [bp-06h]

    ; The size at last, and the palette behind the header.
    mov    ax,word ptr [bp-02h]
    mov    word ptr es:[di+06h],ax
    mov    ds,word ptr [bp-010h]
    mov    word ptr ds:[_setup_sprite_encoded_size],ax
    test   word ptr [bp+0eh],01h
    je sprite_branch_035e
    les    di,Dword ptr [bp-06h]
    add    di,0ah
    push   cs
    pop    ds
    mov    si,offset sprite_palette
    mov    cx,08h
    rep movsw

sprite_branch_035e:
    les    ax,Dword ptr [bp-06h]
    mov    dx,es

sprite_branch_0363:
    pop    si
    pop    di
    pop    es
    pop    ds
    pop    cx
    pop    bx
    mov    sp,bp
    pop    bp
    retf
SPRITE_TEXT ends
end
