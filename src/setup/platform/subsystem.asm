; 0E62 scheduler, driver dispatch and VOC services. Original 8086 assembly.
; Owns CS:000A..18E8; CS:0000..000A belongs to the preceding window wrapper.
; Symbolic address operands have real OMF fixups; numeric values remain commands
; and scalar constants. Lxxxx instruction labels retain original address provenance.
; The OR BH,0 encodings contain overlapping IRET entrypoints used to restore flags.
SUBSYS_TEXT segment byte public 'CODE'
assume cs:SUBSYS_TEXT
; Compact probe: first emitted byte has declared placement 0E62:000A.
timer_count: ; CS:000A
    ; zero-initialized CS state/stack
    db 0,0
timer_irq_busy: ; CS:000C
    ; zero-initialized CS state/stack
    db 0,0
timer_callbacks: ; CS:000E
    ; zero-initialized CS state/stack
    db 0,0
timer_callback_segments: ; CS:0010
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
timer_chain_callback: ; CS:004E
    ; zero-initialized CS state/stack
    db 0,0
timer_chain_callback_segment: ; CS:0050
    ; zero-initialized CS state/stack
    db 0,0
timer_data_segments: ; CS:0052
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0
timer_states: ; CS:0074
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
timer_chain_state: ; CS:0094
    ; zero-initialized CS state/stack
    db 0,0
timer_accumulators: ; CS:0096
    ; zero-initialized CS state/stack
    db 0,0
timer_accumulators_high: ; CS:0098
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0
timer_periods: ; CS:00DA
    ; zero-initialized CS state/stack
    db 0,0
timer_periods_high: ; CS:00DC
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0
timer_tick_period: ; CS:011E
    ; zero-initialized CS state/stack
    db 0,0
timer_tick_period_high: ; CS:0120
    ; zero-initialized CS state/stack
    db 0,0
old_timer_offset: ; CS:0122
    ; zero-initialized CS state/stack
    db 0,0
old_timer_segment: ; CS:0124
    ; zero-initialized CS state/stack
    db 0,0
timer_current_slot: ; CS:0126
    ; zero-initialized CS state/stack
    db 0,0
timer_minimum_period: ; CS:0128
    ; zero-initialized CS state/stack
    db 0,0
timer_minimum_period_high: ; CS:012A
    ; zero-initialized CS state/stack
    db 0,0
pit_divisor: ; CS:012C
    ; zero-initialized CS state/stack
    db 0,0
driver_tables: ; CS:012E
    ; zero-initialized CS state/stack
    db 0,0
driver_table_segments: ; CS:0130
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0
driver_timers: ; CS:016E
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
driver_loaded: ; CS:018E
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0
S01B2:
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0
S01B8:
    ; zero-initialized CS state/stack
    db 0,0
stack_guard_low: ; CS:01BA
    db 054h,065h
stack_guard_high: ; CS:01BC
    db 073h,074h
irq_private_stack: ; CS:01BE
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
irq_saved_ss: ; CS:03BE
    ; zero-initialized CS state/stack
    db 0,0
irq_saved_sp: ; CS:03C0
    ; zero-initialized CS state/stack
    db 0,0
builtin_driver_tag: ; CS:03C2
    db 0D3h,000h
builtin_driver_table: ; CS:03C4
    db 064h,000h
S03C6:
    dw offset L143B
S03C8:
    db 065h,000h
S03CA:
    dw offset L14BD
S03CC:
    db 066h,000h
S03CE:
    dw offset L14C5
S03D0:
    db 068h,000h
S03D2:
    dw offset L0920
S03D4:
    db 07Bh,000h
S03D6:
    dw offset L16C8
S03D8:
    db 07Dh,000h
S03DA:
    dw offset L1893
S03DC:
    db 07Eh,000h
S03DE:
    dw offset L08E0
S03E0:
    db 07Ch,000h
S03E2:
    dw offset L18D8
S03E4:
    db 078h,000h
S03E6:
    dw offset L152A
S03E8:
    db 079h,000h
S03EA:
    dw offset L1652
S03EC:
    db 07Ah,000h
S03EE:
    dw offset L16B3
S03F0:
    db 085h,000h
S03F2:
    dw offset L176D
S03F4:
    db 086h,000h
S03F6:
    dw offset L1857
S03F8:
    db 0FFh,0FFh
builtin_descriptor: ; CS:03FA
    db 0D2h,000h,002h,000h
descriptor_voc_tag: ; CS:03FE
    db 056h,04Fh,043h,000h
descriptor_name_offset: ; CS:0402
    dw offset descriptor_name
descriptor_name_segment: ; CS:0404
    ; zero-initialized CS state/stack
    db 0,0
S0406:
    db 0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh,0FFh
S040E:
    ; zero-initialized CS state/stack
    db 0,0,0,0
descriptor_name: ; CS:0412
    ; zero-initialized CS state/stack
    db 0
descriptor_name_next: ; CS:0413
    ; zero-initialized CS state/stack
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
loaded_driver_entry: ; CS:0462
    ; zero-initialized CS state/stack
    db 0,0
loaded_driver_entry_segment: ; CS:0464
    ; zero-initialized CS state/stack
    db 0,0
S0466:
    ; zero-initialized CS state/stack
    db 0,0
S0468:
    ; zero-initialized CS state/stack
    db 0,0
S046A:
    ; zero-initialized CS state/stack
    db 0,0
loaded_driver_image: ; CS:046C
    ; zero-initialized CS state/stack
    db 0,0
S046E:
    ; zero-initialized CS state/stack
    db 0,0
loaded_driver_flags: ; CS:0470
    ; zero-initialized CS state/stack
    db 0,0
S0472:
    ; zero-initialized CS state/stack
    db 0,0
S0474:
    ; zero-initialized CS state/stack
    db 0,0
S0476:
    ; zero-initialized CS state/stack
    db 0,0
S0478:
    ; zero-initialized CS state/stack
    db 0,0
S047A:
    ; zero-initialized CS state/stack
    db 0,0
S047C:
    ; zero-initialized CS state/stack
    db 0,0
S047E:
    ; zero-initialized CS state/stack
    db 0,0
S0480:
    ; zero-initialized CS state/stack
    db 0,0
S0482:
    ; zero-initialized CS state/stack
    db 0,0
S0484:
    ; zero-initialized CS state/stack
    db 0,0
S0486:
    ; zero-initialized CS state/stack
    db 0,0
S0488:
    ; zero-initialized CS state/stack
    db 0,0
S048A:
    ; zero-initialized CS state/stack
    db 0,0,0,0
S048E:
    ; zero-initialized CS state/stack
    db 0,0,0,0
S0492:
    ; zero-initialized CS state/stack
    db 0,0,0,0
S0496:
    ; zero-initialized CS state/stack
    db 0,0,0,0
S049A:
    ; zero-initialized CS state/stack
    db 0,0,0,0
S049E:
    ; zero-initialized CS state/stack
    db 0,0
S04A0:
    ; zero-initialized CS state/stack
    db 0,0
S04A2:
    ; zero-initialized CS state/stack
    db 0,0
S04A4:
    ; zero-initialized CS state/stack
    db 0,0
S04A6:
    ; zero-initialized CS state/stack
    db 0,0
voc_current_block: ; CS:04A8
    ; zero-initialized CS state/stack
    db 0,0
voc_current_block_segment: ; CS:04AA
    ; zero-initialized CS state/stack
    db 0,0
S04AC:
    ; zero-initialized CS state/stack
    db 0,0
S04AE:
    ; zero-initialized CS state/stack
    db 0,0
S04B0:
    ; zero-initialized CS state/stack
    db 0,0
S04B2:
    ; zero-initialized CS state/stack
    db 0,0
S04B4:
    ; zero-initialized CS state/stack
    db 0,0
S04B6:
    ; zero-initialized CS state/stack
    db 0,0
S04B8:
    ; zero-initialized CS state/stack
    db 0,0,0,0
S04BC:
    db 0,0
builtin_timer: ; CS:04BE
    ; zero-initialized CS state/stack
    db 0,0
builtin_timer_installed: ; CS:04C0
    ; zero-initialized CS state/stack
    db 0,0
public _setup_subsystem_04c2
public _setup_subsystem_04fe
public _setup_subsystem_05ec
public _setup_subsystem_062f
public _setup_subsystem_067d
public _setup_subsystem_06af
public _setup_subsystem_06d8
public _setup_subsystem_0701
public _setup_subsystem_074c
public _setup_subsystem_07e0
public _setup_subsystem_082d
public _setup_subsystem_0874
public _setup_subsystem_088e
public _setup_subsystem_08a2
public _setup_subsystem_08e0
public _setup_subsystem_0920
public _setup_subsystem_0955
public _setup_subsystem_0988
public _setup_subsystem_0a0b
public _setup_subsystem_0a5f
public _setup_subsystem_0a87
public _setup_subsystem_0b4f
public _setup_subsystem_0b95
public _setup_subsystem_0c11
public _setup_subsystem_0c37
public _setup_subsystem_0d18
public _setup_subsystem_0d5f
public _setup_subsystem_0d65
public _setup_subsystem_0e18
public _setup_subsystem_0e1e
public _setup_subsystem_0e24
public _setup_subsystem_0e2a
public _setup_subsystem_0e30
public _setup_subsystem_0e36
public _setup_subsystem_0e3c
public _setup_subsystem_0e42
public _setup_subsystem_0e48
public _setup_subsystem_0e4e
public _setup_subsystem_0e54
public _setup_subsystem_0e5a
public _setup_subsystem_0e60
public _setup_subsystem_0e66
public _setup_subsystem_0e6c
public _setup_subsystem_0e72
public _setup_subsystem_0e78
public _setup_subsystem_0e7e
public _setup_subsystem_0e84
public _setup_subsystem_0e8a
public _setup_subsystem_0e90
public _setup_subsystem_0e96
public _setup_subsystem_0e9c
public _setup_subsystem_0ea2
public _setup_subsystem_0ea8
public _setup_subsystem_0eae
public _setup_subsystem_0eb4
public _setup_subsystem_0eba
public _setup_subsystem_0ec0
public _setup_subsystem_0ec6
public _setup_subsystem_0ecc
public _setup_subsystem_0ed2
public _setup_subsystem_0ed8
public _setup_subsystem_0ede
public _setup_subsystem_0ee4
public _setup_subsystem_0eea
public _setup_subsystem_0ef0
public _setup_subsystem_0ef6
public _setup_subsystem_0efc
public _setup_subsystem_0f02
public _setup_subsystem_0f08
public _setup_subsystem_0f0e
public _setup_subsystem_0f14
public _setup_subsystem_0f1a
public _setup_subsystem_0f20
public _setup_subsystem_0f26
public _setup_subsystem_0f2c
public _setup_subsystem_0f32
public _setup_subsystem_0f38
public _setup_subsystem_0fbe
public _setup_subsystem_0fcd
public _setup_subsystem_0fe4
public _setup_subsystem_101e
public _setup_subsystem_10d1
public _setup_subsystem_11a6
public _setup_subsystem_11fb
public _setup_subsystem_1225
public _setup_subsystem_1392
public _setup_subsystem_13b9
public _setup_subsystem_143b
public _setup_subsystem_14bd
public _setup_subsystem_14c5
public _setup_subsystem_152a
public _setup_subsystem_1652
public _setup_subsystem_16b3
public _setup_subsystem_16c8
public _setup_subsystem_176d
public _setup_subsystem_1857
public _setup_subsystem_1893
public _setup_subsystem_18d8
; Near lookup: AX command, BX unsigned driver index; DX:AX handler or zero.
; Command equality is checked before the FFFF sentinel test.
L04C2:
_setup_subsystem_04c2 label byte
    push es
L04C3:
    cmp bx,010h
L04C6:
    jae L04EE
L04C8:
    shl bx,1
L04CA:
    shl bx,1
L04CC:
    les bx,Dword ptr cs:[bx+driver_tables]
L04D1:
    mov cx,es
L04D3:
    or cx,bx
L04D5:
    je L04EE
L04D7:
    mov cx,word ptr es:[bx]
L04DA:
    cmp cx,ax
L04DC:
    je L04F6
L04DE:
    add bx,04h
L04E1:
    cmp cx,0FFFFh
L04E4:
    jne L04D7
L04E6:
    mov ax,00h
L04E9:
    mov dx,00h
L04EC:
    pop es
L04ED:
    ret
L04EE:
    mov ax,00h
L04F1:
    mov dx,00h
L04F4:
    pop es
L04F5:
    ret
L04F6:
    mov ax,word ptr es:[bx+02h]
L04FA:
    mov dx,es
L04FC:
    pop es
L04FD:
    ret
; Far tail dispatch: keeps the caller return frame and stack arguments intact.
L04FE:
_setup_subsystem_04fe label byte
    mov bx,sp
L0500:
    mov bx,word ptr ss:[bx+04h]
