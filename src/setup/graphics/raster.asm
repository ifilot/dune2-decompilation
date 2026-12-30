; Sprites: setup_raster_draw, which draws one sprite on a page, clipped to a
; screen window, with its many options, and small routines that find a sprite
; in a table and read its header.
;
; Segment 1013, 0002..088A. The source is that of
; src/dune2/engine/video/sprite.asm. SETUP uses the drawing routine for the
; mouse pointer only; no pointer is shown in its text screens. The other
; public routines are not called.
;
; Main data
;   a sprite     a header of 10 bytes, 16 colours if bit 1h of its flags is
;                set, and the rows. A row is a string of bytes: a colour, or
;                0 and a count of clear pixels. The rows are packed for
;                setup_resource_decode4 (resources/decoder.asm) unless bit 2h is set.
;                The header: word flags, byte height, word width, byte height
;                again, word size of the sprite, word size of the unpacked
;                rows.
;   setup_sprite_scratch
;                where a packed sprite is unpacked before it is drawn
;   the code segment
;                holds the dispatch tables and the few variables the pixel
;                routines need while DS and ES are in other use
;
; The flags argument of setup_raster_draw, with the names used below. A plus
; sign marks an extra argument.
;   DRAW_MIRROR          1h  left and right exchanged
;   DRAW_UPSIDE_DOWN     2h  rows drawn from the bottom up
;   DRAW_SCALED          4h  + scale x, scale y
;   DRAW_REMAP         100h  + far table, count
;   DRAW_WOBBLE        200h  copy pixels from the right
;   DRAW_OWN_PALETTE   400h  look colours up in a palette
;   DRAW_PRIORITY      800h  + priority
;   DRAW_DITHER       1000h  + step for DRAW_WOBBLE
;   DRAW_PALETTE      2000h  + far palette
;   DRAW_IN_WINDOW    4000h  x, y count from the corner of the window
;   DRAW_CENTRED      8000h  x, y are the middle of the sprite
;
; How the routines relate
;   setup_raster_draw reads its options, picks one routine of each kind from
;   the three dispatch tables by the flags, clips, and goes through the rows.
;   For each row it calls the skip routine for the source pixels left of the
;   window, the paint routine for the visible ones (it calls the pixel
;   routine once for each pixel that is not clear) and the skip routine for
;   the rest. All of them use the stack frame of setup_raster_draw through BP.
;
; Conventions: arguments as C passes them, the first at [bp+6]; the caller
; removes them. The far routines keep every register except the result in AX
; or DX:AX. The direction flag must be clear on entry; no routine here changes
; it.
_DATA segment word public 'DATA'
extrn _setup_raster_lookup_a:byte
extrn _setup_raster_lookup_b:byte
extrn _setup_sprite_scratch:byte
extrn _setup_sprite_scan_offsets:byte
extrn _setup_sprite_scratch_capacity:byte
extrn _setup_sprite_scratch_segment:byte
_DATA ends
DGROUP group _DATA
extrn _setup_resource_slot:far
extrn _setup_resource_slot_even:far
extrn _setup_resource_decode4:far
RASTER_TEXT segment byte public 'CODE'
assume cs:RASTER_TEXT, ds:DGROUP
public _setup_sprite_select
public _setup_sprite_flags
public _setup_sprite_size
public _setup_sprite_scaled_width
public _setup_sprite_scaled_height
public _setup_raster_lookup_slots
public _setup_raster_draw
public _setup_sprite_scratch_set
public raster_row_04ce
public raster_row_0503
public raster_row_074e
public raster_row_07e0
public raster_row_04ee
public raster_row_0525
public raster_row_079a
public raster_row_082c
public raster_pixel_053c
public raster_pixel_0540
public raster_pixel_0555
public raster_pixel_0584
public raster_pixel_059c
public raster_pixel_05db
public raster_pixel_05a6
public raster_pixel_05f0
public raster_pixel_060c
public raster_pixel_0639
public raster_pixel_0679
public raster_pixel_06a9
public raster_pixel_0721
public raster_pixel_06cb

; The two row tables are indexed by the low byte of the flags, which must be
; 0..7: DRAW_MIRROR, DRAW_UPSIDE_DOWN and DRAW_SCALED. Drawing upside down
; needs no routine of its own.

; [1013:0002] The routines that pass over source pixels.
raster_row_dispatch:
    dw offset raster_row_04ce
    dw offset raster_row_0503
    dw offset raster_row_04ce
    dw offset raster_row_0503
    dw offset raster_row_074e
    dw offset raster_row_07e0
    dw offset raster_row_074e
    dw offset raster_row_07e0

; [1013:0012] The routines that paint source pixels.
raster_state_0012:
    dw offset raster_row_04ee
    dw offset raster_row_0525
    dw offset raster_row_04ee
    dw offset raster_row_0525
    dw offset raster_row_079a
    dw offset raster_row_082c
    dw offset raster_row_079a
    dw offset raster_row_082c

; [1013:0022] The routines that write one pixel, indexed by bits 8..11 of the
; flags: 1 DRAW_REMAP, 2 DRAW_WOBBLE, 4 DRAW_OWN_PALETTE, 8 DRAW_PRIORITY.
; Remap and wobble together mean something of their own: the pixel on the
; screen is remapped, whatever colour the sprite has.
raster_pixel_dispatch:
    dw offset raster_pixel_053c         ; 0 plain
    dw offset raster_pixel_0540         ; 1 remap
    dw offset raster_pixel_0555         ; 2 wobble
    dw offset raster_pixel_0584         ; 3 remap the screen
    dw offset raster_pixel_059c         ; 4 palette
    dw offset raster_pixel_05db         ; 5 palette, remap
    dw offset raster_pixel_05a6         ; 6 palette, wobble
    dw offset raster_pixel_0584         ; 7 remap the screen
    dw offset raster_pixel_05f0         ; 8 priority
    dw offset raster_pixel_060c         ; 9 priority, remap
    dw offset raster_pixel_0639         ; 10 priority, wobble
    dw offset raster_pixel_0679         ; 11 priority, remap the screen
    dw offset raster_pixel_06a9         ; 12 priority, palette
    dw offset raster_pixel_0721         ; 13 priority, palette, remap
    dw offset raster_pixel_06cb         ; 14 priority, palette, wobble
    dw offset raster_pixel_0679         ; 15 priority, remap the screen

