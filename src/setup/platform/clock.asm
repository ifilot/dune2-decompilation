; Complete driver tick unit, 128E:0002..004E; two no-op lifecycle entries.
; Called through the driver's far callback ABI (RETF, not an interrupt IRET).
_DATA segment word public 'DATA'
extrn _setup_clock_flags:word
extrn _setup_clock_phase_a:dword
extrn _setup_clock_phase_b:dword
extrn _setup_clock_short_ticks:word
extrn _setup_palette_ticks:dword
extrn _setup_timer_countdown:dword
_DATA ends
DGROUP group _DATA
CLOCK_TEXT segment byte public 'CODE'
assume cs:CLOCK_TEXT,ds:DGROUP
public _setup_128e_0002,_setup_128e_0003,_setup_clock_tick
_setup_128e_0002 proc far
    retf
_setup_128e_0002 endp
_setup_128e_0003 proc far
    retf
_setup_128e_0003 endp
_setup_clock_tick proc far
    push ds
    push ax
    mov ax,_DATA
    mov ds,ax
    mov ax,_setup_clock_flags
    shr ax,1
    jnc clock_phase_b
    add word ptr _setup_clock_phase_a,1
    adc word ptr _setup_clock_phase_a+2,0
clock_phase_b:
    shr ax,1
    jnc clock_unconditional
    add word ptr _setup_clock_phase_b,1
    adc word ptr _setup_clock_phase_b+2,0
clock_unconditional:
    inc _setup_clock_short_ticks
    add word ptr _setup_palette_ticks,1
    adc word ptr _setup_palette_ticks+2,0
    mov ax,word ptr _setup_timer_countdown
    or ax,word ptr _setup_timer_countdown+2
    jz clock_finished
    sub word ptr _setup_timer_countdown,1
    sbb word ptr _setup_timer_countdown+2,0
clock_finished:
    pop ax
    pop ds
    retf
_setup_clock_tick endp
CLOCK_TEXT ends
end
