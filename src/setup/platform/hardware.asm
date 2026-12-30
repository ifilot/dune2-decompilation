; Three modules that were linked behind each other: which display adapters the
; machine has, the calls of the XMS driver (extended memory), and a look at
; two registers of the CRT controller.
;
; Segments 072F (0002..0154), 0746 (000A..0265) and 076C (0006..0033),
; hand-written assembly. Only the middle one is in DUNE2.EXE
; (src/dune2/engine/memory/xms.asm).
;
; Display adapters. setup_display_detect_raw calls a routine for each kind of
; adapter from the table setup_display_probe_table and puts the active one
; first. Nothing in the program calls it, so none of the tests is made; SETUP
; asks platform/video_detect.c. A result is two pairs of bytes, one for each
; adapter, the kind and what is connected to it; 0 is no adapter.
;   kind     1 MDA, 2 CGA, 3 EGA, 4 MCGA, 5 VGA, 80h Hercules, 81h Hercules
;            Plus, 82h Hercules InColor
;   display  1 monochrome, 2 colour (CGA), 3 colour (EGA), 4 monochrome and 5
;            colour of a PS/2
; These routines are near; DI = the address of the two pairs in DS, except for
; setup_display_detect_raw, and all registers but BP, SI and DI may change.
; GUESS: the meaning of the numbers is taken from the adapters the tests look
; for.
;
; XMS. One far routine for each service; the pool manager (memory/pool.c) is
; their user. The number in a name is that of the service in AH. The driver is
; found with setup_xms_init, which the others need to have been called. A
; service that answers AX = 0 is mostly reported through
; setup_pool_record_error with the error code of BL.
;   setup_xms_entry            far address of the driver
;   setup_xms_move_descriptor  the move descriptor of service 0Bh
;   setup_xms_handle_info      what service 0Eh gave: lock count, free handles,
;                              size in KB
;   setup_xms_umb_size, setup_xms_umb_segment
;                              segment and size of the upper memory block asked
;                              for last; the names are the wrong way round
_DATA segment word public 'DATA'
extrn _setup_xms_entry:byte
extrn _setup_xms_umb_size:byte
extrn _setup_xms_umb_segment:byte
extrn _setup_display_ega_table:byte
extrn _setup_display_combination_table:byte
extrn _setup_display_probe_table:byte
extrn _setup_xms_handle_info:byte
extrn _setup_xms_move_descriptor:byte
_DATA ends
DGROUP group _DATA
extrn _setup_pool_record_error:far
DISPLAY_TEXT segment byte public 'CODE'
assume cs:DISPLAY_TEXT,ds:DGROUP
public _setup_display_store,_setup_display_crtc_write_test,_setup_display_mono,_setup_display_order,_setup_display_detect_raw,_setup_display_combination,_setup_display_ega,_setup_display_cga

; [072F:0002] near: AX = a pair, kind in AL and display in AH. Puts it in the
; first of the two places that is free, else over the second. BX is changed.
_setup_display_store:
L0002:
    lea bx,[di]
L0004:
    cmp byte ptr [bx],00h
L0007:
    je L000C
L0009:
    lea bx,[di+02h]
L000C:
    mov word ptr [bx],ax
L000E:
    ret

; [072F:000F] near: DX = the index port of a CRT controller, 3B4h or 3D4h.
; Writes 66h to register 0Fh, the low byte of the cursor address, waits, and
; reads it back. Carry set when it is not there. The old value is put back.
_setup_display_crtc_write_test:
L000F:
    mov al,0fh
L0011:
    out dx,al
L0012:
    inc dx
L0013:
    in al,dx
L0014:
    mov ah,al
L0016:
    mov al,066h
L0018:
    out dx,al
L0019:
    mov cx,0100h
L001C:
    loop L001C
L001E:
    in al,dx
L001F:
    xchg ah,al
L0021:
    out dx,al
L0022:
    cmp ah,066h
L0025:
    je L0028
L0027:
    stc
L0028:
    ret