; [1013:0042] The first word is the offset of the current one among the eight
; behind it. Each draw with DRAW_WOBBLE moves it on by one word, so the
; picture changes from one draw to the next. The eight words say how many
; pixels to the right a wobbling pixel is copied from.
raster_direction_indices:
    dw 0,2,4,6,4,2,4,6,4

; [1013:0054] The distance for this draw, one of the eight. The 5 is never
; used: a draw with DRAW_WOBBLE sets the word first.
raster_neighbor_stride:
    db 005h,000h

; [1013:0056] How often a pixel wobbles: this is added to the fraction for
; each pixel, and the pixel wobbles when the sum reaches 256.
raster_dither_step:
    rept 2
        db 0
    endm

; [1013:0058] The fraction, 0 at the start of a draw.
raster_dither_fraction:
    rept 2
        db 0
    endm

; [1013:005A] The segment of the priority page (setup_raster_lookup_slots).
raster_lookup_segment_a:
    rept 2
        db 0
    endm

; [1013:005C] The segment of the cover page (setup_raster_lookup_slots).
raster_lookup_segment_b:
    rept 2
        db 0
    endm

; [1013:005E] Find a sprite in a table of sprites.
;   unsigned char far *far setup_sprite_select(unsigned char far *table,
;       int index);
; The table begins with a word, the number of sprites, and a word for each of
; them, its offset from the start of the table. Returns a far pointer in
; DX:AX, or 0 if the segment of the table is 0, the index is not below the
; number or the offset is 0. Nothing in the program calls it.
_setup_sprite_select:
    push   bp
    mov    bp,sp
    push   cx
    push   ds
    push   si
    xor    dx,dx
    xor    ax,ax
    cmp    word ptr [bp+08h],00h
    je raster_branch_0093
    lds    si,Dword ptr [bp+06h]
    lodsw
    mov    cx,ax                        ; the number of sprites
    mov    ax,word ptr [bp+0ah]

    ; Unsigned, so a negative index fails too.
    cmp    ax,cx
    jae raster_branch_0084

    ; SI = the offset word of this sprite.
    add    si,ax
    add    si,ax
    cmp    word ptr [si],00h
    jne raster_branch_008a

raster_branch_0084:
    xor    dx,dx
    xor    ax,ax
    jmp short raster_branch_0093

raster_branch_008a:
    mov    si,word ptr [si]
    add    si,word ptr [bp+06h]
    mov    dx,ds
    mov    ax,si

raster_branch_0093:
    pop    si
    pop    ds
    pop    cx
    pop    bp
    retf

; [1013:0098] The flags of a sprite, the first word of its header.
;   int far setup_sprite_flags(void far *sprite);
; Returns 0 for a sprite whose segment is 0. Nothing in the program calls it.
_setup_sprite_flags:
    push   bp
    mov    bp,sp
    push   ds
    push   si
    xor    ax,ax
    cmp    word ptr [bp+08h],00h
    je raster_branch_00a9
    lds    si,Dword ptr [bp+06h]
    lodsw

raster_branch_00a9:
    pop    si
    pop    ds
    pop    bp
    retf

; [1013:00AD] The word at +6 of a sprite, its size in bytes. As a C routine:
; unsigned far setup_sprite_size(void far *sprite). Returns 0 for a sprite
; whose segment is 0. Nothing in the program calls it.
_setup_sprite_size:
    push   bp
    mov    bp,sp
    push   ds
    push   si
    xor    ax,ax
    cmp    word ptr [bp+08h],00h
    je raster_branch_00c0
    lds    si,Dword ptr [bp+06h]
    mov    ax,word ptr [si+06h]

raster_branch_00c0:
    pop    si
    pop    ds
    pop    bp
    retf

; [1013:00C4] The width of a sprite in pixels when it is drawn with a scale:
; width * scale / 256, rounded down. As a C routine: unsigned far
; setup_sprite_scaled_width(void far *sprite, unsigned scale). The pointer is
; not tested. Nothing in the program calls it.
_setup_sprite_scaled_width:
    push   bp
    mov    bp,sp
    push   ds
    push   si
    push   dx
    mov    ax,word ptr [bp+0ah]
    lds    si,Dword ptr [bp+06h]
    mul    word ptr [si+03h]

    ; AX = the middle two bytes of DX:AX, the product / 256.
    mov    al,ah
    mov    ah,dl
    pop    dx
    pop    si
    pop    ds
    pop    bp
    retf

; [1013:00DC] The same for the height, a byte in the header. As a C routine:
; unsigned far setup_sprite_scaled_height(void far *sprite, unsigned scale).
; Nothing in the program calls it.
_setup_sprite_scaled_height:
    push   bp
    mov    bp,sp
    push   ds
    push   si
    push   dx
    lds    si,Dword ptr [bp+06h]
    add    si,02h
    xor    ax,ax
    lodsb
    mul    word ptr [bp+0ah]
    mov    al,ah
    mov    ah,dl
    pop    dx
    pop    si
    pop    ds
    pop    bp
    retf

; [1013:00F7] Choose the two pages DRAW_PRIORITY works with. As a C routine:
; void far setup_raster_lookup_slots(int priority_page, int cover_page).
; Nothing in the program calls it.
;
; The priority page holds a number for each pixel of the screen, the cover
; page a picture. A pixel is drawn if the priority of the sprite is not below
; the number there; else it gets the colour of the cover page, so that what is
; on that page seems to stand in front of the sprite.
_setup_raster_lookup_slots:
    push   bp
    mov    bp,sp
    push   ax
    push   dx
    mov    ax,word ptr [bp+06h]
    push   ax
nosmart
    call far ptr _setup_resource_slot
smart
    pop    ax
    mov    word ptr cs:[raster_lookup_segment_a],dx
    mov    word ptr ds:[_setup_raster_lookup_a],dx
    mov    ax,word ptr [bp+08h]
    push   ax
nosmart
    call far ptr _setup_resource_slot