L0504:
    call near ptr L04C2
L0507:
    cmp ax,00h
L050A:
    jne L0511
L050C:
    cmp dx,00h
L050F:
    je L0514
L0511:
    push dx
L0512:
    push ax
L0513:
    retf
L0514:
    retf
public _setup_subsystem_0515
; INT 8 handler: reentrancy guard, private stack, seventeen callback slots.
; Each active counter subtracts its period at most once per interrupt.
L0515:
_setup_subsystem_0515 label byte
    cmp word ptr cs:timer_irq_busy,00h
L051B:
    je L0520
L051D:
    jmp near ptr L05CF
L0520:
    mov word ptr cs:timer_irq_busy,01h
L0527:
    cld
L0528:
    push ax
L0529:
    push bx
L052A:
    push cx
L052B:
    push dx
L052C:
    push si
L052D:
    push di
L052E:
    push bp
L052F:
    push es
L0530:
    push ds
L0531:
    mov word ptr cs:irq_saved_ss,ss
L0536:
    mov word ptr cs:irq_saved_sp,sp
L053B:
    mov ax,cs
L053D:
    mov ss,ax
L053F:
    mov sp,offset irq_saved_ss
L0542:
    mov word ptr cs:timer_current_slot,00h
L0549:
    mov si,word ptr cs:timer_current_slot
L054E:
    shl si,1
L0550:
    cmp word ptr cs:[si+timer_states],02h
L0556:
    jne L05A8
L0558:
    mov ds,word ptr cs:[si+timer_data_segments]
L055D:
    shl si,1
L055F:
    mov ax,word ptr cs:[si+timer_accumulators]
L0564:
    mov dx,word ptr cs:[si+timer_accumulators_high]
L0569:
    add ax,word ptr cs:timer_tick_period
L056E:
    adc dx,word ptr cs:timer_tick_period_high
L0573:
    cmp dx,word ptr cs:[si+timer_periods_high]
L0578:
    jb L0583
L057A:
    ja L058F
L057C:
    cmp ax,word ptr cs:[si+timer_periods]
L0581:
    jae L058F
L0583:
    mov word ptr cs:[si+timer_accumulators],ax
L0588:
    mov word ptr cs:[si+timer_accumulators_high],dx
L058D:
    jmp short L05A8
L058F:
    sub ax,word ptr cs:[si+timer_periods]
L0594:
    sbb dx,word ptr cs:[si+timer_periods_high]
L0599:
    mov word ptr cs:[si+timer_accumulators],ax
L059E:
    mov word ptr cs:[si+timer_accumulators_high],dx
L05A3:
    call Dword ptr cs:[si+timer_callbacks]
L05A8:
    inc word ptr cs:timer_current_slot
L05AD:
    cmp word ptr cs:timer_current_slot,010h
L05B3:
    jbe L0549
L05B5:
    mov ss,word ptr cs:irq_saved_ss
L05BA:
    mov sp,word ptr cs:irq_saved_sp
L05BF:
    pop ds
L05C0:
    pop es
L05C1:
    pop bp
L05C2:
    pop di
L05C3:
    pop si
L05C4:
    pop dx
L05C5:
    pop cx
L05C6:
    pop bx
L05C7:
    pop ax
L05C8:
    mov word ptr cs:timer_irq_busy,00h
L05CF:
    push ax
L05D0:
    mov al,020h
L05D2:
    out 020h,al
L05D4:
    pop ax
L05D5:
    cmp word ptr cs:stack_guard_low,06554h
L05DC:
    jne L05E8
L05DE:
    cmp word ptr cs:stack_guard_high,07473h
L05E5:
    jne L05E8
L05E7:
    iret
L05E8:
    sti
L05E9:
    int 3
L05EA:
    jmp short L05E8
; Initialize all seventeen timer states, periods, and accumulators.
L05EC:
_setup_subsystem_05ec label byte
    push ds
L05ED:
    push si
L05EE:
    push di
L05EF:
    pushf
L05F0:
    cli
L05F1:
    cld
L05F2:
    mov word ptr cs:timer_tick_period,0FFFFh
L05F9:
    mov word ptr cs:timer_tick_period_high,0FFFFh
L0600:
    push cs
L0601:
    pop es
L0602:
    mov di,offset timer_states
L0605:
    mov cx,011h
L0608:
    mov ax,00h
L060B:
    rep stosw
L060D:
    mov di,offset timer_accumulators
L0610:
    mov cx,022h
L0613:
    rep stosw
L0615:
    mov di,offset timer_periods
L0618:
    mov cx,022h
L061B:
    rep stosw
L061D:
    or bh,00h
L061E equ L061D+1 ; overlapping IRET encoding inside OR BH,0
L0620:
    push cs
L0621:
    call near ptr L061E
L0624:
    pop di
L0625:
    pop si
L0626:
    pop ds
L0627:
    ret
public _setup_subsystem_0628
L0628:
_setup_subsystem_0628 label byte
    pushf
L0629:
    call Dword ptr cs:old_timer_offset
L062E:
    ret
; Save the previous INT 8 vector; register its chain callback; install our IRQ.
L062F:
_setup_subsystem_062f label byte
    push ds
L0630:
    push si
L0631:
    push di
L0632:
    push es
L0633:
    pushf
L0634:
    cli
L0635:
    mov ax,00h
L0638:
    mov es,ax
L063A:
    mov bx,word ptr es:020h
L063F:
    mov es,word ptr es:022h
L0644:
    mov word ptr cs:old_timer_offset,bx
L0649:
    mov word ptr cs:old_timer_segment,es
L064E:
    mov bx,offset L0628
L0651:
    mov word ptr cs:timer_chain_callback,bx
L0656:
    mov word ptr cs:timer_chain_callback_segment,cs
L065B:
    mov ax,cs
L065D:
    mov ds,ax
L065F:
    mov dx,offset L0515
L0662:
    mov ax,00h
L0665:
    mov es,ax
L0667:
    mov word ptr es:020h,dx
L066C:
    mov word ptr es:022h,ds
L0671:
    or bh,00h
L0672 equ L0671+1 ; overlapping IRET encoding inside OR BH,0
L0674:
    push cs
L0675:
    call near ptr L0672
L0678:
    pop es
L0679:
    pop di
L067A:
    pop si
L067B:
    pop ds
L067C:
    ret
; Restore the original INT 8 vector.
L067D:
_setup_subsystem_067d label byte
    push ds
L067E:
    push si
L067F:
    push di
L0680:
    push es
L0681:
    pushf
L0682:
    cli
L0683:
    mov word ptr cs:timer_current_slot,0FFFFh
L068A:
    mov dx,word ptr cs:old_timer_offset
L068F:
    mov ds,word ptr cs:old_timer_segment
L0694:
    mov ax,00h
L0697:
    mov es,ax
L0699:
    mov word ptr es:020h,dx
L069E:
    mov word ptr es:022h,ds
L06A3:
    or bh,00h
L06A4 equ L06A3+1 ; overlapping IRET encoding inside OR BH,0
L06A6:
    push cs
L06A7:
    call near ptr L06A4
L06AA:
    pop es
L06AB:
    pop di
L06AC:
    pop si
L06AD:
    pop ds
L06AE:
    ret
; Program PIT channel 0, retaining the unsigned divisor and caller flags.
L06AF:
_setup_subsystem_06af label byte
    push bp
L06B0:
    mov bp,sp
L06B2:
    push ds
L06B3:
    push si
L06B4:
    push di
L06B5:
    pushf
L06B6:
    cli
L06B7:
    mov al,036h
L06B9:
    out 043h,al
L06BB:
    mov ax,word ptr [bp+04h]
L06BE:
    mov word ptr cs:pit_divisor,ax
L06C2:
    jmp short L06C4
L06C4:
    out 040h,al
L06C6:
    mov al,ah
L06C8:
    jmp short L06CA
L06CA:
    out 040h,al
L06CC:
    or bh,00h
L06CD equ L06CC+1 ; overlapping IRET encoding inside OR BH,0
L06CF:
    push cs
L06D0:
    call near ptr L06CD
L06D3:
    pop di
L06D4:
    pop si
L06D5:
    pop ds
L06D6:
    pop bp
L06D7:
    ret
; Convert an interval below D68Dh to a PIT divisor; otherwise program zero.
L06D8:
_setup_subsystem_06d8 label byte
    push bp
L06D9:
    mov bp,sp
L06DB:
    push ds
L06DC:
    push si
L06DD:
    push di
L06DE:
    mov ax,00h
L06E1:
    cmp word ptr [bp+04h],0D68Dh
L06E6:
    jae L06F5
L06E8:
    mov ax,word ptr [bp+04h]
L06EB:
    mov bx,020BCh
L06EE:
    mov cx,02710h
L06F1:
    mul cx
L06F3:
    div bx
L06F5:
    push ax
L06F6:
    call near ptr L06AF
L06F9:
    add sp,02h
L06FC:
    pop di
L06FD:
    pop si
L06FE:
    pop ds
L06FF:
    pop bp
L0700:
    ret
; Unsigned 32-bit quotient; use hardware DIV only for a short numerator.
L0701:
_setup_subsystem_0701 label byte
    push bp
L0702:
    mov bp,sp
L0704:
    push ds
L0705:
    push si
L0706:
    push di
L0707:
    mov ax,word ptr [bp+04h]
L070A:
    mov dx,word ptr [bp+06h]
L070D:
    mov bx,word ptr [bp+08h]
L0710:
    mov cx,word ptr [bp+0Ah]
L0713:
    or cx,cx
L0715:
    jne L071F
L0717:
    or dx,dx
L0719:
    je L0743
L071B:
    or bx,bx
L071D:
    je L0743
L071F:
    mov bp,cx
L0721:
    mov cx,020h
L0724:
    xor di,di
L0726:
    xor si,si
L0728:
    shl ax,1
L072A:
    rcl dx,1
L072C:
    rcl si,1
L072E:
    rcl di,1
L0730:
    cmp di,bp
L0732:
    jb L073F
L0734:
    ja L073A
L0736:
    cmp si,bx
L0738:
    jb L073F
L073A:
    sub si,bx
L073C:
    sbb di,bp
L073E:
    inc ax
L073F:
    loop L0728
L0741:
    jmp short L0747
L0743:
    div bx
L0745:
    xor dx,dx
L0747:
    pop di
L0748:
    pop si
L0749:
    pop ds
L074A:
    pop bp
L074B:
    ret
; Find the minimum period over seventeen occupied slots; reset counters
; when that minimum changes and reprogram the PIT using its low word.
L074C:
_setup_subsystem_074c label byte
    push ds
L074D:
    push si
L074E:
    push di
L074F:
    pushf
L0750:
    cli
L0751:
    cld
L0752:
    mov word ptr cs:timer_minimum_period,0FFFFh
L0759:
    mov word ptr cs:timer_minimum_period_high,0FFFFh
L0760:
    mov si,00h
L0763:
    mov bx,si
L0765:
    shl bx,1
L0767:
    cmp word ptr cs:[bx+timer_states],00h
L076D:
    je L0794
L076F:
    shl bx,1
L0771:
    mov ax,word ptr cs:[bx+timer_periods]
L0776:
    mov dx,word ptr cs:[bx+timer_periods_high]
L077B:
    cmp dx,word ptr cs:timer_minimum_period_high
L0780:
    jb L078B
L0782:
    ja L0794
L0784:
    cmp ax,word ptr cs:timer_minimum_period
L0789:
    jae L0794
L078B:
    mov word ptr cs:timer_minimum_period,ax
L078F:
    mov word ptr cs:timer_minimum_period_high,dx
L0794:
    inc si
L0795:
    cmp si,010h
L0798:
    jbe L0763
L079A:
    mov ax,word ptr cs:timer_minimum_period
L079E:
    mov dx,word ptr cs:timer_minimum_period_high
L07A3:
    cmp ax,word ptr cs:timer_tick_period
L07A8:
    jne L07B1
L07AA:
    cmp dx,word ptr cs:timer_tick_period_high
L07AF:
    je L07D5
L07B1:
    mov word ptr cs:timer_current_slot,0FFFFh
L07B8:
    mov word ptr cs:timer_tick_period,ax
L07BC:
    mov word ptr cs:timer_tick_period_high,dx
L07C1:
    push ax
L07C2:
    call near ptr L06D8
L07C5:
    add sp,02h
L07C8:
    push cs
L07C9:
    pop es
L07CA:
    mov di,offset timer_accumulators
L07CD:
    mov cx,022h
L07D0:
    mov ax,00h
L07D3:
    rep stosw
L07D5:
    or bh,00h
L07D6 equ L07D5+1 ; overlapping IRET encoding inside OR BH,0
L07D8:
    push cs
L07D9:
    call near ptr L07D6
L07DC:
    pop di
L07DD:
    pop si
L07DE:
    pop ds