; [072F:0029] near: a monochrome adapter at 3B4h? Bit 7 of its status port
; changes on a Hercules card; bits 4 to 6 then tell the models apart. When it
; does not change in 32768 readings the adapter is an MDA.
_setup_display_mono:
L0029:
    mov dx,03b4h
L002C:
    call L000F
L002F:
    jb L0067
L0031:
    mov dl,0bah
L0033:
    in al,dx
L0034:
    and al,080h
L0036:
    mov ah,al
L0038:
    mov cx,08000h
L003B:
    in al,dx
L003C:
    and al,080h
L003E:
    cmp ah,al
L0040:
    loope L003B
L0042:
    jne L004D
L0044:
    mov al,01h
L0046:
    mov ah,01h
L0048:
    call L0002
L004B:
    jmp short L0067
L004D:
    in al,dx
L004E:
    mov dl,al
L0050:
    mov ah,01h
L0052:
    mov al,080h
L0054:
    and dl,070h
L0057:
    je L0064
L0059:
    mov al,081h
L005B:
    cmp dl,010h
L005E:
    je L0064
L0060:
    mov al,082h
L0062:
    mov ah,03h
L0064:
    call L0002
L0067:
    ret

; [072F:0068] near: with two adapters, neither of them an MCGA or VGA, put the
; active one first. The BIOS video mode is 7 (or 15) when the monochrome
; display is active.
_setup_display_order:
L0068:
    cmp word ptr [di+02h],00h
L006C:
    je L0098
L006E:
    cmp byte ptr [di],04h
L0071:
    jge L0098
L0073:
    cmp byte ptr [di+02h],04h
L0077:
    jge L0098
L0079:
    mov ah,0fh
L007B:
    int 010h
L007D:
    and al,07h
L007F:
    cmp al,07h
L0081:
    je L008B
L0083:
    cmp byte ptr [di+01h],01h
L0087:
    jne L0098
L0089:
    jmp short L0091
L008B:
    cmp byte ptr [di+01h],01h
L008F:
    je L0098
L0091:
    mov ax,word ptr [di]
L0093:
    xchg word ptr [di+02h],ax
L0096:
    mov word ptr [di],ax
L0098:
    ret

; [072F:0099] Fill the two pairs at the address in the argument. Each entry of
; the table is a byte, 0 when the test is to be left out, and the offset of
; its routine; a test may switch off those behind it. Nothing in the program
; calls it.
;
; DEFECT: it returns far but takes its argument from [bp+4], the place in a
; near routine. After a far call that word is the segment of the caller.
_setup_display_detect_raw:
L0099:
    push bp
L009A:
    mov bp,sp
L009C:
    push di
L009D:
    push ds
L009E:
    push si
L009F:
    mov di,word ptr [bp+04h]
L00A2:
    mov word ptr [di],00h
L00A6:
    mov word ptr [di+02h],00h
L00AB:
    mov cx,04h
L00AE:
    mov si,offset _setup_display_probe_table
L00B1:
    lodsb
L00B2:
    test al,al
L00B4:
    lodsw
L00B5:
    je L00BD
L00B7:
    push si
L00B8:
    push cx
L00B9:
    call ax
L00BB:
    pop cx
L00BC:
    pop si
L00BD:
    loop L00B1
L00BF:
    call L0068
L00C2:
    pop si
L00C3:
    pop ds
L00C4:
    pop di
L00C5:
    mov sp,bp
L00C7:
    pop bp
L00C8:
    retf

; [072F:00C9] near: ask the BIOS of a VGA or MCGA for its display combination
; (service 1A00h). The codes of the active and the other display become pairs
; by the table setup_display_combination_table, and the other tests are
; switched off. When one of the two is an MDA its pair is taken out again and
; the monochrome test is left on, because it can tell a Hercules card from it.
_setup_display_combination:
L00C9:
    mov ax,01a00h
L00CC:
    int 010h
L00CE:
    cmp al,01ah
L00D0:
    jne L0118