smart
    pop    ax
    mov    word ptr cs:[raster_lookup_segment_b],dx
    mov    word ptr ds:[_setup_raster_lookup_b],dx
    pop    dx
    pop    ax
    pop    bp
    retf

; [1013:0126] Draw a sprite on a page, clipped to a screen window.
;   void far setup_raster_draw(int page, unsigned char far *sprite, int x,
;       int y, int window, int flags, ...);
;
;   x, y     pixels from the corner of the screen, or of the window with
;            DRAW_IN_WINDOW; the top left corner of the sprite, or its
;            middle with DRAW_CENTRED
;   window   an index of the window records at DS:02E6
;   flags    the DRAW_ bits. Some announce arguments, which follow the
;            flags in this order:
;            DRAW_PALETTE   far pointer to 16 colours, used in place of
;                           those of the sprite
;            DRAW_REMAP     far pointer to a table of 256 colours, and how
;                           many times a colour goes through it; 0 turns
;                           the flag off
;            DRAW_DITHER    a step: of 256 pixels, how many wobble
;            DRAW_PRIORITY  the priority of the sprite
;            DRAW_SCALED    scale x and scale y, 256 is full size
;
; Colour 0 is clear. Nothing is drawn for a null sprite (its segment plus its
; offset is 0), nor when the scaled width or height is 0. DRAW_OWN_PALETTE is
; set here for a sprite that has a palette; a DRAW_PALETTE for a sprite
; without one has no effect.
;
; DEFECT: when the window cuts off the side a scaled row starts at (the left,
; or the right for a mirrored sprite), the part of the first source pixel that
; lies outside is added to the start fraction, where it should be taken away.
; The rest of the row comes out too far along, and with a scale x above 256 a
; few pixels of colour 0 may be drawn in front of it. (When the cut lies
; within the first source pixel of the row, that part is ignored.)
_setup_raster_draw:
    push   bp
    mov    bp,sp
    sub    sp,040h
    push   ax
    push   bx
    push   cx
    push   dx
    push   ds
    push   es
    push   di
    push   si
    les    di,Dword ptr [bp+08h]
    mov    ax,es
    add    ax,di
    jne raster_branch_0140
    jmp near ptr raster_branch_04c2

raster_branch_0140:
    ; A sprite with colours of its own always has them looked up.
    mov    word ptr [bp-03eh],ds
    test   byte ptr es:[di],01h
    je raster_branch_014e
    or     word ptr [bp+012h],0400h

raster_branch_014e:
    ; Fetch the optional arguments, in the order of the flags above.
    ; [bp+di+12h] is the next optional argument from here on.
    mov    di,02h
    test   word ptr [bp+012h],02000h
    je raster_branch_0164
    les    ax,Dword ptr [bp+di+012h]
    mov    word ptr [bp-03ch],ax
    mov    word ptr [bp-03ah],es
    add    di,04h

raster_branch_0164:
    ; The remap table and how often to use it.
    test   word ptr [bp+012h],0100h
    je raster_branch_0186
    les    ax,Dword ptr [bp+di+012h]
    mov    word ptr [bp-024h],ax
    mov    word ptr [bp-022h],es
    mov    ax,word ptr [bp+di+016h]
    or     ax,ax
    jne raster_branch_0180
    and    word ptr [bp+012h],0feffh

raster_branch_0180:
    mov    word ptr [bp-026h],ax
    add    di,06h

raster_branch_0186:
    test   word ptr [bp+012h],0200h
    je raster_branch_01ba

    ; Go to the next of the eight distances.
    inc    word ptr cs:[raster_direction_indices]
    inc    word ptr cs:[raster_direction_indices]
    and    word ptr cs:[raster_direction_indices],0fh
    mov    bx,044h
    add    bx,word ptr cs:[raster_direction_indices]
    mov    ax,word ptr cs:[bx]
    mov    word ptr cs:[raster_neighbor_stride],ax

    ; Every pixel wobbles, unless DRAW_DITHER gives another step.
    mov    word ptr cs:[raster_dither_fraction],00h
    mov    word ptr cs:[raster_dither_step],0100h

raster_branch_01ba:
    test   word ptr [bp+012h],01000h
    je raster_branch_01cb
    mov    ax,word ptr [bp+di+012h]
    mov    word ptr cs:[raster_dither_step],ax
    add    di,02h

raster_branch_01cb:
    ; The priority and the two scales.
    test   word ptr [bp+012h],0800h
    je raster_branch_01db
    mov    ax,word ptr [bp+di+012h]
    mov    byte ptr [bp-016h],al
    add    di,02h

raster_branch_01db:
    test   word ptr [bp+012h],04h
    je raster_branch_01f0
    les    ax,Dword ptr [bp+di+012h]
    mov    word ptr [bp-02eh],ax
    mov    word ptr [bp-030h],es
    add    di,04h
    jmp short raster_branch_01f5

raster_branch_01f0:
    ; Unscaled rows go through [bp-32h] too, one row at a time.
    mov    word ptr [bp-030h],0100h

raster_branch_01f5:
    ; Pick the three routines.
    mov    word ptr [bp-032h],00h
    xor    bx,bx
    mov    bl,byte ptr [bp+012h]
    shl    bl,1
    mov    ax,word ptr cs:[bx+raster_row_dispatch]
    mov    word ptr [bp-04h],ax
    mov    ax,word ptr cs:[bx+raster_state_0012]
    mov    word ptr [bp-06h],ax
    mov    bl,byte ptr [bp+013h]
    and    bl,0fh
    shl    bl,1
    mov    ax,word ptr cs:[bx+raster_pixel_dispatch]
    mov    word ptr [bp-02h],ax

    ; ES:DI = the page, SI = the window record.
    push   word ptr [bp+06h]
nosmart
    call far ptr _setup_resource_slot_even
smart
    pop    ax
    mov    es,dx
    xor    di,di
    mov    si,02e6h
    mov    cl,04h
    mov    ax,word ptr [bp+010h]
    shl    ax,cl
    add    si,ax

    ; DI moves to the left edge of the window; x counts from there from now
    ; on. y stays, or becomes, a row of the screen.
    mov    cl,03h
    mov    ax,word ptr [si]
    shl    ax,cl
    add    di,ax
    test   word ptr [bp+012h],04000h
    jne raster_branch_024c
    sub    word ptr [bp+0ch],ax