L07DF:
    ret
; Clear sixteen driver slots and initialize their timer handles to -1.
L07E0:
_setup_subsystem_07e0 label byte
    push ds
L07E1:
    push si
L07E2:
    push di
L07E3:
    push es
L07E4:
    pushf
L07E5:
    cli
L07E6:
    mov word ptr cs:timer_count,00h
L07ED:
    mov word ptr cs:timer_irq_busy,00h
L07F4:
    mov word ptr cs:S0468,00h
L07FB:
    cld
L07FC:
    mov ax,cs
L07FE:
    mov es,ax
L0800:
    mov di,offset driver_tables
L0803:
    mov cx,020h
L0806:
    mov ax,00h
L0809:
    rep stosw
L080B:
    mov di,offset driver_timers
L080E:
    mov cx,010h
L0811:
    mov ax,0FFFFh
L0814:
    rep stosw
L0816:
    mov di,offset driver_loaded
L0819:
    mov cx,010h
L081C:
    mov ax,00h
L081F:
    rep stosw
L0821:
    or bh,00h
L0822 equ L0821+1 ; overlapping IRET encoding inside OR BH,0
L0824:
    push cs
L0825:
    call near ptr L0822
L0828:
    pop es
L0829:
    pop di
L082A:
    pop si
L082B:
    pop ds
L082C:
    retf
; Release one timer, except -1; uninstall the IRQ when the count reaches zero.
L082D:
_setup_subsystem_082d label byte
    push bp
L082E:
    mov bp,sp
L0830:
    push ds
L0831:
    push si
L0832:
    push di
L0833:
    pushf
L0834:
    cli
L0835:
    mov bx,word ptr [bp+06h]
L0838:
    cmp bx,0FFFFh
L083B:
    je L0868
L083D:
    shl bx,1
L083F:
    cmp word ptr cs:[bx+timer_states],00h
L0845:
    je L0868
L0847:
    mov word ptr cs:[bx+timer_states],00h
L084E:
    dec word ptr cs:timer_count
L0853:
    jne L0868
L0855:
    push ax
L0856:
    push bp
L0857:
    mov bp,sp
L0859:
    mov word ptr [bp+02h],00h
L085E:
    pop bp
L085F:
    call near ptr L06AF
L0862:
    add sp,02h
L0865:
    call near ptr L067D
L0868:
    or bh,00h
L0869 equ L0868+1 ; overlapping IRET encoding inside OR BH,0
L086B:
    push cs
L086C:
    call near ptr L0869
L086F:
    pop di
L0870:
    pop si
L0871:
    pop ds
L0872:
    pop bp
L0873:
    retf
; INT 66h command 068Eh, with callback in DX:BX and DS equal to CS.
L0874:
_setup_subsystem_0874 label byte
    push bp
L0875:
    mov bp,sp
L0877:
    push ds
L0878:
    push si
L0879:
    push di
L087A:
    mov ax,cs
L087C:
    mov ds,ax
L087E:
    mov bx,word ptr [bp+06h]
L0881:
    mov dx,word ptr [bp+08h]
L0884:
    mov ax,068Eh
L0887:
    int 066h
L0889:
    pop di
L088A:
    pop si
L088B:
    pop ds
L088C:
    pop bp
L088D:
    retf
; Return the stored PIT divisor while preserving caller flags.
L088E:
_setup_subsystem_088e label byte
    push ds
L088F:
    push si
L0890:
    push di
L0891:
    pushf
L0892:
    cli
L0893:
    mov ax,word ptr cs:pit_divisor
L0897:
    or bh,00h
L0898 equ L0897+1 ; overlapping IRET encoding inside OR BH,0
L089A:
    push cs
L089B:
    call near ptr L0898
L089E:
    pop di
L089F:
    pop si
L08A0:
    pop ds
L08A1:
    retf
; Reinstall our timer only when backend flags/count permit it.
L08A2:
_setup_subsystem_08a2 label byte
    push ds
L08A3:
    push si
L08A4:
    push di
L08A5:
    test word ptr cs:loaded_driver_flags,08h
L08AC:
    je L08DC
L08AE:
    test word ptr cs:loaded_driver_flags,010h
L08B5:
    jne L08DC
L08B7:
    cmp word ptr cs:timer_count,00h
L08BD:
    je L08DC
L08BF:
    cmp word ptr cs:builtin_timer_installed,00h
L08C5:
    jne L08DC
L08C7:
    push cs
L08C8:
    call near ptr L088E
L08CB:
    push ax
L08CC:
    call near ptr L06AF
L08CF:
    add sp,02h
L08D2:
    call near ptr L062F
L08D5:
    mov word ptr cs:builtin_timer_installed,01h
L08DC:
    pop di
L08DD:
    pop si
L08DE:
    pop ds
L08DF:
    retf
; Stop playback, clear backend callback, issue command 068Fh, reset statuses.
L08E0:
_setup_subsystem_08e0 label byte
    push ds
L08E1:
    push si
L08E2:
    push di
L08E3:
    mov word ptr cs:S04A4,00h
L08EA:
    push ax
L08EB:
    push bp
L08EC:
    mov bp,sp
L08EE:
    mov word ptr [bp+02h],00h
L08F3:
    pop bp
L08F4:
    push ax
L08F5:
    push bp
L08F6:
    mov bp,sp
L08F8:
    mov word ptr [bp+02h],00h
L08FD:
    pop bp
L08FE:
    push cs
L08FF:
    call near ptr L0874
L0902:
    add sp,04h
L0905:
    mov ax,068Fh
L0908:
    int 066h
L090A:
    mov word ptr cs:S049E,03h
L0911:
    mov word ptr cs:S04A0,03h
L0918:
    push cs
L0919:
    call near ptr L08A2
L091C:
    pop di
L091D:
    pop si
L091E:
    pop ds
L091F:
    retf
L0920:
_setup_subsystem_0920 label byte
    push bp
L0921:
    mov bp,sp
L0923:
    push ds
L0924:
    push si
L0925:
    push di
L0926:
    push es
L0927:
    push cs
L0928:
    call near ptr L08E0
L092B:
    les di,Dword ptr cs:loaded_driver_image
L0930:
    mov word ptr cs:loaded_driver_entry_segment,es
L0935:
    add di,0103h
L0939:
    mov word ptr cs:loaded_driver_entry,di
L093E:
    call Dword ptr cs:loaded_driver_entry
L0943:
    push word ptr cs:builtin_timer
L0948:
    push cs
L0949:
    call near ptr L082D
L094C:
    add sp,02h
L094F:
    pop es
L0950:
    pop di
L0951:
    pop si
L0952:
    pop ds
L0953:
    pop bp
L0954:
    retf
L0955:
_setup_subsystem_0955 label byte
    mov bx,sp
L0957:
    mov bx,word ptr ss:[bx+04h]
L095B:
    cmp bx,010h
L095E:
    jae L0987
L0960:
    shl bx,1
L0962:
    mov dx,00h
L0965:
    xchg word ptr cs:[bx+driver_loaded],dx
L096A:
    cmp dx,00h
L096D:
    je L0987
L096F:
    mov dx,word ptr cs:[bx+driver_timers]
L0974:
    cmp dx,0FFFFh
L0977:
    je L0981
L0979:
    push dx
L097A:
    push cs
L097B:
    call near ptr L082D
L097E:
    add sp,02h
L0981:
    mov ax,068h
L0984:
    jmp near ptr L04FE
L0987:
    retf
L0988:
_setup_subsystem_0988 label byte
    push ds
L0989:
    push si
L098A:
    push di
L098B:
    pushf
L098C:
    cli
L098D:
    mov si,0Fh
L0990:
    push si
L0991:
    push cs
L0992:
    call near ptr L082D
L0995:
    add sp,02h
L0998:
    dec si
L0999:
    jge L0990
L099B:
    or bh,00h
L099C equ L099B+1 ; overlapping IRET encoding inside OR BH,0
L099E:
    push cs
L099F:
    call near ptr L099C
L09A2:
    pop di
L09A3:
    pop si
L09A4:
    pop ds
L09A5:
    retf
L09A6:
    push bp
L09A7:
    mov bp,sp
L09A9:
    push ds
L09AA:
    push si
L09AB:
    push di
L09AC:
    pushf
L09AD:
    cli
L09AE:
    mov word ptr cs:S01B2,00h
L09B5:
    mov si,word ptr cs:S01B2
L09BA:
    shl si,1
L09BC:
    mov dx,word ptr cs:[si+driver_timers]
L09C1:
    shl si,1
L09C3:
    mov ax,word ptr cs:[si+driver_tables]
L09C8:
    or ax,word ptr cs:[si+driver_table_segments]
L09CD:
    je L09EE
L09CF:
    cmp dx,0FFFFh
L09D2:
    je L09DC
L09D4:
    push dx
L09D5:
    push cs
L09D6:
    call near ptr L082D
L09D9:
    add sp,02h
L09DC:
    push word ptr [bp+08h]
L09DF:
    push word ptr [bp+06h]
L09E2:
    push word ptr cs:S01B2
L09E7:
    push cs
L09E8:
    call near ptr L0955
L09EB:
    add sp,06h
L09EE:
    inc word ptr cs:S01B2
L09F3:
    cmp word ptr cs:S01B2,010h
L09F9:
    jne L09B5
L09FB:
    push cs
L09FC:
    call near ptr L0988
L09FF:
    or bh,00h
L0A00 equ L09FF+1 ; overlapping IRET encoding inside OR BH,0
L0A02:
    push cs
L0A03:
    call near ptr L0A00
L0A06:
    pop di
L0A07:
    pop si
L0A08:
    pop ds
L0A09:
    pop bp
L0A0A:
    retf
; Replace one period while temporarily occupying its slot; restore old state.
L0A0B:
_setup_subsystem_0a0b label byte
    push bp
L0A0C:
    mov bp,sp
L0A0E:
    push ds
L0A0F:
    push si
L0A10:
    push di
L0A11:
    pushf
L0A12:
    cli
L0A13:
    mov bx,word ptr [bp+06h]
L0A16:
    shl bx,1
L0A18:
    mov ax,word ptr cs:[bx+timer_states]
L0A1D:
    push ax
L0A1E:
    mov word ptr cs:[bx+timer_states],01h
L0A25:
    shl bx,1
L0A27:
    mov ax,word ptr [bp+08h]
L0A2A:
    mov dx,word ptr [bp+0Ah]
L0A2D:
    mov word ptr cs:[bx+timer_periods],ax
L0A32:
    mov word ptr cs:[bx+timer_periods_high],dx
L0A37:
    mov word ptr cs:[bx+timer_accumulators],00h
L0A3E:
    mov word ptr cs:[bx+timer_accumulators_high],00h
L0A45:
    call near ptr L074C
L0A48:
    pop ax
L0A49:
    mov bx,word ptr [bp+06h]
L0A4C:
    shl bx,1
L0A4E:
    mov word ptr cs:[bx+timer_states],ax
L0A53:
    or bh,00h
L0A54 equ L0A53+1 ; overlapping IRET encoding inside OR BH,0
L0A56:
    push cs
L0A57:
    call near ptr L0A54
L0A5A:
    pop di
L0A5B:
    pop si
L0A5C:
    pop ds
L0A5D:
    pop bp
L0A5E:
    retf
; Start a timer only if its current state is 1.
L0A5F:
_setup_subsystem_0a5f label byte
    push bp
L0A60:
    mov bp,sp
L0A62:
    push ds
L0A63:
    push si
L0A64:
    push di
L0A65:
    pushf
L0A66:
    cli
L0A67:
    mov bx,word ptr [bp+06h]
L0A6A:
    shl bx,1
L0A6C:
    cmp word ptr cs:[bx+timer_states],01h
L0A72:
    jne L0A7B
L0A74:
    mov word ptr cs:[bx+timer_states],02h
L0A7B:
    or bh,00h
L0A7C equ L0A7B+1 ; overlapping IRET encoding inside OR BH,0
L0A7E:
    push cs
L0A7F:
    call near ptr L0A7C
L0A82:
    pop di
L0A83:
    pop si
L0A84:
    pop ds
L0A85:
    pop bp
L0A86:
    retf
; Find the first free of sixteen application timer slots; capture caller DS
; and far callback. On first registration initialize the chain slot too.
L0A87:
_setup_subsystem_0a87 label byte
    push bp
L0A88:
    mov bp,sp
L0A8A:
    push ds
L0A8B:
    push si
L0A8C:
    push di
L0A8D:
    pushf
L0A8E:
    cli
L0A8F:
    mov cx,ds
L0A91:
    mov bx,00h
L0A94:
    cmp word ptr cs:[bx+timer_states],00h
L0A9A:
    je L0AA9
L0A9C:
    add bx,02h
L0A9F:
    cmp bx,020h
L0AA2:
    jb L0A94
L0AA4:
    mov ax,0FFFFh
