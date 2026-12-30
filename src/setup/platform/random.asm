; The random number generator and its seed.
;
; Segment 127C, 000E..0034. The same source as
; src/dune2/engine/time/random.asm.
;
; Main data: setup_recording_seed_b, three bytes. The recording of input
; (resources/recording.c) saves and sets it to get a repeatable sequence.
_DATA segment word public 'DATA'
extrn _setup_tick_parameter:word,_setup_palette_current:byte,_setup_recording_seed_b:word
_DATA ends
DGROUP group _DATA
RNG_TEXT segment byte public 'CODE'
assume cs:RNG_TEXT,ds:DGROUP
public _setup_palette_random_byte

; [127C:000E] unsigned far setup_palette_random_byte(void)
; Steps the generator, a shift register of 24 bits, and returns a number 0 to
; 255: byte 0 XOR byte 1 of the new state. It loads DGROUP itself, so it works
; with any DS; DS and SI are kept. The direction flag is not used. Nothing in
; the program calls it.
_setup_palette_random_byte proc far
    push   ds
    push   si
    mov    ax,_DATA
    mov    ds,ax
    mov    si,offset _setup_recording_seed_b

    ; The carry starts as bit 1 of byte 0 and goes up through bytes 2 and 1,
    ; which shift left.
    mov    al,byte ptr [si]
    shr    al,1
    shr    al,1                         ; carry = bit 1 of byte 0
    rcl    byte ptr [si+02h],1
    rcl    byte ptr [si+01h],1

    ; The new top bit of byte 0 is bit 0 of (byte 0 / 4) - byte 0, less 1 more
    ; if the bit that left byte 1 is 0. Byte 0 shifts right.
    cmc
    sbb    al,byte ptr [si]
    shr    al,1
    rcr    byte ptr [si],1
    mov    al,byte ptr [si]
    xor    al,byte ptr [si+01h]
    xor    ah,ah
    pop    si
    pop    ds
    retf
_setup_palette_random_byte endp
RNG_TEXT ends
end