raster_branch_024c:
    mov    ax,word ptr [si+04h]
    shl    ax,cl
    mov    word ptr [bp-0ch],ax
    mov    ax,word ptr [si+02h]
    mov    word ptr [bp-08h],ax
    test   word ptr [bp+012h],04000h
    je raster_branch_0264
    add    word ptr [bp+0eh],ax

raster_branch_0264:
    add    ax,word ptr [si+06h]
    mov    word ptr [bp-0ah],ax

    ; The header. AX = the height, scaled if asked for.
    lds    si,Dword ptr [bp+08h]
    lodsw
    mov    word ptr [bp-0eh],ax
    xor    ax,ax
    lodsb
    test   word ptr [bp+012h],04h
    je raster_branch_0289
    mul    word ptr [bp-030h]
    mov    al,ah
    mov    ah,dl
    or     ax,ax
    jne raster_branch_0289
    jmp near ptr raster_branch_04c2

raster_branch_0289:
    test   word ptr [bp+012h],08000h
    je raster_branch_0297
    mov    dx,ax
    shr    dx,1
    sub    word ptr [bp+0eh],dx

raster_branch_0297:
    mov    word ptr [bp-010h],ax

    ; The same for the width.
    lodsw
    mov    word ptr [bp-018h],ax
    test   word ptr [bp+012h],04h
    je raster_branch_02b3
    mul    word ptr [bp-02eh]
    mov    al,ah
    mov    ah,dl
    or     ax,ax
    jne raster_branch_02b3
    jmp near ptr raster_branch_04c2

raster_branch_02b3:
    test   word ptr [bp+012h],08000h
    je raster_branch_02c1
    mov    dx,ax
    shr    dx,1
    sub    word ptr [bp+0ch],dx

raster_branch_02c1:
    mov    word ptr [bp-012h],ax
    mov    word ptr [bp-014h],ax

    ; BX = the size of the unpacked rows.
    add    si,03h
    lodsw
    mov    bx,ax

    ; Use the palette of the sprite if none was passed.
    test   word ptr [bp-0eh],01h
    je raster_branch_02e1
    test   word ptr [bp+012h],02000h
    jne raster_branch_02e1
    mov    word ptr [bp-03ch],si
    mov    word ptr [bp-03ah],ds

raster_branch_02e1:
    test   word ptr [bp+012h],0400h
    je raster_branch_02eb
    add    si,010h

raster_branch_02eb:
    ; Unpack the rows to the scratch area. DS is DGROUP for the call.
    test   word ptr [bp-0eh],02h
    jne raster_branch_0310
    push   es
    push   di
    push   bx                           ; the size, last argument of the call
    mov    bx,ds                        ; BX:SI = the packed rows
    mov    ds,word ptr [bp-03eh]
    les    di,Dword ptr ds:[_setup_sprite_scratch]
    push   es
    push   di
    push   bx
    push   si
nosmart
    call far ptr _setup_resource_decode4 ; (source, target, size)
smart
    add    sp,0ah
    lds    si,Dword ptr ds:[_setup_sprite_scratch]
    pop    di
    pop    es

raster_branch_0310:
    ; Rows in front of the window. AX = the distance of the first row that is
    ; drawn from the edge it starts at: the top, or the bottom for a sprite
    ; that is upside down. Negative if rows lie outside.
    test   word ptr [bp+012h],02h
    jne raster_branch_031f
    mov    ax,word ptr [bp+0eh]
    sub    ax,word ptr [bp-08h]
    jmp short raster_branch_0328

raster_branch_031f:
    mov    ax,word ptr [bp-0ah]
    sub    ax,word ptr [bp+0eh]
    sub    ax,word ptr [bp-010h]

raster_branch_0328:
    jns raster_branch_0381
    add    word ptr [bp-010h],ax
    jg raster_branch_0332
    jmp near ptr raster_branch_04c2

raster_branch_0332:
    ; Read over source rows until that many screen rows are used up.
    neg    ax
    mov    word ptr [bp-028h],ax

raster_branch_0337:
    mov    word ptr [bp-040h],00h
    mov    word ptr [bp-036h],si
    mov    word ptr [bp-034h],ds
    mov    cx,word ptr [bp-018h]
    mov    word ptr [bp-01ah],cx
    xor    dx,dx
    call   word ptr [bp-04h]

    ; After the addition the high byte of [bp-32h] is the number of screen
    ; rows this source row makes; at 0 the row is scaled away.
    mov    ax,word ptr [bp-030h]
    add    word ptr [bp-032h],ax
    test   word ptr [bp-032h],0ff00h
    je raster_branch_0337
    xor    ax,ax
    xchg   byte ptr [bp-031h],al
    sub    word ptr [bp-028h],ax
    jg raster_branch_0337
    jns raster_branch_0374

    ; This source row reaches into the window: go back to its start, and keep
    ; in [bp-31h] how many of its screen rows are left.
    lds    si,Dword ptr [bp-036h]
    xor    al,al
    neg    word ptr [bp-028h]
    mov    ah,byte ptr [bp-028h]
    add    word ptr [bp-032h],ax

raster_branch_0374:
    test   word ptr [bp+012h],02h
    jne raster_branch_0381
    mov    ax,word ptr [bp-08h]
    mov    word ptr [bp+0eh],ax

raster_branch_0381:
    ; Rows behind the window. AX = the rows from the first visible one to the
    ; edge at the other end.
    test   word ptr [bp+012h],02h
    jne raster_branch_0390
    mov    ax,word ptr [bp-0ah]
    sub    ax,word ptr [bp+0eh]
    jmp short raster_branch_0399

raster_branch_0390:
    mov    ax,word ptr [bp+0eh]
    add    ax,word ptr [bp-010h]
    sub    ax,word ptr [bp-08h]

raster_branch_0399:
    js raster_branch_03f5
    je raster_branch_03f5
    cmp    ax,word ptr [bp-010h]
    jae raster_branch_03b2
    mov    word ptr [bp-010h],ax
    test   word ptr [bp+012h],02h
    je raster_branch_03b2

    ; Upside down, the last row to be drawn is the top one.
    mov    ax,word ptr [bp-08h]
    mov    word ptr [bp+0eh],ax