L0AA7:
    jmp short L0B25
L0AA9:
    mov ax,bx
L0AAB:
    shr ax,1
L0AAD:
    mov word ptr cs:[bx+timer_states],01h
L0AB4:
    mov word ptr cs:[bx+timer_data_segments],cx
L0AB9:
    shl bx,1
L0ABB:
    lds si,Dword ptr [bp+06h]
L0ABE:
    mov word ptr cs:[bx+timer_callbacks],si
L0AC3:
    mov word ptr cs:[bx+timer_callback_segments],ds
L0AC8:
    inc word ptr cs:timer_count
L0ACD:
    cmp word ptr cs:timer_count,01h
L0AD3:
    jne L0B25
L0AD5:
    push ax
L0AD6:
    call near ptr L05EC
L0AD9:
    mov word ptr cs:timer_chain_state,01h
L0AE0:
    call near ptr L062F
L0AE3:
    push ax
L0AE4:
    push bp
L0AE5:
    mov bp,sp
L0AE7:
    mov word ptr [bp+02h],00h
L0AEC:
    pop bp
L0AED:
    push ax
L0AEE:
    push bp
L0AEF:
    mov bp,sp
L0AF1:
    mov word ptr [bp+02h],0D68Dh
L0AF6:
    pop bp
L0AF7:
    push ax
L0AF8:
    push bp
L0AF9:
    mov bp,sp
L0AFB:
    mov word ptr [bp+02h],010h
L0B00:
    pop bp
L0B01:
    push cs
L0B02:
    call near ptr L0A0B
L0B05:
    add sp,06h
L0B08:
    push ax
L0B09:
    push bp
L0B0A:
    mov bp,sp
L0B0C:
    mov word ptr [bp+02h],010h
L0B11:
    pop bp
L0B12:
    push cs
L0B13:
    call near ptr L0A5F
L0B16:
    add sp,02h
L0B19:
    pop ax
L0B1A:
    mov bx,ax
L0B1C:
    shl bx,1
L0B1E:
    mov word ptr cs:[bx+timer_states],01h
L0B25:
    or bh,00h
L0B26 equ L0B25+1 ; overlapping IRET encoding inside OR BH,0
L0B28:
    push cs
L0B29:
    call near ptr L0B26
L0B2C:
    pop di
L0B2D:
    pop si
L0B2E:
    pop ds
L0B2F:
    pop bp
L0B30:
    retf
public _setup_subsystem_0b31
; Start all sixteen application slots, in descending index order.
L0B31:
_setup_subsystem_0b31 label byte
    push ds
L0B32:
    push si
L0B33:
    push di
L0B34:
    pushf
L0B35:
    cli
L0B36:
    mov si,0Fh
L0B39:
    push si
L0B3A:
    push cs
L0B3B:
    call near ptr L0A5F
L0B3E:
    add sp,02h
L0B41:
    dec si
L0B42:
    jge L0B39
L0B44:
    or bh,00h
L0B45 equ L0B44+1 ; overlapping IRET encoding inside OR BH,0
L0B47:
    push cs
L0B48:
    call near ptr L0B45
L0B4B:
    pop di
L0B4C:
    pop si
L0B4D:
    pop ds
L0B4E:
    retf
; Stop a timer only if its current state is 2.
L0B4F:
_setup_subsystem_0b4f label byte
    push bp
L0B50:
    mov bp,sp
L0B52:
    push ds
L0B53:
    push si
L0B54:
    push di
L0B55:
    pushf
L0B56:
    cli
L0B57:
    mov bx,word ptr [bp+06h]
L0B5A:
    shl bx,1
L0B5C:
    cmp word ptr cs:[bx+timer_states],02h
L0B62:
    jne L0B6B
L0B64:
    mov word ptr cs:[bx+timer_states],01h
L0B6B:
    or bh,00h
L0B6C equ L0B6B+1 ; overlapping IRET encoding inside OR BH,0
L0B6E:
    push cs
L0B6F:
    call near ptr L0B6C
L0B72:
    pop di
L0B73:
    pop si
L0B74:
    pop ds
L0B75:
    pop bp
L0B76:
    retf
public _setup_subsystem_0b77
; Stop all sixteen application slots, in descending index order.
L0B77:
_setup_subsystem_0b77 label byte
    push ds
L0B78:
    push si
L0B79:
    push di
L0B7A:
    pushf
L0B7B:
    cli
L0B7C:
    mov si,0Fh
L0B7F:
    push si
L0B80:
    push cs
L0B81:
    call near ptr L0B4F
L0B84:
    add sp,02h
L0B87:
    dec si
L0B88:
    jge L0B7F
L0B8A:
    or bh,00h
L0B8B equ L0B8A+1 ; overlapping IRET encoding inside OR BH,0
L0B8D:
    push cs
L0B8E:
    call near ptr L0B8B
L0B91:
    pop di
L0B92:
    pop si
L0B93:
    pop ds
L0B94:
    retf
; Set period to unsigned quotient 1000000/frequency.
L0B95:
_setup_subsystem_0b95 label byte
    push bp
L0B96:
    mov bp,sp
L0B98:
    push ds
L0B99:
    push si
L0B9A:
    push di
L0B9B:
    pushf
L0B9C:
    cli
L0B9D:
    push word ptr [bp+0Ah]
L0BA0:
    push word ptr [bp+08h]
L0BA3:
    push ax
L0BA4:
    push bp
L0BA5:
    mov bp,sp
L0BA7:
    mov word ptr [bp+02h],0Fh
L0BAC:
    pop bp
L0BAD:
    push ax
L0BAE:
    push bp
L0BAF:
    mov bp,sp
L0BB1:
    mov word ptr [bp+02h],04240h
L0BB6:
    pop bp
L0BB7:
    call near ptr L0701
L0BBA:
    add sp,08h
L0BBD:
    push dx
L0BBE:
    push ax
L0BBF:
    push word ptr [bp+06h]
L0BC2:
    push cs
L0BC3:
    call near ptr L0A0B
L0BC6:
    add sp,06h
L0BC9:
    or bh,00h
L0BCA equ L0BC9+1 ; overlapping IRET encoding inside OR BH,0
L0BCC:
    push cs
L0BCD:
    call near ptr L0BCA
L0BD0:
    pop di
L0BD1:
    pop si
L0BD2:
    pop ds
L0BD3:
    pop bp
L0BD4:
    retf
public _setup_subsystem_0bd5
; Convert unsigned interval using 10000/11932; zero uses D68Dh.
L0BD5:
_setup_subsystem_0bd5 label byte
    push bp
L0BD6:
    mov bp,sp
L0BD8:
    push ds
L0BD9:
    push si
L0BDA:
    push di
L0BDB:
    pushf
L0BDC:
    cli
L0BDD:
    cmp word ptr [bp+08h],00h
L0BE1:
    jne L0BEB
L0BE3:
    mov ax,0D68Dh
L0BE6:
    mov dx,00h
L0BE9:
    jmp short L0BF9
L0BEB:
    mov ax,02710h
L0BEE:
    mov bx,02E9Ch
L0BF1:
    mul word ptr [bp+08h]
L0BF4:
    div bx
L0BF6:
    mov dx,00h
L0BF9:
    push dx
L0BFA:
    push ax
L0BFB:
    push word ptr [bp+06h]
L0BFE:
    push cs
L0BFF:
    call near ptr L0A0B
L0C02:
    add sp,06h
L0C05:
    or bh,00h
L0C06 equ L0C05+1 ; overlapping IRET encoding inside OR BH,0
L0C08:
    push cs
L0C09:
    call near ptr L0C06
L0C0C:
    pop di
L0C0D:
    pop si
L0C0E:
    pop ds
L0C0F:
    pop bp
L0C10:
    retf
; Query driver command 64h, passing a far pointer to our divisor accessor.
L0C11:
_setup_subsystem_0c11 label byte
    push bp
L0C12:
    mov bp,sp
L0C14:
    push ax
L0C15:
    push bp
L0C16:
    mov bp,sp
L0C18:
    mov word ptr [bp+02h],seg L088E
L0C1D:
    pop bp
L0C1E:
    push ax
L0C1F:
    push bp
L0C20:
    mov bp,sp
L0C22:
    mov word ptr [bp+02h],offset L088E
L0C27:
    pop bp
L0C28:
    push word ptr [bp+06h]
L0C2B:
    mov ax,064h
L0C2E:
    push cs
L0C2F:
    call near ptr L04FE
L0C32:
    add sp,06h
L0C35:
    pop bp
L0C36:
    retf
L0C37:
_setup_subsystem_0c37 label byte
    push bp
L0C38:
    mov bp,sp
L0C3A:
    push ds
L0C3B:
    push si
L0C3C:
    push di
L0C3D:
    push es
L0C3E:
    pushf
L0C3F:
    cli
L0C40:
    mov word ptr cs:S01B2,00h
L0C47:
    mov si,word ptr cs:S01B2
L0C4C:
    shl si,1
L0C4E:
    shl si,1
L0C50:
    mov ax,word ptr cs:[si+driver_tables]
L0C55:
    or ax,word ptr cs:[si+driver_table_segments]
L0C5A:
    je L0C6E
L0C5C:
    inc word ptr cs:S01B2
L0C61:
    cmp word ptr cs:S01B2,010h
L0C67:
    jne L0C47
L0C69:
    mov ax,0FFFFh
L0C6C:
    jmp short L0CCE
L0C6E:
    les di,Dword ptr [bp+06h]
L0C71:
    cmp word ptr es:[di+03h],04944h
L0C77:
    jne L0C89
L0C79:
    cmp word ptr es:[di+05h],05047h
L0C7F:
    jne L0C89
L0C81:
    cmp word ptr es:[di+07h],04B41h
L0C87:
    je L0CDB
L0C89:
    mov ax,0FFFFh
L0C8C:
    cmp word ptr es:[di+02h],06F43h
L0C92:
    jne L0CCE
L0C94:
    cmp word ptr es:[di+04h],07970h
L0C9A:
    jne L0CCE
L0C9C:
    add di,word ptr es:[di]
L0C9F:
    mov word ptr cs:[si+driver_tables],di
L0CA4:
    mov word ptr cs:[si+driver_table_segments],es
L0CA9:
    push word ptr cs:S01B2
L0CAE:
    push cs
L0CAF:
    call near ptr L0C11
L0CB2:
    add sp,02h
L0CB5:
    mov es,dx
L0CB7:
    mov di,ax
L0CB9:
    or dx,ax
L0CBB:
    mov ax,0FFFFh
L0CBE:
    je L0CCE
L0CC0:
    mov dx,word ptr es:[di]
L0CC3:
    cmp dx,word ptr cs:builtin_driver_tag
L0CC8:
    ja L0CCE
L0CCA:
    mov ax,word ptr cs:S01B2
L0CCE:
    or bh,00h
L0CCF equ L0CCE+1 ; overlapping IRET encoding inside OR BH,0
L0CD1:
    push cs
L0CD2:
    call near ptr L0CCF
L0CD5:
    pop es
L0CD6:
    pop di
L0CD7:
    pop si
L0CD8:
    pop ds
L0CD9:
    pop bp
L0CDA:
    retf
L0CDB:
    mov ax,0FFFFh
L0CDE:
    cmp word ptr cs:S0468,00h
L0CE4:
    jne L0CCE
L0CE6:
    mov word ptr cs:S0468,01h
L0CED:
    mov word ptr cs:S0466,ax
L0CF1:
    mov ax,es
L0CF3:
    sub ax,010h
L0CF6:
    add di,0100h
L0CFA:
    mov word ptr cs:S046E,ax
L0CFE:
    mov word ptr cs:loaded_driver_image,di
L0D03:
    mov word ptr cs:[si+driver_tables],offset builtin_driver_table
L0D0A:
    mov word ptr cs:[si+driver_table_segments],cs
L0D0F:
    mov word ptr cs:S046A,00h
L0D16:
    jmp short L0CCA
L0D18:
_setup_subsystem_0d18 label byte
    push bp
L0D19:
    mov bp,sp
L0D1B:
    push ds
L0D1C:
    push si
L0D1D:
    push di
L0D1E:
    pushf
L0D1F:
    cli
L0D20:
    mov bx,word ptr [bp+06h]
L0D23:
    cmp bx,010h
L0D26:
    jae L0D53
L0D28:
    shl bx,1
L0D2A:
    shl bx,1
L0D2C:
    mov word ptr cs:[bx+driver_tables],00h
L0D33:
    mov word ptr cs:[bx+driver_table_segments],00h
L0D3A:
    cmp word ptr cs:S0468,00h
L0D40:
    je L0D53
L0D42:
    mov ax,word ptr [bp+06h]
L0D45:
    cmp ax,word ptr cs:S0466
L0D4A:
    jne L0D53
L0D4C:
    mov word ptr cs:S0468,00h
L0D53:
    or bh,00h