L00D2:
    mov cx,bx
L00D4:
    xor bh,bh
L00D6:
    or ch,ch
L00D8:
    je L00E9
L00DA:
    mov bl,ch
L00DC:
    add bx,bx
L00DE:
    mov ax,word ptr [_setup_display_combination_table+bx]
L00E2:
    mov word ptr [di+02h],ax
L00E5:
    mov bl,cl
L00E7:
    xor bh,bh
L00E9:
    add bx,bx
L00EB:
    mov ax,word ptr [_setup_display_combination_table+bx]
L00EF:
    mov word ptr [di],ax
L00F1:
    mov byte ptr _setup_display_probe_table+6,00h
L00F6:
    mov byte ptr _setup_display_probe_table+3,00h
L00FB:
    mov byte ptr _setup_display_probe_table+9,00h
L0100:
    lea bx,[di]
L0102:
    cmp byte ptr [bx],01h
L0105:
    je L010F
L0107:
    lea bx,[di+02h]
L010A:
    cmp byte ptr [bx],01h
L010D:
    jne L0118
L010F:
    mov word ptr [bx],00h
L0113:
    mov byte ptr _setup_display_probe_table+9,01h
L0118:
    ret

; [072F:0119] near: ask an EGA BIOS for its switches (service 12h, BL = 10h).
; BL comes back unchanged when there is none. The switches give the kind of
; display through setup_display_ega_table; the test for the adapter that
; cannot be there besides is switched off: the monochrome one when the EGA has
; a monochrome display, else the CGA.
_setup_display_ega:
L0119:
    mov bl,010h
L011B:
    mov ah,012h
L011D:
    int 010h
L011F:
    cmp bl,010h
L0122:
    je L0144
L0124:
    mov al,cl
L0126:
    shr al,1
L0128:
    mov bx,offset _setup_display_ega_table
L012B:
    xlat
L012C:
    mov ah,al
L012E:
    mov al,03h
L0130:
    call L0002
L0133:
    cmp ah,01h
L0136:
    je L013F
L0138:
    mov byte ptr _setup_display_probe_table+6,00h
L013D:
    jmp short L0144
L013F:
    mov byte ptr _setup_display_probe_table+9,00h
L0144:
    ret

; [072F:0145] near: a CRT controller at 3D4h is taken for a CGA.
_setup_display_cga:
L0145:
    mov dx,03d4h
L0148:
    call L000F
L014B:
    jb L0154
L014D:
    mov al,02h
L014F:
    mov ah,02h
L0151:
    call L0002
L0154:
    ret
DISPLAY_TEXT ends
XMS_TEXT segment byte public 'CODE'
assume cs:XMS_TEXT,ds:DGROUP
public _setup_xms_init,_setup_xms_00,_setup_xms_08,_setup_xms_09,_setup_xms_0b,_setup_xms_0a,_setup_xms_01,_setup_xms_02,_setup_xms_03,_setup_xms_04,_setup_xms_05,_setup_xms_06,_setup_xms_07,_setup_xms_0c,_setup_xms_0d,_setup_xms_0e,_setup_xms_0f,_setup_xms_10,_setup_xms_11

; [0746:000A] void far *setup_xms_init(void)
; Asks interrupt 2Fh for the driver, stores its far address in setup_xms_entry
; and returns it; 0 when there is no driver.
_setup_xms_init:
L017A:
    push bx
L017B:
    push es
L017C:
    mov ax,04300h
L017F:
    int 02fh
L0181:
    cmp al,080h
L0183:
    jne L0190
L0185:
    mov ax,04310h
L0188:
    int 02fh
L018A:
    mov ax,bx
L018C:
    mov dx,es
L018E:
    jmp short L0194
L0190:
    xor ax,ax
L0192:
    xor dx,dx
L0194:
    mov word ptr _setup_xms_entry,ax
L0197:
    mov word ptr _setup_xms_entry+2,dx
L019B:
    pop es
L019C:
    pop bx
L019D:
    retf

