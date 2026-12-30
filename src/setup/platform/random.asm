; Complete DAC/color-step/random unit, 126E:0000..0115.
; Palette ABI consumes only the far pointer, scanning all768 bytes.
; Changed ranges round to complete colors and emit at most258 bytes per edge.
; CLI protects transfer; PUSHF/POPF restores caller IF. DF remains clear.
; Step-color uses unsigned byte differences and returns AX0/1.
; RNG mutates exactly the three contiguous bytes15F2..15F4.
_DATA segment word public 'DATA'
extrn _setup_tick_parameter:word,_setup_palette_current:byte,_setup_recording_seed_b:word
_DATA ends
DGROUP group _DATA
RNG_TEXT segment byte public 'CODE'
assume cs:RNG_TEXT,ds:DGROUP
public _setup_palette_random_byte
_setup_palette_random_byte proc far
    push   ds
    push   si
    mov    ax,_DATA
    mov    ds,ax
    mov    si,offset _setup_recording_seed_b
    mov    al,byte ptr [si]
    shr    al,1
    shr    al,1
    rcl    byte ptr [si+02h],1
    rcl    byte ptr [si+01h],1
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