L0D54 equ L0D53+1 ; overlapping IRET encoding inside OR BH,0
L0D56:
    push cs
L0D57:
    call near ptr L0D54
L0D5A:
    pop di
L0D5B:
    pop si
L0D5C:
    pop ds
L0D5D:
    pop bp
L0D5E:
    retf
L0D5F:
_setup_subsystem_0d5f label byte
    mov ax,065h
L0D62:
    jmp near ptr L04FE
L0D65:
_setup_subsystem_0d65 label byte
    push bp
L0D66:
    mov bp,sp
L0D68:
    push ds
L0D69:
    push si
L0D6A:
    push di
L0D6B:
    push es
L0D6C:
    pushf
L0D6D:
    cli
L0D6E:
    cmp word ptr [bp+06h],010h
L0D72:
    jb L0D77
L0D74:
    jmp near ptr L0E0B
L0D77:
    mov word ptr cs:S01B8,0FFFFh
L0D7E:
    push word ptr [bp+06h]
L0D81:
    push cs
L0D82:
    call near ptr L0C11
L0D85:
    add sp,02h
L0D88:
    mov es,dx
L0D8A:
    mov di,ax
L0D8C:
    mov si,word ptr es:[di+014h]
L0D90:
    cmp si,0FFFFh
L0D93:
    je L0DD2
L0D95:
    mov ax,067h
L0D98:
    mov bx,word ptr [bp+06h]
L0D9B:
    call near ptr L04C2
L0D9E:
    mov bx,ax
L0DA0:
    or bx,dx
L0DA2:
    je L0DD2
L0DA4:
    mov es,dx
L0DA6:
    mov bx,ax
L0DA8:
    push es
L0DA9:
    push bx
L0DAA:
    push cs
L0DAB:
    call near ptr L0A87
L0DAE:
    add sp,04h
L0DB1:
    mov bx,word ptr [bp+06h]
L0DB4:
    shl bx,1
L0DB6:
    mov word ptr cs:[bx+driver_timers],ax
L0DBB:
    mov word ptr cs:S01B8,ax
L0DBF:
    push ax
L0DC0:
    push bp
L0DC1:
    mov bp,sp
L0DC3:
    mov word ptr [bp+02h],00h
L0DC8:
    pop bp
L0DC9:
    push si
L0DCA:
    push ax
L0DCB:
    push cs
L0DCC:
    call near ptr L0B95
L0DCF:
    add sp,06h
L0DD2:
    push word ptr [bp+0Eh]
L0DD5:
    push word ptr [bp+0Ch]
L0DD8:
    push word ptr [bp+0Ah]
L0DDB:
    push word ptr [bp+08h]
L0DDE:
    push word ptr [bp+06h]
L0DE1:
    mov ax,066h
L0DE4:
    push cs
L0DE5:
    call near ptr L04FE
L0DE8:
    add sp,0Ah
L0DEB:
    mov bx,word ptr [bp+06h]
L0DEE:
    shl bx,1
L0DF0:
    mov word ptr cs:[bx+driver_loaded],01h
L0DF7:
    cmp word ptr cs:S01B8,0FFFFh
L0DFD:
    je L0E0B
L0DFF:
    push word ptr cs:S01B8
L0E04:
    push cs
L0E05:
    call near ptr L0A5F
L0E08:
    add sp,02h
L0E0B:
    or bh,00h
L0E0C equ L0E0B+1 ; overlapping IRET encoding inside OR BH,0
L0E0E:
    push cs
L0E0F:
    call near ptr L0E0C
L0E12:
    pop es
L0E13:
    pop di
L0E14:
    pop si
L0E15:
    pop ds
L0E16:
    pop bp
L0E17:
    retf
; Six-byte command wrappers: AX command ID, then common far tail dispatch.
L0E18:
_setup_subsystem_0e18 label byte
    mov ax,078h
L0E1B:
    jmp near ptr L04FE
L0E1E:
_setup_subsystem_0e1e label byte
    mov ax,079h
L0E21:
    jmp near ptr L04FE
L0E24:
_setup_subsystem_0e24 label byte
    mov ax,086h
L0E27:
    jmp near ptr L04FE
L0E2A:
_setup_subsystem_0e2a label byte
    mov ax,07Ah
L0E2D:
    jmp near ptr L04FE
L0E30:
_setup_subsystem_0e30 label byte
    mov ax,07Bh
L0E33:
    jmp near ptr L04FE
L0E36:
_setup_subsystem_0e36 label byte
    mov ax,085h
L0E39:
    jmp near ptr L04FE
L0E3C:
_setup_subsystem_0e3c label byte
    mov ax,07Ch
L0E3F:
    jmp near ptr L04FE
L0E42:
_setup_subsystem_0e42 label byte
    mov ax,07Dh
L0E45:
    jmp near ptr L04FE
L0E48:
_setup_subsystem_0e48 label byte
    mov ax,07Eh
L0E4B:
    jmp near ptr L04FE
L0E4E:
_setup_subsystem_0e4e label byte
    mov ax,07Fh
L0E51:
    jmp near ptr L04FE
L0E54:
_setup_subsystem_0e54 label byte
    mov ax,080h
L0E57:
    jmp near ptr L04FE
L0E5A:
_setup_subsystem_0e5a label byte
    mov ax,081h
L0E5D:
    jmp near ptr L04FE
L0E60:
_setup_subsystem_0e60 label byte
    mov ax,082h
L0E63:
    jmp near ptr L04FE
L0E66:
_setup_subsystem_0e66 label byte
    mov ax,083h
L0E69:
    jmp near ptr L04FE
L0E6C:
_setup_subsystem_0e6c label byte
    mov ax,084h
L0E6F:
    jmp near ptr L04FE
L0E72:
_setup_subsystem_0e72 label byte
    mov ax,096h
L0E75:
    jmp near ptr L04FE
L0E78:
_setup_subsystem_0e78 label byte
    mov ax,097h
L0E7B:
    jmp near ptr L04FE
L0E7E:
_setup_subsystem_0e7e label byte
    mov ax,098h
L0E81:
    jmp near ptr L04FE
L0E84:
_setup_subsystem_0e84 label byte
    mov ax,099h
L0E87:
    jmp near ptr L04FE
L0E8A:
_setup_subsystem_0e8a label byte
    mov ax,09Ah
L0E8D:
    jmp near ptr L04FE
L0E90:
_setup_subsystem_0e90 label byte
    mov ax,09Bh
L0E93:
    jmp near ptr L04FE
L0E96:
_setup_subsystem_0e96 label byte
    mov ax,09Ch
L0E99:
    jmp near ptr L04FE
L0E9C:
_setup_subsystem_0e9c label byte
    mov ax,09Dh
L0E9F:
    jmp near ptr L04FE
L0EA2:
_setup_subsystem_0ea2 label byte
    mov ax,09Eh
L0EA5:
    jmp near ptr L04FE
L0EA8:
_setup_subsystem_0ea8 label byte
    mov ax,09Fh
L0EAB:
    jmp near ptr L04FE
L0EAE:
_setup_subsystem_0eae label byte
    mov ax,0AAh
L0EB1:
    jmp near ptr L04FE
L0EB4:
_setup_subsystem_0eb4 label byte
    mov ax,0ABh
L0EB7:
    jmp near ptr L04FE
L0EBA:
_setup_subsystem_0eba label byte
    mov ax,0ADh
L0EBD:
    jmp near ptr L04FE
L0EC0:
_setup_subsystem_0ec0 label byte
    mov ax,0AEh
L0EC3:
    jmp near ptr L04FE
L0EC6:
_setup_subsystem_0ec6 label byte
    mov ax,0AFh
L0EC9:
    jmp near ptr L04FE
L0ECC:
_setup_subsystem_0ecc label byte
    mov ax,0B0h
L0ECF:
    jmp near ptr L04FE
L0ED2:
_setup_subsystem_0ed2 label byte
    mov ax,0B1h
L0ED5:
    jmp near ptr L04FE
L0ED8:
_setup_subsystem_0ed8 label byte
    mov ax,0B2h
L0EDB:
    jmp near ptr L04FE
L0EDE:
_setup_subsystem_0ede label byte
    mov ax,0B3h
L0EE1:
    jmp near ptr L04FE
L0EE4:
_setup_subsystem_0ee4 label byte
    mov ax,0B4h
L0EE7:
    jmp near ptr L04FE
L0EEA:
_setup_subsystem_0eea label byte
    mov ax,0B5h
L0EED:
    jmp near ptr L04FE
L0EF0:
_setup_subsystem_0ef0 label byte
    mov ax,0B6h
L0EF3:
    jmp near ptr L04FE
L0EF6:
_setup_subsystem_0ef6 label byte
    mov ax,0B7h
L0EF9:
    jmp near ptr L04FE
L0EFC:
_setup_subsystem_0efc label byte
    mov ax,0B9h
L0EFF:
    jmp near ptr L04FE
L0F02:
_setup_subsystem_0f02 label byte
    mov ax,0BAh
L0F05:
    jmp near ptr L04FE
L0F08:
_setup_subsystem_0f08 label byte
    mov ax,0BBh
L0F0B:
    jmp near ptr L04FE
L0F0E:
_setup_subsystem_0f0e label byte
    mov ax,0BCh
L0F11:
    jmp near ptr L04FE
L0F14:
_setup_subsystem_0f14 label byte
    mov ax,0BDh
L0F17:
    jmp near ptr L04FE
L0F1A:
_setup_subsystem_0f1a label byte
    mov ax,0BEh
L0F1D:
    jmp near ptr L04FE
L0F20:
_setup_subsystem_0f20 label byte
    mov ax,0BFh
L0F23:
    jmp near ptr L04FE
L0F26:
_setup_subsystem_0f26 label byte
    mov ax,0C0h
L0F29:
    jmp near ptr L04FE
L0F2C:
_setup_subsystem_0f2c label byte
    mov ax,0C1h
L0F2F:
    jmp near ptr L04FE
L0F32:
_setup_subsystem_0f32 label byte
    mov ax,0C2h
L0F35:
    jmp near ptr L04FE
L0F38:
_setup_subsystem_0f38 label byte
    push ds
L0F39:
    push si
L0F3A:
    push di
L0F3B:
    test word ptr cs:loaded_driver_flags,08h
L0F42:
    je L0F73
L0F44:
    cmp word ptr cs:timer_count,00h
L0F4A:
    je L0F73
L0F4C:
    cmp word ptr cs:builtin_timer_installed,00h
L0F52:
    je L0F73
L0F54:
    test word ptr cs:loaded_driver_flags,010h
L0F5B:
    jne L0F69
L0F5D:
    call near ptr L067D
L0F60:
    mov word ptr cs:builtin_timer_installed,00h
L0F67:
    jmp short L0F73
L0F69:
    mov ax,0693h
L0F6C:
    mov dx,word ptr cs:pit_divisor
L0F71:
    int 066h
L0F73:
    pop di
L0F74:
    pop si
L0F75:
    pop ds
L0F76:
    retf
L0F77:
    push bp
L0F78:
    mov bp,sp
L0F7A:
    push ds
L0F7B:
    push si
L0F7C:
    push di
L0F7D:
    mov ax,word ptr [bp+0Ah]
L0F80:
    mov dx,00h
L0F83:
    shl ax,1
L0F85:
    rcl dx,1
L0F87:
    shl ax,1
L0F89:
    rcl dx,1
L0F8B:
    shl ax,1
L0F8D:
    rcl dx,1
L0F8F:
    shl ax,1
L0F91:
    rcl dx,1
L0F93:
    add ax,word ptr [bp+08h]
L0F96:
    adc dx,00h
L0F99:
    mov bx,word ptr [bp+06h]
L0F9C:
    mov cx,00h
L0F9F:
    shl bx,1
L0FA1:
    rcl cx,1
L0FA3:
    shl bx,1
L0FA5:
    rcl cx,1
L0FA7:
    shl bx,1
L0FA9:
    rcl cx,1
L0FAB:
    shl bx,1
L0FAD:
    rcl cx,1
L0FAF:
    add bx,word ptr [bp+04h]
L0FB2:
    adc cx,00h
L0FB5:
    sub ax,bx
L0FB7:
    sbb dx,cx
L0FB9:
    pop di
L0FBA:
    pop si
L0FBB:
    pop ds
L0FBC:
    pop bp
L0FBD:
    ret
; Near VOC current-block type accessor.
L0FBE:
_setup_subsystem_0fbe label byte
    push ds
L0FBF:
    push si
L0FC0:
    push di
L0FC1:
    lds si,Dword ptr cs:voc_current_block
L0FC6:
    lodsb
L0FC7:
    mov ah,00h
L0FC9:
    pop di
L0FCA:
    pop si
L0FCB:
    pop ds
L0FCC:
    ret