raster_branch_03b2:
    ; Columns left of the window.
    mov    word ptr [bp-01ch],00h
    mov    ax,word ptr [bp+0ch]
    or     ax,ax
    jns raster_branch_03d0
    add    word ptr [bp-012h],ax
    neg    ax
    mov    word ptr [bp-01ch],ax
    cmp    ax,word ptr [bp-014h]
    jae raster_branch_03f5
    xor    ax,ax
    mov    word ptr [bp+0ch],ax

raster_branch_03d0:
    ; Columns right of the window.
    mov    word ptr [bp-01eh],00h
    mov    ax,word ptr [bp-0ch]
    sub    ax,word ptr [bp+0ch]
    js raster_branch_03f5
    je raster_branch_03f5
    cmp    ax,word ptr [bp-012h]
    jae raster_branch_03f8
    mov    word ptr [bp-012h],ax
    mov    ax,word ptr [bp-014h]
    sub    ax,word ptr [bp-01ch]
    sub    ax,word ptr [bp-012h]
    mov    word ptr [bp-01eh],ax
    jmp short raster_branch_03f8

raster_branch_03f5:
    jmp near ptr raster_branch_04c2

raster_branch_03f8:
    ; DI = where the first row starts: at the top going down, or at the bottom
    ; going up.
    mov    word ptr [bp-038h],0140h
    push   si
    push   ds
    mov    ds,word ptr [bp-03eh]
    mov    bx,word ptr [bp+0eh]
    test   word ptr [bp+012h],02h
    je raster_branch_0413
    neg    word ptr [bp-038h]
    add    bx,word ptr [bp-010h]
    dec    bx

raster_branch_0413:
    shl    bx,1
    lds    si,Dword ptr ds:[_setup_sprite_scan_offsets]
    mov    ax,word ptr [bx+si]
    pop    ds
    pop    si
    add    ax,word ptr [bp+0ch]
    add    di,ax
    mov    word ptr [bp-020h],di

    ; Mirrored, a row starts at its right end and what is cut off changes
    ; sides.
    test   word ptr [bp+012h],01h
    je raster_branch_043e
    mov    ax,word ptr [bp-01ch]
    xchg   word ptr [bp-01eh],ax
    mov    word ptr [bp-01ch],ax
    mov    ax,word ptr [bp-012h]
    dec    ax
    add    di,ax
    add    word ptr [bp-020h],ax

raster_branch_043e:
    test   word ptr [bp+012h],04h
    je raster_branch_045c

    ; The skip routine leaves out the rest of a scaled row by itself (FFFFh).
    ; Turn [bp-1ch] into source pixels: DX:AX = [bp-1ch] * 256, divided by the
    ; scale. The remainder is the fraction to start with.
    mov    word ptr [bp-01eh],00h
    xor    dx,dx
    mov    ax,word ptr [bp-01ch]
    xchg dl,ah
    xchg ah,al
    div    word ptr [bp-02eh]
    mov    word ptr [bp-01ch],ax
    mov    word ptr [bp-040h],dx

raster_branch_045c:
    ; Part of a source row may be left from the clipping at the top.
    test   word ptr [bp-032h],0ff00h
    je raster_branch_0465
    jmp short raster_branch_0482

raster_branch_0465:
    ; Go on until a source row makes at least one screen row.
    xor    dx,dx
    mov    ax,word ptr [bp-030h]
    add    word ptr [bp-032h],ax
    test   word ptr [bp-032h],0ff00h
    jne raster_branch_047c
    mov    cx,word ptr [bp-018h]
    call   word ptr [bp-04h]            ; scaled away: read over it
    jmp short raster_branch_0465

raster_branch_047c:
    ; A row may have to be drawn again.
    mov    word ptr [bp-036h],si
    mov    word ptr [bp-034h],ds

raster_branch_0482:
    ; One screen row. The skip and paint routines take a count in CX and
    ; return 0, or minus the pixels they went too far within a clear run.
    mov    ax,word ptr [bp-018h]
    mov    word ptr [bp-01ah],ax
    xor    dx,dx
    xor    ax,ax
    mov    cx,word ptr [bp-01ch]
    jcxz raster_branch_049a
    call   word ptr [bp-04h]
    cmp    word ptr [bp-01ah],00h
    je raster_branch_04aa

raster_branch_049a:
    add    cx,word ptr [bp-012h]
    jle raster_branch_04a2
    call   word ptr [bp-06h]

raster_branch_04a2:
    add    cx,word ptr [bp-01eh]
    jcxz raster_branch_04aa
    call   word ptr [bp-04h]

raster_branch_04aa:
    ; Next screen row; the same source row again while [bp-31h] says so.
    mov    ax,word ptr [bp-038h]
    add    word ptr [bp-020h],ax
    mov    di,word ptr [bp-020h]
    dec    word ptr [bp-010h]
    je raster_branch_04c2
    dec    byte ptr [bp-031h]
    je raster_branch_0465
    lds    si,Dword ptr [bp-036h]
    jmp short raster_branch_0482

raster_branch_04c2:
    pop    si
    pop    di
    pop    es
    pop    ds
    pop    dx
    pop    cx
    pop    bx
    pop    ax
    mov    sp,bp
    pop    bp
    retf

; The row routines. All take CX = a number of pixels, DS:SI = the source
; bytes, ES:DI = the screen, BP = the frame of setup_raster_draw, and leave SI
; behind what they read. AX and BX are lost.
;
; [1013:04CE] Pass over CX source pixels. DI stays, but a clear run that goes
; on behind them moves it by the rest. Returns CX = 0, or minus that rest.
raster_row_04ce:
    push   es
    mov    bx,ds
    mov    es,bx
    xchg si,di

raster_branch_04d5:
    ; Look for the next 0, each byte before it is one pixel.
    xor    ax,ax
    repne scasb
    je raster_branch_04dd
    jcxz raster_branch_04e6

raster_branch_04dd:
    ; The byte behind the 0 is the length of the run; the 0 itself is not a
    ; pixel, so its count is given back.
    mov    al,byte ptr es:[di]
    inc    di
    inc    cx
    sub    cx,ax
    jg raster_branch_04d5

