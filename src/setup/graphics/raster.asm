; raster unit at1013:0002..088B.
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

raster_row_dispatch:
    dw offset raster_row_04ce
    dw offset raster_row_0503
    dw offset raster_row_04ce
    dw offset raster_row_0503
    dw offset raster_row_074e
    dw offset raster_row_07e0
    dw offset raster_row_074e
    dw offset raster_row_07e0

raster_state_0012:
    dw offset raster_row_04ee
    dw offset raster_row_0525
    dw offset raster_row_04ee
    dw offset raster_row_0525
    dw offset raster_row_079a
    dw offset raster_row_082c
    dw offset raster_row_079a
    dw offset raster_row_082c

raster_pixel_dispatch:
    dw offset raster_pixel_053c
    dw offset raster_pixel_0540
    dw offset raster_pixel_0555
    dw offset raster_pixel_0584
    dw offset raster_pixel_059c
    dw offset raster_pixel_05db
    dw offset raster_pixel_05a6
    dw offset raster_pixel_0584
    dw offset raster_pixel_05f0
    dw offset raster_pixel_060c
    dw offset raster_pixel_0639
    dw offset raster_pixel_0679
    dw offset raster_pixel_06a9
    dw offset raster_pixel_0721
    dw offset raster_pixel_06cb
    dw offset raster_pixel_0679

raster_direction_indices:
    dw 0,2,4,6,4,2,4,6,4

raster_neighbor_stride:
    db 005h,000h

raster_dither_step:
    rept 2
        db 0
    endm

raster_dither_fraction:
    rept 2
        db 0
    endm

raster_lookup_segment_a:
    rept 2
        db 0
    endm

raster_lookup_segment_b:
    rept 2
        db 0
    endm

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
    mov    cx,ax
    mov    ax,word ptr [bp+0ah]
    cmp    ax,cx
    jae raster_branch_0084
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

_setup_sprite_scaled_width:
    push   bp
    mov    bp,sp
    push   ds
    push   si
    push   dx
    mov    ax,word ptr [bp+0ah]
    lds    si,Dword ptr [bp+06h]
    mul    word ptr [si+03h]
    mov    al,ah
    mov    ah,dl
    pop    dx
    pop    si
    pop    ds
    pop    bp
    retf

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
    mov    word ptr [bp-03eh],ds
    test   byte ptr es:[di],01h
    je raster_branch_014e
    or     word ptr [bp+012h],0400h

raster_branch_014e:
    mov    di,02h
    test   word ptr [bp+012h],02000h
    je raster_branch_0164
    les    ax,Dword ptr [bp+di+012h]
    mov    word ptr [bp-03ch],ax
    mov    word ptr [bp-03ah],es
    add    di,04h

raster_branch_0164:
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
    inc    word ptr cs:[raster_direction_indices]
    inc    word ptr cs:[raster_direction_indices]
    and    word ptr cs:[raster_direction_indices],0fh
    mov    bx,044h
    add    bx,word ptr cs:[raster_direction_indices]
    mov    ax,word ptr cs:[bx]
    mov    word ptr cs:[raster_neighbor_stride],ax
    mov    word ptr cs:[raster_dither_fraction],00h
    mov    word ptr cs:[raster_dither_step],0100h

raster_branch_01ba:
    test   word ptr [bp+012h],01000h
    je raster_branch_01cb
    mov    ax,word ptr [bp+di+012h]
    mov    word ptr cs:[raster_dither_step],ax
    add    di,02h

raster_branch_01cb:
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
    mov    word ptr [bp-030h],0100h

raster_branch_01f5:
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
    add    si,03h
    lodsw
    mov    bx,ax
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
    test   word ptr [bp-0eh],02h
    jne raster_branch_0310
    push   es
    push   di
    push   bx
    mov    bx,ds
    mov    ds,word ptr [bp-03eh]
    les    di,Dword ptr ds:[_setup_sprite_scratch]
    push   es
    push   di
    push   bx
    push   si
nosmart
    call far ptr _setup_resource_decode4
smart
    add    sp,0ah
    lds    si,Dword ptr ds:[_setup_sprite_scratch]
    pop    di
    pop    es

raster_branch_0310:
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
    mov    ax,word ptr [bp-030h]
    add    word ptr [bp-032h],ax
    test   word ptr [bp-032h],0ff00h
    je raster_branch_0337
    xor    ax,ax
    xchg   byte ptr [bp-031h],al
    sub    word ptr [bp-028h],ax
    jg raster_branch_0337
    jns raster_branch_0374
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
    mov    ax,word ptr [bp-08h]
    mov    word ptr [bp+0eh],ax

raster_branch_03b2:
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
    mov    word ptr [bp-01eh],00h
    xor    dx,dx
    mov    ax,word ptr [bp-01ch]
    xchg dl,ah
    xchg ah,al
    div    word ptr [bp-02eh]
    mov    word ptr [bp-01ch],ax
    mov    word ptr [bp-040h],dx

raster_branch_045c:
    test   word ptr [bp-032h],0ff00h
    je raster_branch_0465
    jmp short raster_branch_0482

raster_branch_0465:
    xor    dx,dx
    mov    ax,word ptr [bp-030h]
    add    word ptr [bp-032h],ax
    test   word ptr [bp-032h],0ff00h
    jne raster_branch_047c
    mov    cx,word ptr [bp-018h]
    call   word ptr [bp-04h]
    jmp short raster_branch_0465

raster_branch_047c:
    mov    word ptr [bp-036h],si
    mov    word ptr [bp-034h],ds

raster_branch_0482:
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

raster_row_04ce:
    push   es
    mov    bx,ds
    mov    es,bx
    xchg si,di

raster_branch_04d5:
    xor    ax,ax
    repne scasb
    je raster_branch_04dd
    jcxz raster_branch_04e6

raster_branch_04dd:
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

raster_pixel_053c:
    mov    byte ptr es:[di],al
    ret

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

raster_pixel_059c:
    push   ds
    lds    bx,Dword ptr [bp-03ch]
    xlat
    mov    byte ptr es:[di],al
    pop    ds
    ret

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
    add    word ptr [bp-01ah],cx
    mov    ax,cx
    neg    ax
    mul    word ptr [bp-02eh]
    add    ax,word ptr [bp-040h]
    adc    dx,00h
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

raster_row_079a:
    xor    ah,ah

raster_branch_079c:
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