; Near VOC marker accessor: block type 4 yields word at +4, else FFFFh.
L0FCD:
_setup_subsystem_0fcd label byte
    push ds
L0FCE:
    push si
L0FCF:
    push di
L0FD0:
    lds si,Dword ptr cs:voc_current_block
L0FD5:
    cmp byte ptr [si],04h
L0FD8:
    mov ax,0FFFFh
L0FDB:
    jne L0FE0
L0FDD:
    mov ax,word ptr [si+04h]
L0FE0:
    pop di
L0FE1:
    pop si
L0FE2:
    pop ds
L0FE3:
    ret
; Convert low-byte VOC time constant to unsigned 1000000/(256-value).
L0FE4:
_setup_subsystem_0fe4 label byte
    push bp
L0FE5:
    mov bp,sp
L0FE7:
    push ds
L0FE8:
    push si
L0FE9:
    push di
L0FEA:
    mov bx,word ptr [bp+04h]
L0FED:
    mov bh,00h
L0FEF:
    mov ax,0100h
L0FF2:
    sub ax,bx
L0FF4:
    push ax
L0FF5:
    push bp
L0FF6:
    mov bp,sp
L0FF8:
    mov word ptr [bp+02h],00h
L0FFD:
    pop bp
L0FFE:
    push ax
L0FFF:
    push ax
L1000:
    push bp
L1001:
    mov bp,sp
L1003:
    mov word ptr [bp+02h],0Fh
L1008:
    pop bp
L1009:
    push ax
L100A:
    push bp
L100B:
    mov bp,sp
L100D:
    mov word ptr [bp+02h],04240h
L1012:
    pop bp
L1013:
    call near ptr L0701
L1016:
    add sp,08h
L1019:
    pop di
L101A:
    pop si
L101B:
    pop ds
L101C:
    pop bp
L101D:
    ret
; Pass sample data to INT 66h backend; split transfers at 8000h bytes.
L101E:
_setup_subsystem_101e label byte
    push bp
L101F:
    mov bp,sp
L1021:
    push ds
L1022:
    push si
L1023:
    push di
L1024:
    test word ptr cs:loaded_driver_flags,02h
L102B:
    jne L1030
L102D:
    jmp near ptr L10CC
L1030:
    mov word ptr cs:S0484,offset S04BC
L1037:
    mov word ptr cs:S0486,cs
L103C:
    mov ax,word ptr [bp+06h]
L103F:
    mov word ptr cs:S0488,ax
L1043:
    lds si,Dword ptr [bp+08h]
L1046:
    mov word ptr cs:S047E,si
L104B:
    mov word ptr cs:S0480,ds
L1050:
    cmp word ptr [bp+0Eh],00h
L1054:
    ja L105D
L1056:
    cmp word ptr [bp+0Ch],08000h
L105B:
    jbe L10B8
L105D:
    mov word ptr cs:S0482,08000h
L1064:
    push ds
L1065:
    push si
L1066:
    push cs
L1067:
    pop ds
L1068:
    mov si,offset S047E
L106B:
    mov ax,068Ah
L106E:
    int 066h
L1070:
    pop si
L1071:
    pop ds
L1072:
    push bx
L1073:
    push cx
L1074:
    mov bx,ds
L1076:
    xor cx,cx
L1078:
    shl bx,1
L107A:
    rcl cx,1
L107C:
    shl bx,1
L107E:
    rcl cx,1
L1080:
    shl bx,1
L1082:
    rcl cx,1
L1084:
    shl bx,1
L1086:
    rcl cx,1
L1088:
    add bx,si
L108A:
    adc cx,00h
L108D:
    add bx,08000h
L1091:
    adc cx,00h
L1094:
    mov si,bx
L1096:
    and si,0Fh
L1099:
    shr cx,1
L109B:
    rcr bx,1
L109D:
    shr cx,1
L109F:
    rcr bx,1
L10A1:
    shr cx,1
L10A3:
    rcr bx,1
L10A5:
    shr cx,1
L10A7:
    rcr bx,1
L10A9:
    mov ds,bx
L10AB:
    pop cx
L10AC:
    pop bx
L10AD:
    sub word ptr [bp+0Ch],08000h
L10B2:
    sbb word ptr [bp+0Eh],00h
L10B6:
    jmp short L1046
L10B8:
    mov cx,word ptr [bp+0Ch]
L10BB:
    jcxz L10CC
L10BD:
    mov word ptr cs:S0482,cx
L10C2:
    push cs
L10C3:
    pop ds
L10C4:
    mov si,offset S047E
L10C7:
    mov ax,068Ah
L10CA:
    int 066h
L10CC:
    pop di
L10CD:
    pop si
L10CE:
    pop ds
L10CF:
    pop bp
L10D0:
    retf
L10D1:
_setup_subsystem_10d1 label byte
    push bp
L10D2:
    mov bp,sp
L10D4:
    sub sp,02h
L10D7:
    push ds
L10D8:
    push si
L10D9:
    push di
L10DA:
    mov ax,08000h
L10DD:
    cmp word ptr cs:S04B8,00h
L10E3:
    ja L10F0
L10E5:
    cmp word ptr cs:S04B6,ax
L10EA:
    ja L10F0
L10EC:
    mov ax,word ptr cs:S04B6
L10F0:
    mov word ptr [bp-02h],ax
L10F3:
    mov word ptr cs:S0476,ax
L10F7:
    mov word ptr cs:S0478,offset S04BC
L10FE:
    mov word ptr cs:S047A,cs
L1103:
    lds si,Dword ptr cs:S04B2
L1108:
    push ax
L1109:
    push bx
L110A:
    push cx
L110B:
    mov ax,ds
L110D:
    mov bx,si
L110F:
    mov cl,04h
L1111:
    shr bx,cl
L1113:
    add ax,bx
L1115:
    mov ds,ax
L1117:
    and si,0Fh
L111A:
    pop cx
L111B:
    pop bx
L111C:
    pop ax
L111D:
    mov word ptr cs:S0472,si
L1122:
    mov word ptr cs:S0474,ds
L1127:
    push bx
L1128:
    push cx
L1129:
    mov bx,ds
L112B:
    xor cx,cx
L112D:
    shl bx,1
L112F:
    rcl cx,1
L1131:
    shl bx,1
L1133:
    rcl cx,1
L1135:
    shl bx,1
L1137:
    rcl cx,1
L1139:
    shl bx,1
L113B:
    rcl cx,1
L113D:
    add bx,si
L113F:
    adc cx,00h
L1142:
    add bx,word ptr [bp-02h]
L1145:
    adc cx,00h
L1148:
    mov si,bx
L114A:
    and si,0Fh
L114D:
    shr cx,1
L114F:
    rcr bx,1
L1151:
    shr cx,1
L1153:
    rcr bx,1
L1155:
    shr cx,1
L1157:
    rcr bx,1
L1159:
    shr cx,1
L115B:
    rcr bx,1
L115D:
    mov ds,bx
L115F:
    pop cx
L1160:
    pop bx
L1161:
    mov word ptr cs:S04B2,si
L1166:
    mov word ptr cs:S04B4,ds
L116B:
    mov ax,word ptr cs:S04B6
L116F:
    mov dx,word ptr cs:S04B8
L1174:
    sub ax,word ptr [bp-02h]
L1177:
    sbb dx,00h
L117A:
    mov word ptr cs:S04B8,dx
L117F:
    mov word ptr cs:S04B6,ax
L1183:
    push cs
L1184:
    call near ptr L0F38
L1187:
    mov ax,cs
L1189:
    mov ds,ax
L118B:
    mov si,offset S0472
L118E:
    mov ax,0688h
L1191:
    test word ptr cs:loaded_driver_flags,02h
L1198:
    je L119D
L119A:
    mov ax,068Bh
L119D:
    int 066h
L119F:
    pop di
L11A0:
    pop si
L11A1:
    pop ds
L11A2:
    mov sp,bp
L11A4:
    pop bp
L11A5:
    ret
; Advance the VOC block pointer using its three-byte payload length.
L11A6:
_setup_subsystem_11a6 label byte
    push ds
L11A7:
    push si
L11A8:
    push di
L11A9:
    lds si,Dword ptr cs:voc_current_block
L11AE:
    inc si
L11AF:
    lodsw
L11B0:
    mov dl,byte ptr [si]
L11B2:
    mov dh,00h
L11B4:
    inc si
L11B5:
    push bx
L11B6:
    push cx
L11B7:
    mov bx,ds
L11B9:
    xor cx,cx
L11BB:
    shl bx,1
L11BD:
    rcl cx,1
L11BF:
    shl bx,1
L11C1:
    rcl cx,1
L11C3:
    shl bx,1
L11C5:
    rcl cx,1
L11C7:
    shl bx,1
L11C9:
    rcl cx,1
L11CB:
    add bx,si
L11CD:
    adc cx,00h
L11D0:
    add bx,ax
L11D2:
    adc cx,dx
L11D4:
    mov si,bx
L11D6:
    and si,0Fh
L11D9:
    shr cx,1
L11DB:
    rcr bx,1
L11DD:
    shr cx,1
L11DF:
    rcr bx,1
L11E1:
    shr cx,1
L11E3:
    rcr bx,1
L11E5:
    shr cx,1
L11E7:
    rcr bx,1
L11E9:
    mov ds,bx
L11EB:
    pop cx
L11EC:
    pop bx
L11ED:
    mov word ptr cs:voc_current_block,si
L11F2:
    mov word ptr cs:voc_current_block_segment,ds
L11F7:
    pop di
L11F8:
    pop si
L11F9:
    pop ds
L11FA:
    ret
L11FB:
_setup_subsystem_11fb label byte
    push bp
L11FC:
    mov bp,sp
L11FE:
    push ds
L11FF:
    push si
L1200:
    push di
L1201:
    lds si,Dword ptr [bp+04h]
L1204:
    mov ax,word ptr [bp+08h]
L1207:
    mov dx,word ptr [bp+0Ah]
L120A:
    mov word ptr cs:S04B2,si
L120F:
    mov word ptr cs:S04B4,ds
L1214:
    mov word ptr cs:S04B6,ax
L1218:
    mov word ptr cs:S04B8,dx
L121D:
    call near ptr L10D1
L1220:
    pop di
L1221:
    pop si
L1222:
    pop ds
L1223:
    pop bp
L1224:
    ret
; VOC block parser and playback state transitions.
L1225:
_setup_subsystem_1225 label byte
    push ds
L1226:
    push si
L1227:
    push di
L1228:
    call near ptr L0FBE
L122B:
    cmp ax,00h
L122E:
    je L124E
L1230:
    cmp ax,01h
L1233:
    jne L1238
L1235:
    jmp near ptr L1302
L1238:
    cmp ax,02h
L123B:
    je L12A3
L123D:
    cmp ax,04h
L1240:
    je L124E
L1242:
    cmp ax,06h
L1245:
    je L125D
L1247:
    cmp ax,07h
L124A:
    je L127D
L124C:
    jmp short L1258
L124E:
    mov word ptr cs:S04A4,03h
L1255:
    jmp near ptr L1372
L1258:
    call near ptr L11A6
L125B:
    jmp short L1228
L125D:
    lds si,Dword ptr cs:voc_current_block
L1262:
    mov ax,word ptr [si+04h]
L1265:
    mov word ptr cs:S04B0,ax
L1269:
    call near ptr L11A6
L126C:
    lds si,Dword ptr cs:voc_current_block
L1271:
    mov word ptr cs:S04AC,si
L1276:
    mov word ptr cs:S04AE,ds
L127B:
    jmp short L1228
L127D:
    cmp word ptr cs:S04B0,00h
L1283:
    je L1258
L1285:
    lds si,Dword ptr cs:S04AC
L128A:
    mov word ptr cs:voc_current_block,si
L128F:
    mov word ptr cs:voc_current_block_segment,ds
L1294:
    cmp word ptr cs:S04B0,0FFFFh
L129A:
    je L1228
L129C:
    dec word ptr cs:S04B0
L12A1:
    jmp short L1228
L12A3:
    lds si,Dword ptr cs:voc_current_block
L12A8:
    mov ax,offset L1376
L12AB:
    push cs
L12AC:
    push ax
L12AD:
    push cs
L12AE:
    call near ptr L0874
L12B1:
    add sp,04h
L12B4:
    mov ax,word ptr [si+01h]
L12B7:
    mov dl,byte ptr [si+03h]
L12BA:
    mov dh,00h
L12BC:
    push bx
L12BD:
    push cx
L12BE:
    mov bx,ds
L12C0:
    xor cx,cx
L12C2:
    shl bx,1
L12C4:
    rcl cx,1
L12C6:
    shl bx,1
L12C8:
    rcl cx,1
L12CA:
    shl bx,1
L12CC:
    rcl cx,1
L12CE:
    shl bx,1
L12D0:
    rcl cx,1
L12D2:
    add bx,si
L12D4:
    adc cx,00h
