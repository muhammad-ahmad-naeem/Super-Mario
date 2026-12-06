; MODULE 7 : KEYBOARD INTERRUPT HANDLER
;#############################################################################

;-----------------------------------------------------------------------------
; InstallKeyboardHandler
; Purpose : saves the old INT 9 vector (INT 21h, AH = 35h) and puts our own
;           KeyboardISR in its place (INT 21h, AH = 25h).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
InstallKeyboardHandler:
        push    ax
        push    bx
        push    dx
        push    es
        mov     ax, 0x3509              ; get vector of interrupt 9
        int     0x21                    ; -> ES:BX
        mov     [old_keyboard_isr], bx
        mov     [old_keyboard_isr+2], es
        mov     dx, KeyboardISR         ; DS:DX = our handler
        mov     ax, 0x2509              ; set vector of interrupt 9
        int     0x21
        pop     es
        pop     dx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; RestoreKeyboardHandler
; Purpose : gives INT 9 back to the BIOS so DOS can read the keyboard again.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
RestoreKeyboardHandler:
        push    ax
        push    dx
        push    ds
        mov     dx, [old_keyboard_isr]
        mov     ax, [old_keyboard_isr+2]
        mov     ds, ax                  ; DS:DX = old handler
        mov     ax, 0x2509
        int     0x21
        pop     ds
        pop     dx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; KeyboardISR  (hardware interrupt 9, runs on every key press and release)
; Purpose : reads the scan code from port 60h and updates the key tables.
;           * E0h is only a prefix sent before arrow keys: remember it, ignore it
;           * bit 7 set = key released, bit 7 clear = key pressed
;           * key_state[code]   = 1 while held, so several keys work together
;           * key_pressed[code] = 1 once per new press (menus, jump, pause)
;           Then it sends End Of Interrupt (20h to port 20h) and returns
;           with IRET.
; Changes : nothing (it saves what it uses)
;-----------------------------------------------------------------------------
KeyboardISR:
        push    ax
        push    bx
        push    ds
        mov     ax, cs
        mov     ds, ax                  ; we can be called from anywhere
        in      al, 0x60                ; scan code from the keyboard
        cmp     al, 0xE0
        jne     .not_prefix
        mov     byte [key_extended], 1
        jmp     .finish
.not_prefix:
        mov     bl, al
        and     bl, 0x7F                ; scan code without the release bit
        xor     bh, bh                  ; BX = index into the tables
        cmp     byte [key_extended], 0
        je      .normal_key
        mov     byte [key_extended], 0
        cmp     bl, KEY_LSHIFT          ; E0 2A is a "fake shift" some
        je      .finish                 ; keyboards send with arrows: ignore it
.normal_key:
        test    al, 0x80
        jnz     .released
        cmp     byte [key_state + bx], 0
        jne     .still_held             ; auto-repeat: not a new press
        mov     byte [key_pressed + bx], 1
.still_held:
        mov     byte [key_state + bx], 1
        jmp     .finish
.released:
        mov     byte [key_state + bx], 0
.finish:
        mov     al, 0x20
        out     0x20, al                ; End Of Interrupt to the PIC
        pop     ds
        pop     bx
        pop     ax
        iret


;-----------------------------------------------------------------------------
; ClearKeyPresses
; Purpose : forgets all "pressed" events (used when the state changes, so an
;           old Enter or P does not leak into the next screen). REP STOSB.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
ClearKeyPresses:
        push    ax
        push    cx
        push    di
        push    es
        push    ds
        pop     es
        mov     di, key_pressed
        mov     cx, 128
        xor     al, al
        cld
        rep     stosb
        pop     es
        pop     di
        pop     cx
        pop     ax
        ret


;#############################################################################