raster_branch_04e6:
    mov    ds,bx
    xchg si,di
    pop    es
    sub    di,cx
    ret

; [1013:04EE] Paint CX pixels to the right. AH must be 0. Returns CX = 0, or
; minus the pixels of a clear run that lie behind them.
raster_row_04ee:
    lodsb
    or     al,al
    je raster_branch_04fb
    call   word ptr [bp-02h]
    inc    di
    loop raster_row_04ee
    jmp short raster_branch_0502

raster_branch_04fb:
    lodsb
    add    di,ax
    sub    cx,ax
    jg raster_row_04ee

raster_branch_0502:
    ret

; [1013:0503] raster_row_04ce for a mirrored sprite: DI moves to the left.
raster_row_0503:
    push   es
    mov    ax,ds
    mov    es,ax
    xchg si,di

raster_branch_050a:
    xor    ax,ax
    repne scasb
    je raster_branch_0512
    jcxz raster_branch_051b

raster_branch_0512:
    mov    al,byte ptr es:[di]
    inc    di
    inc    cx
    sub    cx,ax
    jg raster_branch_050a

raster_branch_051b:
    mov    ax,es
    mov    ds,ax
    xchg si,di
    pop    es
    add    di,cx
    ret

; [1013:0525] raster_row_04ee for a mirrored sprite: it paints to the left.
raster_row_0525:
    xor    ah,ah

raster_branch_0527:
    lodsb
    or     al,al
    je raster_branch_0534
    call   word ptr [bp-02h]
    dec    di
    loop raster_branch_0527
    jmp short raster_branch_053b

raster_branch_0534:
    lodsb
    sub    di,ax
    sub    cx,ax
    jg raster_branch_0527

raster_branch_053b:
    ret

; The pixel routines. All take AL = a colour of the sprite, not 0, ES:DI = the
; place on the screen and BP = the frame of setup_raster_draw, and keep every
; register except AL and BX. Those with a priority use the byte at DI in the
; priority page and in the cover page.
;
; [1013:053C] Write the colour as it is.
raster_pixel_053c:
    mov    byte ptr es:[di],al
    ret

; [1013:0540] Send the colour through the remap table, [bp-26h] times.
raster_pixel_0540:
    push   ds
    mov    word ptr [bp-028h],cx
    lds    bx,Dword ptr [bp-024h]
    mov    cx,word ptr [bp-026h]

raster_branch_054a:
    xlat
    loop raster_branch_054a
    mov    byte ptr es:[di],al
    mov    cx,word ptr [bp-028h]
    pop    ds
    ret

; [1013:0555] Write the colour, or copy the screen pixel
; raster_neighbor_stride to the right when the fraction reaches 256.
raster_pixel_0555:
    mov    bx,word ptr cs:[raster_dither_fraction]
    add    bx,word ptr cs:[raster_dither_step]
    or     bh,bh
    jne raster_branch_056c
    mov    word ptr cs:[raster_dither_fraction],bx
    mov    byte ptr es:[di],al
    ret

raster_branch_056c:
    xor    bh,bh
    mov    word ptr cs:[raster_dither_fraction],bx
    add    di,word ptr cs:[raster_neighbor_stride]
    mov    al,byte ptr es:[di]
    sub    di,word ptr cs:[raster_neighbor_stride]
    mov    byte ptr es:[di],al
    ret

; [1013:0584] Send the colour that is on the screen through the remap table.
; The colour of the sprite is not used.
raster_pixel_0584:
    push   ds
    mov    word ptr [bp-028h],cx
    lds    bx,Dword ptr [bp-024h]
    mov    cx,word ptr [bp-026h]
    mov    al,byte ptr es:[di]

raster_branch_0591:
    xlat
    loop raster_branch_0591
    mov    byte ptr es:[di],al
    mov    cx,word ptr [bp-028h]
    pop    ds
    ret

; [1013:059C] Take the colour from the palette.
raster_pixel_059c:
    push   ds
    lds    bx,Dword ptr [bp-03ch]
    xlat
    mov    byte ptr es:[di],al
    pop    ds
    ret

; [1013:05A6] raster_pixel_0555 with the colour taken from the palette.
raster_pixel_05a6:
    mov    bx,word ptr cs:[raster_dither_fraction]
    add    bx,word ptr cs:[raster_dither_step]
    or     bh,bh
    jne raster_branch_05c3
    mov    word ptr cs:[raster_dither_fraction],bx
    push   ds
    lds    bx,Dword ptr [bp-03ch]
    xlat
    mov    byte ptr es:[di],al
    pop    ds
    ret

raster_branch_05c3:
    xor    bh,bh
    mov    word ptr cs:[raster_dither_fraction],bx
    add    di,word ptr cs:[raster_neighbor_stride]
    mov    al,byte ptr es:[di]
    sub    di,word ptr cs:[raster_neighbor_stride]
    mov    byte ptr es:[di],al
    ret

; [1013:05DB] Take the colour from the palette, then remap it.
raster_pixel_05db:
    push   ds
    push   cx
    lds    bx,Dword ptr [bp-03ch]
    xlat
    lds    bx,Dword ptr [bp-024h]
    mov    cx,word ptr [bp-026h]

raster_branch_05e7:
    xlat
    loop raster_branch_05e7
    mov    byte ptr es:[di],al
    pop    cx
    pop    ds
    ret

; [1013:05F0] Write the colour, or the pixel of the cover page where the
; priority of the sprite is below the number on the priority page.
raster_pixel_05f0:
    push   ds
    mov    ds,word ptr cs:[raster_lookup_segment_a]
    mov    bl,byte ptr [di]
    and    bl,07fh
    cmp    byte ptr [bp-016h],bl
    jge raster_branch_0607
    mov    ds,word ptr cs:[raster_lookup_segment_b]
    mov    al,byte ptr [di]

raster_branch_0607:
    mov    byte ptr es:[di],al
    pop    ds
    ret