; [0746:002E] unsigned far setup_xms_00(void)
; Returns the version number of the XMS specification that the driver follows,
; 0 after a failure. Nothing in the program calls it.
_setup_xms_00:
L019E:
    push bx
L019F:
    push dx
L01A0:
    mov ax,00h
L01A3:
    call Dword ptr _setup_xms_entry
L01A7:
    cmp ax,00h
L01AA:
    jne L01B7
L01AC:
    xor bh,bh
L01AE:
    push bx
L01AF:
    call _setup_pool_record_error
L01B4:
    pop bx
L01B5:
    xor ax,ax
L01B7:
    pop dx
L01B8:
    pop bx
L01B9:
    retf

; [0746:004A] unsigned far setup_xms_08(int total)
; Returns the free extended memory in KB: the largest block for total = 0,
; else the sum of all.
; ORIGINAL: after a failure with total not 0, AX is still loaded from DX, so
; the result need not be 0.
_setup_xms_08:
L01BA:
    push bp
L01BB:
    mov bp,sp
L01BD:
    push bx
L01BE:
    push dx
L01BF:
    mov ax,word ptr [bp+06h]
L01C2:
    mov ah,08h
L01C4:
    call Dword ptr _setup_xms_entry
L01C8:
    cmp ax,00h
L01CB:
    jne L01D8
L01CD:
    xor bh,bh
L01CF:
    push bx
L01D0:
    call _setup_pool_record_error
L01D5:
    pop bx
L01D6:
    xor ax,ax
L01D8:
    cmp word ptr [bp+06h],00h
L01DC:
    je L01E0
L01DE:
    mov ax,dx
L01E0:
    pop dx
L01E1:
    pop bx
L01E2:
    pop bp
L01E3:
    retf

; [0746:0074] unsigned far setup_xms_09(unsigned kilobytes)
; Allocates a block of extended memory and returns its handle, 0 after a
; failure.
; DEFECT: the handle in DX is tested, not the status in AX, which is
; overwritten first. After a failure the result is what the driver left in DX.
_setup_xms_09:
L01E4:
    push bp
L01E5:
    mov bp,sp
L01E7:
    push bx
L01E8:
    push dx
L01E9:
    mov dx,word ptr [bp+06h]
L01EC:
    mov ah,09h
L01EE:
    call Dword ptr _setup_xms_entry
L01F2:
    mov ax,dx
L01F4:
    cmp ax,00h
L01F7:
    jne L0204
L01F9:
    xor bh,bh
L01FB:
    push bx
L01FC:
    call _setup_pool_record_error
L0201:
    pop bx
L0202:
    xor ax,ax
L0204:
    pop dx
L0205:
    pop bx
L0206:
    pop bp
L0207:
    retf

; [0746:0098] int far setup_xms_0b(void)
; Copies a block as described by setup_xms_move_descriptor (length, then
; handle and offset of the source and of the destination). Returns 1, or 0
; after a failure.
_setup_xms_0b:
L0208:
    push bx
L0209:
    push dx
L020A:
    push ds
L020B:
    push si
L020C:
    push ds
L020D:
    mov ax,seg _setup_xms_move_descriptor
L0210:
    mov ds,ax
L0212:
    mov si,offset _setup_xms_move_descriptor
L0215:
    mov ah,0bh
L0217:
    call Dword ptr _setup_xms_entry
L021B:
    pop ds
L021C:
    cmp ax,00h
L021F:
    jne L022C
L0221:
    xor bh,bh
L0223:
    push bx
L0224:
    call _setup_pool_record_error
L0229:
    pop bx
L022A:
    xor ax,ax
L022C:
    pop si
L022D:
    pop ds
L022E:
    pop dx
L022F:
    pop bx
L0230:
    retf

; [0746:00C1] int far setup_xms_0a(unsigned handle)
; Frees a block of extended memory. Returns 1, or 0 after a failure.
_setup_xms_0a:
L0231:
    push bp
L0232:
    mov bp,sp
L0234:
    push bx
