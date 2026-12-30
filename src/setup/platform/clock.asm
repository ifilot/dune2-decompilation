; The clock of the program: a timer callback that counts ticks for several
; purposes.
;
; Segment 128E, 0002..004D. The same source as
; src/dune2/engine/time/clock.asm; its counters are defined in
; globals/mouse.asm here.
;
; drivers/driver.c registers setup_clock_tick as a timer callback with a rate
; of 60 hertz. It is called far and keeps every register.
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

; [128E:0002] void far setup_128e_0002(void)
; Does nothing. Called at the start of the program (engine/lifecycle.c).
_setup_128e_0002 proc far
    retf
_setup_128e_0002 endp

; [128E:0003] void far setup_128e_0003(void)
; Does nothing. Called at the end of the program (engine/lifecycle.c).
_setup_128e_0003 proc far
    retf
_setup_128e_0003 endp

; [128E:0004] void far setup_clock_tick(void)
; Count one tick. As a timer callback it runs inside the timer interrupt. It
; keeps all registers, but not the flags.
_setup_clock_tick proc far
    push ds
    push ax
    mov ax,_DATA
    mov ds,ax

    ; The two clocks that can be stopped. Each shift moves the next flag bit
    ; into the carry.
    mov ax,_setup_clock_flags
    shr ax,1                            ; bit 0: the clock of the screen
    jnc clock_phase_b
    add word ptr _setup_clock_phase_a,1
    adc word ptr _setup_clock_phase_a+2,0
clock_phase_b:
    shr ax,1                            ; bit 1: the clock of the game
    jnc clock_unconditional
    add word ptr _setup_clock_phase_b,1
    adc word ptr _setup_clock_phase_b+2,0
clock_unconditional:
    ; The clocks that always run.
    inc _setup_clock_short_ticks
    add word ptr _setup_palette_ticks,1
    adc word ptr _setup_palette_ticks+2,0

    ; The countdown stops at 0.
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