; [1013:060C] raster_pixel_0540 with priority. A pixel of the cover page is
; not remapped.
raster_pixel_060c:
    push   ds
    mov    word ptr [bp-028h],cx
    mov    ds,word ptr cs:[raster_lookup_segment_a]
    mov    bl,byte ptr [di]
    and    bl,07fh
    cmp    byte ptr [bp-016h],bl
    jge raster_branch_0628
    mov    ds,word ptr cs:[raster_lookup_segment_b]
    mov    al,byte ptr [di]
    jmp short raster_branch_0631

raster_branch_0628:
    lds    bx,Dword ptr [bp-024h]
    mov    cx,word ptr [bp-026h]

raster_branch_062e:
    xlat
    loop raster_branch_062e

raster_branch_0631:
    mov    byte ptr es:[di],al
    mov    cx,word ptr [bp-028h]
    pop    ds
    ret

; [1013:0639] raster_pixel_0555 with priority.
;
; DEFECT: for a pixel that is covered BX goes to the fraction although it was
; not loaded from there; its low byte is the number from the priority page.
raster_pixel_0639:
    push   ds
    mov    ds,word ptr cs:[raster_lookup_segment_a]
    mov    bl,byte ptr [di]
    and    bl,07fh
    cmp    byte ptr [bp-016h],bl
    jge raster_branch_0652
    mov    ds,word ptr cs:[raster_lookup_segment_b]
    mov    al,byte ptr [di]
    jmp short raster_branch_066f

raster_branch_0652:
    mov    bx,word ptr cs:[raster_dither_fraction]
    add    bx,word ptr cs:[raster_dither_step]
    or     bh,bh
    je raster_branch_066f
    xor    bh,bh
    add    di,word ptr cs:[raster_neighbor_stride]
    mov    al,byte ptr es:[di]
    sub    di,word ptr cs:[raster_neighbor_stride]

raster_branch_066f:
    mov    word ptr cs:[raster_dither_fraction],bx
    mov    byte ptr es:[di],al
    pop    ds
    ret

; [1013:0679] raster_pixel_0584 with priority.
raster_pixel_0679:
    push   ds
    mov    word ptr [bp-028h],cx
    mov    ds,word ptr cs:[raster_lookup_segment_a]
    mov    bl,byte ptr [di]
    and    bl,07fh
    cmp    byte ptr [bp-016h],bl
    jge raster_branch_0695
    mov    ds,word ptr cs:[raster_lookup_segment_b]
    mov    al,byte ptr [di]
    jmp short raster_branch_06a1

raster_branch_0695:
    lds    bx,Dword ptr [bp-024h]
    mov    cx,word ptr [bp-026h]
    mov    al,byte ptr es:[di]

raster_branch_069e:
    xlat
    loop raster_branch_069e

raster_branch_06a1:
    mov    byte ptr es:[di],al
    mov    cx,word ptr [bp-028h]
    pop    ds
    ret

; [1013:06A9] raster_pixel_059c with priority. A pixel of the cover page does
; not go through the palette.
raster_pixel_06a9:
    push   ds
    mov    ds,word ptr cs:[raster_lookup_segment_a]
    mov    bl,byte ptr [di]
    and    bl,07fh
    cmp    byte ptr [bp-016h],bl
    jge raster_branch_06c2
    mov    ds,word ptr cs:[raster_lookup_segment_b]
    mov    al,byte ptr [di]
    jmp short raster_branch_06c6

raster_branch_06c2:
    lds    bx,Dword ptr [bp-03ch]
    xlat

raster_branch_06c6:
    mov    byte ptr es:[di],al
    pop    ds
    ret

; [1013:06CB] raster_pixel_05a6 with priority.
;
; DEFECT: for a pixel that is covered BX goes to the fraction although it was
; not loaded from there, as in raster_pixel_0639.
raster_pixel_06cb:
    push   ds
    mov    ds,word ptr cs:[raster_lookup_segment_a]
    mov    bl,byte ptr [di]
    and    bl,07fh
    cmp    byte ptr [bp-016h],bl
    jge raster_branch_06ec
    mov    ds,word ptr cs:[raster_lookup_segment_b]
    mov    al,byte ptr [di]
    mov    word ptr cs:[raster_dither_fraction],bx
    mov    byte ptr es:[di],al
    pop    ds
    ret

raster_branch_06ec:
    mov    bx,word ptr cs:[raster_dither_fraction]
    add    bx,word ptr cs:[raster_dither_step]
    or     bh,bh
    je raster_branch_0713
    xor    bh,bh
    add    di,word ptr cs:[raster_neighbor_stride]
    mov    al,byte ptr es:[di]
    sub    di,word ptr cs:[raster_neighbor_stride]
    mov    word ptr cs:[raster_dither_fraction],bx
    mov    byte ptr es:[di],al
    pop    ds
    ret

raster_branch_0713:
    mov    word ptr cs:[raster_dither_fraction],bx
    lds    bx,Dword ptr [bp-03ch]
    xlat
    mov    byte ptr es:[di],al
    pop    ds
    ret

; [1013:0721] raster_pixel_05db with priority.
raster_pixel_0721:
    push   ds
    mov    ds,word ptr cs:[raster_lookup_segment_a]
    mov    bl,byte ptr [di]
    and    bl,07fh
    cmp    byte ptr [bp-016h],bl
    jge raster_branch_073a
    mov    ds,word ptr cs:[raster_lookup_segment_b]
    mov    al,byte ptr [di]
    jmp short raster_branch_0749

raster_branch_073a:
    push   cx
    lds    bx,Dword ptr [bp-03ch]
    xlat
    lds    bx,Dword ptr [bp-024h]
    mov    cx,word ptr [bp-026h]

raster_branch_0745:
    xlat
    loop raster_branch_0745
    pop    cx

raster_branch_0749:
    mov    byte ptr es:[di],al
    pop    ds
    ret

; The row routines for a scaled sprite. DX is 256 times the screen pixels that
; the source pixels read so far make and that are not painted yet: DH is whole
; pixels, DL the fraction. [bp-1ah] counts the source pixels that are left in
; the row.
;
; [1013:074E] Pass over CX source pixels, or over the rest of the row if CX is
; FFFFh. DI moves only by what a clear run goes on behind them, in screen
; pixels. Returns CX = 0, or minus those screen pixels, and in DX what the row
; starts with.
;
; DEFECT: when a clear run that begins outside the window reaches all the way
; across it and the source row is not at its end, setup_raster_draw does not
; come back with FFFFh, and the next source row may start at a wrong place.
raster_row_074e:
    cmp    cx,0ffffh
    jne raster_branch_075a
    mov    cx,word ptr [bp-01ah]
    or     cx,cx
    je raster_branch_0799