L0235:
    push dx
L0236:
    mov dx,word ptr [bp+06h]
L0239:
    mov ah,0ah
L023B:
    call Dword ptr _setup_xms_entry
L023F:
    cmp ax,00h
L0242:
    jne L024F
L0244:
    xor bh,bh
L0246:
    push bx
L0247:
    call _setup_pool_record_error
L024C:
    pop bx
L024D:
    xor ax,ax
L024F:
    pop dx
L0250:
    pop bx
L0251:
    pop bp
L0252:
    retf

; [0746:00E3] int far setup_xms_01(void)
; Asks for the high memory area. Returns 1 when it was given, else 0; a
; refusal is not reported.
_setup_xms_01:
L0253:
    push bx
L0254:
    push dx
L0255:
    mov dx,0ffffh
L0258:
    mov ah,01h
L025A:
    call Dword ptr _setup_xms_entry
L025E:
    pop dx
L025F:
    pop bx
L0260:
    retf

; [0746:00F1] int far setup_xms_02(void)
; Gives the high memory area back. Returns 1, or 0 after a failure.
_setup_xms_02:
L0261:
    push bx
L0262:
    push dx
L0263:
    mov ah,02h
L0265:
    call Dword ptr _setup_xms_entry
L0269:
    cmp ax,00h
L026C:
    jne L0279
L026E:
    xor bh,bh
L0270:
    push bx
L0271:
    call _setup_pool_record_error
L0276:
    pop bx
L0277:
    xor ax,ax
L0279:
    pop dx
L027A:
    pop bx
L027B:
    retf

; [0746:010C] int far setup_xms_03(void)
; Switches address line 20 on, for the whole system. Returns 1, or 0 after a
; failure.
_setup_xms_03:
L027C:
    push bx
L027D:
    push dx
L027E:
    mov ah,03h
L0280:
    call Dword ptr _setup_xms_entry
L0284:
    cmp ax,00h
L0287:
    jne L0294
L0289:
    xor bh,bh
L028B:
    push bx
L028C:
    call _setup_pool_record_error
L0291:
    pop bx
L0292:
    xor ax,ax
L0294:
    pop dx
L0295:
    pop bx
L0296:
    retf

; [0746:0127] int far setup_xms_04(void)
; Takes back the global enable of address line 20. Returns 1, or 0 after a
; failure.
_setup_xms_04:
L0297:
    push bx
L0298:
    push dx
L0299:
    mov ah,04h
L029B:
    call Dword ptr _setup_xms_entry
L029F:
    cmp ax,00h
L02A2:
    jne L02AF
L02A4:
    xor bh,bh
L02A6:
    push bx
L02A7:
    call _setup_pool_record_error
L02AC:
    pop bx
L02AD:
    xor ax,ax
L02AF:
    pop dx
L02B0:
    pop bx
L02B1:
    retf

; [0746:0142] int far setup_xms_05(void)
; Switches address line 20 on for this program. Returns 1, or 0 after a
; failure. Nothing in the program calls it.
_setup_xms_05:
L02B2:
    push bx
L02B3:
    push dx
L02B4:
    mov ah,05h
L02B6:
    call Dword ptr _setup_xms_entry
L02BA:
    cmp ax,00h
L02BD:
    jne L02CA
L02BF:
    xor bh,bh
L02C1:
    push bx
L02C2:
    call _setup_pool_record_error
L02C7:
    pop bx
L02C8:
    xor ax,ax
L02CA:
    pop dx
L02CB:
    pop bx
L02CC:
    retf

; [0746:015D] int far setup_xms_06(void)
; Takes back the local enable of address line 20. Returns 1, or 0 after a
; failure. Nothing in the program calls it.
_setup_xms_06:
L02CD:
    push bx
L02CE:
    push dx
L02CF:
    mov ah,06h
L02D1:
    call Dword ptr _setup_xms_entry
L02D5:
    cmp ax,00h
L02D8:
    jne L02E5
L02DA:
    xor bh,bh