L12D7:
    add bx,04h
L12DA:
    adc cx,00h
L12DD:
    mov si,bx
L12DF:
    and si,0Fh
L12E2:
    shr cx,1
L12E4:
    rcr bx,1
L12E6:
    shr cx,1
L12E8:
    rcr bx,1
L12EA:
    shr cx,1
L12EC:
    rcr bx,1
L12EE:
    shr cx,1
L12F0:
    rcr bx,1
L12F2:
    mov ds,bx
L12F4:
    pop cx
L12F5:
    pop bx
L12F6:
    push dx
L12F7:
    push ax
L12F8:
    push ds
L12F9:
    push si
L12FA:
    call near ptr L11FB
L12FD:
    add sp,08h
L1300:
    jmp short L1372
L1302:
    lds si,Dword ptr cs:voc_current_block
L1307:
    push word ptr [si+04h]
L130A:
    call near ptr L0FE4
L130D:
    add sp,02h
L1310:
    mov word ptr cs:S047C,ax
L1314:
    mov ax,offset L1376
L1317:
    push cs
L1318:
    push ax
L1319:
    push cs
L131A:
    call near ptr L0874
L131D:
    add sp,04h
L1320:
    mov ax,word ptr [si+01h]
L1323:
    mov dl,byte ptr [si+03h]
L1326:
    mov dh,00h
L1328:
    sub ax,02h
L132B:
    sbb dx,00h
L132E:
    push bx
L132F:
    push cx
L1330:
    mov bx,ds
L1332:
    xor cx,cx
L1334:
    shl bx,1
L1336:
    rcl cx,1
L1338:
    shl bx,1
L133A:
    rcl cx,1
L133C:
    shl bx,1
L133E:
    rcl cx,1
L1340:
    shl bx,1
L1342:
    rcl cx,1
L1344:
    add bx,si
L1346:
    adc cx,00h
L1349:
    add bx,06h
L134C:
    adc cx,00h
L134F:
    mov si,bx
L1351:
    and si,0Fh
L1354:
    shr cx,1
L1356:
    rcr bx,1
L1358:
    shr cx,1
L135A:
    rcr bx,1
L135C:
    shr cx,1
L135E:
    rcr bx,1
L1360:
    shr cx,1
L1362:
    rcr bx,1
L1364:
    mov ds,bx
L1366:
    pop cx
L1367:
    pop bx
L1368:
    push dx
L1369:
    push ax
L136A:
    push ds
L136B:
    push si
L136C:
    call near ptr L11FB
L136F:
    add sp,08h
L1372:
    pop di
L1373:
    pop si
L1374:
    pop ds
L1375:
    ret
public _setup_subsystem_1376
; Playback completion callback with far return convention (RETF).
L1376:
_setup_subsystem_1376 label byte
    cld
L1377:
    push cs
L1378:
    call near ptr L08A2
L137B:
    mov ax,word ptr cs:S04B6
L137F:
    or ax,word ptr cs:S04B8
L1384:
    je L138B
L1386:
    call near ptr L10D1
L1389:
    jmp short L1391
L138B:
    call near ptr L11A6
L138E:
    call near ptr L1225
L1391:
    retf
L1392:
_setup_subsystem_1392 label byte
    push ds
L1393:
    push si
L1394:
    push di
L1395:
    mov ax,00h
L1398:
    cmp word ptr cs:S049E,00h
L139E:
    je L13B5
L13A0:
    mov ax,01h
L13A3:
    cmp word ptr cs:S04A0,00h
L13A9:
    je L13B5
L13AB:
    mov word ptr cs:S04A4,03h
L13B2:
    mov ax,0FFFFh
L13B5:
    pop di
L13B6:
    pop si
L13B7:
    pop ds
L13B8:
    ret
L13B9:
_setup_subsystem_13b9 label byte
    push bp
L13BA:
    mov bp,sp
L13BC:
    push ds
L13BD:
    push si
L13BE:
    push di
L13BF:
    mov si,word ptr [bp+04h]
L13C2:
    shl si,1
L13C4:
    mov word ptr cs:[si+S049E],02h
L13CB:
    mov word ptr cs:S04A6,si
L13D0:
    push word ptr cs:[si+S049A]
L13D5:
    call near ptr L0FE4
L13D8:
    add sp,02h
L13DB:
    mov word ptr cs:S047C,ax
L13DF:
    mov ax,offset L140A
L13E2:
    push cs
L13E3:
    push ax
L13E4:
    push cs
L13E5:
    call near ptr L0874
L13E8:
    add sp,04h
L13EB:
    push word ptr cs:[si+S0496]
L13F0:
    push word ptr cs:[si+S0492]
L13F5:
    push word ptr cs:[si+S048E]
L13FA:
    push word ptr cs:[si+S048A]
L13FF:
    call near ptr L11FB
L1402:
    add sp,08h
L1405:
    pop di
L1406:
    pop si
L1407:
    pop ds
L1408:
    pop bp
L1409:
    ret
public _setup_subsystem_140a
; Second backend completion callback, also returning with RETF.
L140A:
_setup_subsystem_140a label byte
    cld
L140B:
    push cs
L140C:
    call near ptr L08A2
L140F:
    mov ax,word ptr cs:S04B6
L1413:
    or ax,word ptr cs:S04B8
L1418:
    je L141F
L141A:
    call near ptr L10D1
L141D:
    jmp short L143A
L141F:
    mov bx,word ptr cs:S04A6
L1424:
    mov word ptr cs:[bx+S049E],03h
L142B:
    call near ptr L1392
L142E:
    cmp ax,0FFFFh
L1431:
    je L143A
L1433:
    push ax
L1434:
    call near ptr L13B9
L1437:
    add sp,02h
L143A:
    retf
; Built-in driver descriptor query, including name copied from loaded image.
L143B:
_setup_subsystem_143b label byte
    push bp
L143C:
    mov bp,sp
L143E:
    push ds
L143F:
    push si
L1440:
    push di
L1441:
    push es
L1442:
    cmp word ptr cs:S046A,00h
L1448:
    jne L1485
L144A:
    les di,Dword ptr cs:loaded_driver_image
L144F:
    mov word ptr cs:loaded_driver_entry_segment,es
L1454:
    add di,0100h
L1458:
    mov word ptr cs:loaded_driver_entry,di
L145D:
    call Dword ptr cs:loaded_driver_entry
L1462:
    mov ax,068Ch
L1465:
    int 066h
L1467:
    mov word ptr cs:loaded_driver_flags,ax
L146B:
    mov ax,0FFFFh
L146E:
    test word ptr cs:loaded_driver_flags,08h
L1475:
    je L147A
L1477:
    mov ax,00h
L147A:
    mov word ptr cs:S040E,ax
L147E:
    mov word ptr cs:S046A,01h
L1485:
    les di,Dword ptr cs:loaded_driver_image
L148A:
    mov si,00h
L148D:
    mov cx,04Eh
L1490:
    mov al,byte ptr es:[di+0Ch]
L1494:
    cmp al,020h
L1496:
    jb L14A1
L1498:
    mov byte ptr cs:[si+descriptor_name],al
L149D:
    inc si
L149E:
    inc di
L149F:
    loop L1490
L14A1:
    mov byte ptr cs:[si+descriptor_name],00h
L14A7:
    mov byte ptr cs:[si+descriptor_name_next],00h
L14AD:
    mov dx,cs
L14AF:
    mov word ptr cs:descriptor_name_segment,dx
L14B4:
    mov ax,offset builtin_descriptor
L14B7:
    pop es
L14B8:
    pop di
L14B9:
    pop si
L14BA:
    pop ds
L14BB:
    pop bp
L14BC:
    retf
; Built-in command 65h returns 1.
L14BD:
_setup_subsystem_14bd label byte
    push bp
L14BE:
    mov bp,sp
L14C0:
    mov ax,01h
L14C3:
    pop bp
L14C4:
    retf
; Initialize the built-in playback driver and register its timer.
L14C5:
_setup_subsystem_14c5 label byte
    push bp
L14C6:
    mov bp,sp
L14C8:
    push ds
L14C9:
    push si
L14CA:
    push di
L14CB:
    push ax
L14CC:
    push bp
L14CD:
    mov bp,sp
L14CF:
    mov word ptr [bp+02h],00h
L14D4:
    pop bp
L14D5:
    push ax
L14D6:
    push bp
L14D7:
    mov bp,sp
L14D9:
    mov word ptr [bp+02h],00h
L14DE:
    pop bp
L14DF:
    push cs
L14E0:
    call near ptr L0A87
L14E3:
    add sp,04h
L14E6:
    mov word ptr cs:builtin_timer,ax
L14EA:
    mov word ptr cs:builtin_timer_installed,01h
L14F1:
    push ax
L14F2:
    push bp
L14F3:
    mov bp,sp
L14F5:
    mov word ptr [bp+02h],00h
L14FA:
    pop bp
L14FB:
    push cs
L14FC:
    call near ptr L143B
L14FF:
    add sp,02h
L1502:
    mov word ptr cs:S04B0,00h
L1509:
    mov word ptr cs:S04A4,00h
L1510:
    mov word ptr cs:S04A2,01h
L1517:
    mov word ptr cs:S049E,03h
L151E:
    mov word ptr cs:S04A0,03h
L1525:
    pop di
L1526:
    pop si
L1527:
    pop ds
L1528:
    pop bp
L1529:
    retf
; Built-in playback command 78h.
L152A:
_setup_subsystem_152a label byte
    push bp
L152B:
    mov bp,sp
L152D:
    push ds
L152E:
    push si
L152F:
    push di
L1530:
    push es
L1531:
    lds si,Dword ptr [bp+08h]
L1534:
    mov ax,word ptr [si+014h]
L1537:
    push bx
L1538:
    push cx
L1539:
    mov bx,ds
L153B:
    xor cx,cx
L153D:
    shl bx,1
L153F:
    rcl cx,1
L1541:
    shl bx,1
L1543:
    rcl cx,1
L1545:
    shl bx,1
L1547:
    rcl cx,1
L1549:
    shl bx,1
L154B:
    rcl cx,1
L154D:
    add bx,si
L154F:
    adc cx,00h
L1552:
    add bx,ax
L1554:
    adc cx,00h
L1557:
    mov si,bx
L1559:
    and si,0Fh
L155C:
    shr cx,1
L155E:
    rcr bx,1
L1560:
    shr cx,1
L1562:
    rcr bx,1
L1564:
    shr cx,1
L1566:
    rcr bx,1
L1568:
    shr cx,1
L156A:
    rcr bx,1
L156C:
    mov ds,bx
L156E:
    pop cx
L156F:
    pop bx
L1570:
    mov bx,word ptr [bp+0Ch]
L1573:
    mov al,byte ptr [si]
L1575:
    mov ah,00h
L1577:
    cmp ax,00h
L157A:
    jne L157F
L157C:
    jmp near ptr L164C
L157F:
    cmp ax,01h
L1582:
    jne L158B
L1584:
    cmp bx,0FFFFh
L1587:
    je L15D9
L1589:
    jmp short L1598
L158B:
    cmp ax,04h
L158E:
    jne L1598
L1590:
    cmp bx,word ptr [si+04h]
L1593:
    jne L1598
L1595:
    mov bx,0FFFFh
L1598:
    inc si
L1599:
    lodsw
L159A:
    mov dl,byte ptr [si]
L159C:
    mov dh,00h
L159E:
    inc si
L159F:
    push bx
L15A0:
    push cx
L15A1:
    mov bx,ds
L15A3:
    xor cx,cx
L15A5:
    shl bx,1
L15A7:
    rcl cx,1
L15A9:
    shl bx,1
L15AB:
    rcl cx,1
L15AD:
    shl bx,1
L15AF:
    rcl cx,1
L15B1:
    shl bx,1
L15B3:
    rcl cx,1
L15B5:
    add bx,si
L15B7:
    adc cx,00h
L15BA:
    add bx,ax
L15BC:
    adc cx,dx
L15BE:
    mov si,bx
L15C0:
    and si,0Fh
L15C3:
    shr cx,1
L15C5:
    rcr bx,1
L15C7:
    shr cx,1
L15C9:
    rcr bx,1
L15CB:
    shr cx,1
L15CD:
    rcr bx,1
L15CF:
    shr cx,1
L15D1:
    rcr bx,1
L15D3:
    mov ds,bx
L15D5:
    pop cx
L15D6:
    pop bx
L15D7:
    jmp short L1573
L15D9:
    les di,Dword ptr [bp+0Eh]
L15DC:
    mov al,byte ptr [si+04h]
L15DF:
    mov ah,00h
L15E1:
    mov word ptr es:[di+02h],ax
L15E5:
    mov al,byte ptr [si+05h]
L15E8:
    mov ah,00h
L15EA:
    mov word ptr es:[di],ax
L15ED:
    mov ax,word ptr [si+01h]