raster_branch_075a:
    sub    word ptr [bp-01ah],cx
    push   es
    mov    bx,ds
    mov    es,bx
    xchg si,di

raster_branch_0764:
    xor    ax,ax
    repne scasb
    je raster_branch_076f
    mov    dx,word ptr [bp-040h]
    jmp short raster_branch_0794

raster_branch_076f:
    mov    al,byte ptr es:[di]
    inc    di
    inc    cx
    sub    cx,ax
    jg raster_branch_0764

    ; The run goes on behind the CX pixels: -CX source pixels. DX:AX = those
    ; on the screen with the start fraction, times 256.
    add    word ptr [bp-01ah],cx
    mov    ax,cx
    neg    ax
    mul    word ptr [bp-02eh]
    add    ax,word ptr [bp-040h]
    adc    dx,00h

    ; AX = the whole screen pixels, DL = the fraction. SI and DI are still
    ; exchanged, so SI is the place on the screen.
    xchg dl,al
    xchg al,ah
    add    si,ax
    xor    dh,dh
    mov    cx,ax
    neg    cx

raster_branch_0794:
    mov    ds,bx
    xchg si,di
    pop    es

raster_branch_0799:
    ret

; [1013:079A] Paint CX screen pixels to the right, reading source pixels as
; they are needed. Returns CX = FFFFh, so that the skip routine passes over
; the rest of the source row.
raster_row_079a:
    xor    ah,ah

raster_branch_079c:
    ; Paint the current colour while whole pixels are due, else read the next
    ; source pixel.
    or     dh,dh
    jne raster_branch_07ad
    lodsb
    dec    word ptr [bp-01ah]
    or     al,al
    je raster_branch_07b9
    add    dx,word ptr [bp-02eh]
    jmp short raster_branch_079c

raster_branch_07ad:
    push   ax
    call   word ptr [bp-02h]
    pop    ax
    inc    di
    dec    dh
    loop raster_branch_079c
    jmp short raster_branch_07dc

raster_branch_07b9:
    ; A clear run of AX source pixels: move DI by its width on the screen. The
    ; 0 was counted in [bp-1ah] and is given back.
    xor    ah,ah
    lodsb
    inc    word ptr [bp-01ah]
    sub    word ptr [bp-01ah],ax
    mov    bx,dx
    mul    word ptr [bp-02eh]
    add    ax,bx
    adc    dx,00h
    xchg dl,al
    xchg al,ah
    add    di,ax
    sub    cx,ax
    xor    ax,ax
    xor    dh,dh
    or     cx,cx
    jg raster_branch_079c

raster_branch_07dc:
    mov    cx,0ffffh
    ret

; [1013:07E0] raster_row_074e for a mirrored sprite: DI moves to the left.
raster_row_07e0:
    cmp    cx,0ffffh
    jne raster_branch_07ec
    mov    cx,word ptr [bp-01ah]
    or     cx,cx
    je raster_branch_082b

raster_branch_07ec:
    sub    word ptr [bp-01ah],cx
    push   es
    mov    bx,ds
    mov    es,bx
    xchg si,di

raster_branch_07f6:
    xor    ax,ax
    repne scasb
    je raster_branch_0801
    mov    dx,word ptr [bp-040h]
    jmp short raster_branch_0826

raster_branch_0801:
    mov    al,byte ptr es:[di]
    inc    di
    inc    cx
    sub    cx,ax
    jg raster_branch_07f6
    add    word ptr [bp-01ah],cx
    mov    ax,cx
    neg    ax
    mul    word ptr [bp-02eh]
    add    ax,word ptr [bp-040h]
    adc    dx,00h
    xchg dl,al
    xchg al,ah
    sub    si,ax
    xor    dh,dh
    mov    cx,ax
    neg    cx

raster_branch_0826:
    mov    ds,bx
    xchg si,di
    pop    es

raster_branch_082b:
    ret

; [1013:082C] raster_row_079a for a mirrored sprite: it paints to the left.
raster_row_082c:
    xor    ah,ah

raster_branch_082e:
    or     dh,dh
    jne raster_branch_083f
    lodsb
    dec    word ptr [bp-01ah]
    or     al,al
    je raster_branch_084b
    add    dx,word ptr [bp-02eh]
    jmp short raster_branch_082e

raster_branch_083f:
    push   ax
    call   word ptr [bp-02h]
    pop    ax
    dec    di
    dec    dh
    loop raster_branch_082e
    jmp short raster_branch_086e

raster_branch_084b:
    xor    ah,ah
    lodsb
    inc    word ptr [bp-01ah]
    sub    word ptr [bp-01ah],ax
    mov    bx,dx
    mul    word ptr [bp-02eh]
    add    ax,bx
    adc    dx,00h
    xchg dl,al
    xchg al,ah
    sub    di,ax
    sub    cx,ax
    xor    ax,ax
    xor    dh,dh
    or     cx,cx
    jg raster_branch_082e

raster_branch_086e:
    mov    cx,0ffffh
    ret

; [1013:0872] Set the work area packed sprites are unpacked to.
;   void far setup_sprite_scratch_set(unsigned char far *buffer,
;       unsigned capacity);
; It must hold the largest sprite: setup_raster_draw does not test the
; capacity; setup_sprite_encode does. Nothing in the program calls it.
_setup_sprite_scratch_set:
    push   bp
    mov    bp,sp
    push   ax
    mov    ax,word ptr [bp+0ah]
    mov    word ptr ds:[_setup_sprite_scratch_capacity],ax
    mov    ax,word ptr [bp+06h]
    mov    word ptr ds:[_setup_sprite_scratch],ax
    mov    ax,word ptr [bp+08h]
    mov    word ptr ds:[_setup_sprite_scratch_segment],ax
    pop    ax
    pop    bp
    retf
RASTER_TEXT ends
end