L02DC:
    push bx
L02DD:
    call _setup_pool_record_error
L02E2:
    pop bx
L02E3:
    xor ax,ax
L02E5:
    pop dx
L02E6:
    pop bx
L02E7:
    retf

; [0746:0178] int far setup_xms_07(void)
; Returns 1 when address line 20 is on, else 0.
_setup_xms_07:
L02E8:
    push bx
L02E9:
    push dx
L02EA:
    mov ah,07h
L02EC:
    call Dword ptr _setup_xms_entry
L02F0:
    pop dx
L02F1:
    pop bx
L02F2:
    retf

; [0746:0183] unsigned long far setup_xms_0c(unsigned handle)
; Locks a block and gives its linear address: the service sets DX:BX, the
; routine copies BX to AX and leaves DX as the service set it. Nothing in the
; program calls it.
; DEFECT: after a failure AX is cleared and then loaded from BX all the same,
; so the low word is the error code and not 0.
_setup_xms_0c:
L02F3:
    push bp
L02F4:
    mov bp,sp
L02F6:
    push bx
L02F7:
    mov dx,word ptr [bp+06h]
L02FA:
    mov ah,0ch
L02FC:
    call Dword ptr _setup_xms_entry
L0300:
    cmp ax,00h
L0303:
    jne L0310
L0305:
    xor bh,bh
L0307:
    push bx
L0308:
    call _setup_pool_record_error
L030D:
    pop bx
L030E:
    xor ax,ax
L0310:
    mov ax,bx
L0312:
    pop bx
L0313:
    pop bp
L0314:
    retf

; [0746:01A5] int far setup_xms_0d(unsigned handle)
; Unlocks a block. Returns 1, or 0 after a failure. Nothing in the program
; calls it.
_setup_xms_0d:
L0315:
    push bp
L0316:
    mov bp,sp
L0318:
    push bx
L0319:
    push dx
L031A:
    mov dx,word ptr [bp+06h]
L031D:
    mov ah,0dh
L031F:
    call Dword ptr _setup_xms_entry
L0323:
    cmp ax,00h
L0326:
    jne L0333
L0328:
    xor bh,bh
L032A:
    push bx
L032B:
    call _setup_pool_record_error
L0330:
    pop bx
L0331:
    xor ax,ax
L0333:
    pop dx
L0334:
    pop bx
L0335:
    pop bp
L0336:
    retf

; [0746:01C7] int far setup_xms_0e(unsigned handle)
; Stores lock count, number of free handles and size in KB of a block in
; setup_xms_handle_info. Returns 1, or 0 after a failure. Nothing in the
; program calls it.
; ORIGINAL: the three values are stored after a failure too.
_setup_xms_0e:
L0337:
    push bp
L0338:
    mov bp,sp
L033A:
    push bx
L033B:
    push dx
L033C:
    mov dx,word ptr [bp+06h]
L033F:
    mov ah,0eh
L0341:
    call Dword ptr _setup_xms_entry
L0345:
    cmp ax,00h
L0348:
    jne L0355
L034A:
    xor bh,bh
L034C:
    push bx
L034D:
    call _setup_pool_record_error
L0352:
    pop bx
L0353:
    xor ax,ax
L0355:
    mov byte ptr _setup_xms_handle_info,bh
L0359:
    mov byte ptr _setup_xms_handle_info+1,bl
L035D:
    mov word ptr _setup_xms_handle_info+2,dx
L0361:
    pop dx
L0362:
    pop bx
L0363:
    pop bp
L0364:
    retf

; [0746:01F5] int far setup_xms_0f(unsigned kilobytes, unsigned handle)
; Changes the size of a block. Returns 1, or 0 after a failure. Nothing in the
; program calls it.
_setup_xms_0f:
L0365:
    push bp
L0366:
    mov bp,sp
L0368:
    push bx
L0369:
    push dx
L036A:
    mov bx,word ptr [bp+06h]
L036D:
    mov dx,word ptr [bp+08h]