L15F0:
    mov dl,byte ptr [si+03h]
L15F3:
    mov dh,00h
L15F5:
    sub ax,02h
L15F8:
    sbb dx,00h
L15FB:
    mov word ptr es:[di+08h],ax
L15FF:
    mov word ptr es:[di+0Ah],dx
L1603:
    mov dx,ds
L1605:
    mov ax,si
L1607:
    push bx
L1608:
    push cx
L1609:
    mov bx,dx
L160B:
    xor cx,cx
L160D:
    shl bx,1
L160F:
    rcl cx,1
L1611:
    shl bx,1
L1613:
    rcl cx,1
L1615:
    shl bx,1
L1617:
    rcl cx,1
L1619:
    shl bx,1
L161B:
    rcl cx,1
L161D:
    add bx,ax
L161F:
    adc cx,00h
L1622:
    add bx,06h
L1625:
    adc cx,00h
L1628:
    mov ax,bx
L162A:
    and ax,0Fh
L162D:
    shr cx,1
L162F:
    rcr bx,1
L1631:
    shr cx,1
L1633:
    rcr bx,1
L1635:
    shr cx,1
L1637:
    rcr bx,1
L1639:
    shr cx,1
L163B:
    rcr bx,1
L163D:
    mov dx,bx
L163F:
    pop cx
L1640:
    pop bx
L1641:
    mov word ptr es:[di+04h],ax
L1645:
    mov word ptr es:[di+06h],dx
L1649:
    mov ax,01h
L164C:
    pop es
L164D:
    pop di
L164E:
    pop si
L164F:
    pop ds
L1650:
    pop bp
L1651:
    retf
; Built-in command 79h.
L1652:
_setup_subsystem_1652 label byte
    push bp
L1653:
    mov bp,sp
L1655:
    push ds
L1656:
    push si
L1657:
    push di
L1658:
    push es
L1659:
    cmp word ptr cs:S04A2,00h
L165F:
    jne L1679
L1661:
    push ax
L1662:
    push bp
L1663:
    mov bp,sp
L1665:
    mov word ptr [bp+02h],00h
L166A:
    pop bp
L166B:
    push cs
L166C:
    call near ptr L08E0
L166F:
    add sp,02h
L1672:
    mov word ptr cs:S04A2,01h
L1679:
    mov di,word ptr [bp+08h]
L167C:
    shl di,1
L167E:
    lds si,Dword ptr [bp+0Ah]
L1681:
    mov ax,word ptr [si+02h]
L1684:
    mov word ptr cs:[di+S049A],ax
L1689:
    les bx,Dword ptr [si+04h]
L168C:
    mov word ptr cs:[di+S048A],bx
L1691:
    mov word ptr cs:[di+S048E],es
L1696:
    mov ax,word ptr [si+08h]
L1699:
    mov word ptr cs:[di+S0492],ax
L169E:
    mov ax,word ptr [si+0Ah]
L16A1:
    mov word ptr cs:[di+S0496],ax
L16A6:
    mov word ptr cs:[di+S049E],00h
L16AD:
    pop es
L16AE:
    pop di
L16AF:
    pop si
L16B0:
    pop ds
L16B1:
    pop bp
L16B2:
    retf
; Built-in command 7Ah.
L16B3:
_setup_subsystem_16b3 label byte
    push bp
L16B4:
    mov bp,sp
L16B6:
    push ds
L16B7:
    push si
L16B8:
    push di
L16B9:
    mov bx,word ptr [bp+08h]
L16BC:
    shl bx,1
L16BE:
    mov ax,word ptr cs:[bx+S049E]
L16C3:
    pop di
L16C4:
    pop si
L16C5:
    pop ds
L16C6:
    pop bp
L16C7:
    retf
; Built-in command 7Bh.
L16C8:
_setup_subsystem_16c8 label byte
    push bp
L16C9:
    mov bp,sp
L16CB:
    sub sp,04h
L16CE:
    push ds
L16CF:
    push si
L16D0:
    push di
L16D1:
    push es
L16D2:
    push ax
L16D3:
    push bp
L16D4:
    mov bp,sp
L16D6:
    mov word ptr [bp+02h],00h
L16DB:
    pop bp
L16DC:
    push cs
L16DD:
    call near ptr L08E0
L16E0:
    add sp,02h
L16E3:
    mov word ptr cs:S04A2,00h
L16EA:
    les di,Dword ptr [bp+08h]
L16ED:
    mov word ptr [bp-04h],di
L16F0:
    mov word ptr [bp-02h],es
L16F3:
    mov word ptr cs:S04A4,03h
L16FA:
    lds si,Dword ptr [bp-04h]
L16FD:
    mov ax,word ptr [si+014h]
L1700:
    push bx
L1701:
    push cx
L1702:
    mov bx,ds
L1704:
    xor cx,cx
L1706:
    shl bx,1
L1708:
    rcl cx,1
L170A:
    shl bx,1
L170C:
    rcl cx,1
L170E:
    shl bx,1
L1710:
    rcl cx,1
L1712:
    shl bx,1
L1714:
    rcl cx,1
L1716:
    add bx,si
L1718:
    adc cx,00h
L171B:
    add bx,ax
L171D:
    adc cx,00h
L1720:
    mov si,bx
L1722:
    and si,0Fh
L1725:
    shr cx,1
L1727:
    rcr bx,1
L1729:
    shr cx,1
L172B:
    rcr bx,1
L172D:
    shr cx,1
L172F:
    rcr bx,1
L1731:
    shr cx,1
L1733:
    rcr bx,1
L1735:
    mov ds,bx
L1737:
    pop cx
L1738:
    pop bx
L1739:
    mov word ptr cs:voc_current_block,si
L173E:
    mov word ptr cs:voc_current_block_segment,ds
L1743:
    cmp word ptr [bp+0Ch],0FFFFh
L1747:
    je L175E
L1749:
    call near ptr L0FBE
L174C:
    cmp ax,00h
L174F:
    je L1765
L1751:
    call near ptr L0FCD
L1754:
    mov si,ax
L1756:
    call near ptr L11A6
L1759:
    cmp si,word ptr [bp+0Ch]
L175C:
    jne L1749
L175E:
    mov word ptr cs:S04A4,00h
L1765:
    pop es
L1766:
    pop di
L1767:
    pop si
L1768:
    pop ds
L1769:
    mov sp,bp
L176B:
    pop bp
L176C:
    retf
; Built-in command 85h.
L176D:
_setup_subsystem_176d label byte
    push bp
L176E:
    mov bp,sp
L1770:
    sub sp,08h
L1773:
    push ds
L1774:
    push si
L1775:
    push di
L1776:
    push es
L1777:
    mov byte ptr [bp-06h],0FFh
L177B:
    les di,Dword ptr [bp+08h]
L177E:
    mov word ptr [bp-04h],di
L1781:
    mov word ptr [bp-02h],es
L1784:
    lds si,Dword ptr [bp-04h]
L1787:
    mov ax,word ptr [si+014h]
L178A:
    push bx
L178B:
    push cx
L178C:
    mov bx,ds
L178E:
    xor cx,cx
L1790:
    shl bx,1
L1792:
    rcl cx,1
L1794:
    shl bx,1
L1796:
    rcl cx,1
L1798:
    shl bx,1
L179A:
    rcl cx,1
L179C:
    shl bx,1
L179E:
    rcl cx,1
L17A0:
    add bx,si
L17A2:
    adc cx,00h
L17A5:
    add bx,ax
L17A7:
    adc cx,00h
L17AA:
    mov si,bx
L17AC:
    and si,0Fh
L17AF:
    shr cx,1
L17B1:
    rcr bx,1
L17B3:
    shr cx,1
L17B5:
    rcr bx,1
L17B7:
    shr cx,1
L17B9:
    rcr bx,1
L17BB:
    shr cx,1
L17BD:
    rcr bx,1
L17BF:
    mov ds,bx
L17C1:
    pop cx
L17C2:
    pop bx
L17C3:
    mov word ptr cs:voc_current_block,si
L17C8:
    mov word ptr cs:voc_current_block_segment,ds
L17CD:
    cmp word ptr [bp+0Ch],0FFFFh
L17D1:
    je L17E8
L17D3:
    call near ptr L0FBE
L17D6:
    cmp ax,00h
L17D9:
    je L184F
L17DB:
    call near ptr L0FCD
L17DE:
    mov si,ax
L17E0:
    call near ptr L11A6
L17E3:
    cmp si,word ptr [bp+0Ch]
L17E6:
    jne L17D3
L17E8:
    call near ptr L0FBE
L17EB:
    cmp ax,00h
L17EE:
    je L184F
L17F0:
    cmp ax,01h
L17F3:
    jne L1821
L17F5:
    lds si,Dword ptr cs:voc_current_block
L17FA:
    push word ptr [si+04h]
L17FD:
    call near ptr L0FE4
L1800:
    add sp,02h
L1803:
    mov word ptr [bp-08h],ax
L1806:
    mov al,byte ptr [si+05h]
L1809:
    and al,0Fh
L180B:
    mov byte ptr [bp-06h],al
L180E:
    mov ax,word ptr [si+01h]
L1811:
    mov dx,word ptr [si+03h]
L1814:
    mov dh,00h
L1816:
    sub ax,02h
L1819:
    sbb dx,00h
L181C:
    add si,06h
L181F:
    jmp short L1836
L1821:
    cmp ax,02h
L1824:
    jne L184A
L1826:
    lds si,Dword ptr cs:voc_current_block
L182B:
    mov ax,word ptr [si+01h]
L182E:
    mov dx,word ptr [si+03h]
L1831:
    mov dh,00h
L1833:
    add si,04h
L1836:
    cmp byte ptr [bp-06h],00h
L183A:
    jne L184A
L183C:
    push dx
L183D:
    push ax
L183E:
    push ds
L183F:
    push si
L1840:
    push word ptr [bp-08h]
L1843:
    push cs
L1844:
    call near ptr L101E
L1847:
    add sp,0Ah
L184A:
    call near ptr L11A6
L184D:
    jmp short L17E8
L184F:
    pop es
L1850:
    pop di
L1851:
    pop si
L1852:
    pop ds
L1853:
    mov sp,bp
L1855:
    pop bp
L1856:
    retf
; Built-in command 86h.
L1857:
_setup_subsystem_1857 label byte
    push bp
L1858:
    mov bp,sp
L185A:
    sub sp,04h
L185D:
    push ds
L185E:
    push si
L185F:
    push di
L1860:
    lds si,Dword ptr [bp+08h]
L1863:
    mov ax,word ptr [si+08h]
L1866:
    mov dx,word ptr [si+0Ah]
L1869:
    mov word ptr [bp-04h],ax
L186C:
    mov word ptr [bp-02h],dx
L186F:
    push word ptr [si+02h]
L1872:
    call near ptr L0FE4
L1875:
    add sp,02h
L1878:
    push word ptr [bp-02h]
L187B:
    push word ptr [bp-04h]
L187E:
    push word ptr [si+06h]
L1881:
    push word ptr [si+04h]
L1884:
    push ax
L1885:
    push cs
L1886:
    call near ptr L101E
L1889:
    add sp,0Ah
L188C:
    pop di
L188D:
    pop si
L188E:
    pop ds
L188F:
    mov sp,bp
L1891:
    pop bp
L1892:
    retf
; Built-in command 7Dh.
L1893:
_setup_subsystem_1893 label byte
    push bp
L1894:
    mov bp,sp
L1896:
    push ds
L1897:
    push si
L1898:
    push di
L1899:
    cmp word ptr cs:S04A2,00h
L189F:
    je L18C1
L18A1:
    cmp word ptr cs:S04A4,02h
L18A7:
    je L18D3
L18A9:
    call near ptr L1392
L18AC:
    cmp ax,0FFFFh
L18AF:
    je L18D3
L18B1:
    mov word ptr cs:S04A4,02h
L18B8:
    push ax
L18B9:
    call near ptr L13B9
L18BC:
    add sp,02h
L18BF:
    jmp short L18D3
L18C1:
    cmp word ptr cs:S04A4,00h
L18C7:
    jne L18D3
L18C9:
    mov word ptr cs:S04A4,02h
L18D0:
    call near ptr L1225
L18D3:
    pop di
L18D4:
    pop si
L18D5:
    pop ds
L18D6:
    pop bp
L18D7:
    retf
; Built-in command 7Ch.
L18D8:
_setup_subsystem_18d8 label byte
    push bp
L18D9:
    mov bp,sp
L18DB:
    push ds
L18DC:
    push si
L18DD:
    push di
L18DE:
    mov ax,word ptr cs:S04A4
L18E2:
    pop di
L18E3:
    pop si
L18E4:
    pop ds
L18E5:
    pop bp
L18E6:
    retf
    db 0 ; original final alignment byte, outside instruction coverage
SUBSYS_TEXT ends
end