L0370:
    mov ah,0fh
L0372:
    call Dword ptr _setup_xms_entry
L0376:
    cmp ax,00h
L0379:
    jne L0386
L037B:
    xor bh,bh
L037D:
    push bx
L037E:
    call _setup_pool_record_error
L0383:
    pop bx
L0384:
    xor ax,ax
L0386:
    pop dx
L0387:
    pop bx
L0388:
    pop bp
L0389:
    retf

; [0746:021A] int far setup_xms_10(unsigned paragraphs)
; Asks for a block of upper memory and stores what the driver gives: the
; segment (BX) in setup_xms_umb_size and the size (DX) in
; setup_xms_umb_segment, after a failure as well. Returns 1, or 0 after a
; failure. Nothing in the program calls it.
_setup_xms_10:
L038A:
    push bp
L038B:
    mov bp,sp
L038D:
    push bx
L038E:
    push dx
L038F:
    mov dx,word ptr [bp+06h]
L0392:
    mov ah,010h
L0394:
    call Dword ptr _setup_xms_entry
L0398:
    mov word ptr _setup_xms_umb_segment,dx
L039C:
    mov word ptr _setup_xms_umb_size,bx
L03A0:
    cmp ax,00h
L03A3:
    jne L03B0
L03A5:
    xor bh,bh
L03A7:
    push bx
L03A8:
    call _setup_pool_record_error
L03AD:
    pop bx
L03AE:
    xor ax,ax
L03B0:
    pop dx
L03B1:
    pop bx
L03B2:
    pop bp
L03B3:
    retf

; [0746:0244] int far setup_xms_11(unsigned segment)
; Frees a block of upper memory. Returns 1, or 0 after a failure. Nothing in
; the program calls it.
_setup_xms_11:
L03B4:
    push bp
L03B5:
    mov bp,sp
L03B7:
    push bx
L03B8:
    push dx
L03B9:
    mov dx,word ptr [bp+06h]
L03BC:
    mov ah,011h
L03BE:
    call Dword ptr _setup_xms_entry
L03C2:
    cmp ax,00h
L03C5:
    jne L03D2
L03C7:
    xor bh,bh
L03C9:
    push bx
L03CA:
    call _setup_pool_record_error
L03CF:
    pop bx
L03D0:
    xor ax,ax
L03D2:
    pop dx
L03D3:
    pop bx
L03D4:
    pop bp
L03D5:
    retf
XMS_TEXT ends
CRTC_TEXT segment byte public 'CODE'
assume cs:CRTC_TEXT,ds:DGROUP
public _setup_hardware_crtc_probe

; [076C:0006] int far setup_hardware_crtc_probe(void)
; Returns 1 when registers 07h and 09h of the CRT controller at 3D4h hold 1Fh
; and 41h, the values of video mode 13h, else 0. The index register is put
; back. Interrupts are off meanwhile and on afterwards. Nothing in the program
; calls it.
_setup_hardware_crtc_probe:
L03D6:
    push bx
L03D7:
    push cx
L03D8:
    push dx
L03D9:
    mov bx,01h
L03DC:
    mov dx,03d4h
L03DF:
    cli
L03E0:
    in al,dx
L03E1:
    mov cl,al
L03E3:
    mov al,07h
L03E5:
    out dx,al
L03E6:
    inc dx
L03E7:
    in al,dx
L03E8:
    cmp al,01fh
L03EA:
    jne L03F6
L03EC:
    dec dx
L03ED:
    mov al,09h
L03EF:
    out dx,al
L03F0:
    inc dx
L03F1:
    in al,dx
L03F2:
    cmp al,041h
L03F4:
    je L03F9
L03F6:
    mov bx,00h
L03F9:
    dec dx
L03FA:
    mov al,cl
L03FC:
    out dx,al
L03FD:
    sti
L03FE:
    mov ax,bx
L0400:
    pop dx
L0401:
    pop cx
L0402:
    pop bx
L0403:
    retf
CRTC_TEXT ends
end
