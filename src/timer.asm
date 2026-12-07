; MODULE 8 : TIMER AND GAME CLOCK
;#############################################################################
; The PC timer chip (PIT) normally interrupts 18.2 times a second. We make it
; tick 30 times a second (port 43h / 40h), so the game runs at a steady
; 30 frames per second on any PC. The BIOS clock must still see 18.2 ticks a
; second, so we only chain to the old handler when our running total of
; divisors passes 65536 (exactly what the original divisor of 65536 would do).

;-----------------------------------------------------------------------------
; InstallTimerHandler
; Purpose : saves the old INT 8 vector, installs TimerISR and speeds the PIT
;           up to 30 Hz.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
InstallTimerHandler:
        push    ax
        push    bx
        push    dx
        push    es
        mov     ax, 0x3508              ; get vector of interrupt 8
        int     0x21
        mov     [old_timer_isr], bx
        mov     [old_timer_isr+2], es
        mov     dx, TimerISR
        mov     ax, 0x2508              ; set vector of interrupt 8
        int     0x21
        cli                             ; no interrupts while programming the PIT
        mov     al, 0x36                ; channel 0, low byte then high byte, mode 3
        out     0x43, al
        mov     ax, PIT_DIVISOR
        out     0x40, al                ; low byte
        mov     al, ah
        out     0x40, al                ; high byte
        sti
        pop     es
        pop     dx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; RestoreTimerHandler
; Purpose : puts the PIT back to 18.2 Hz (divisor 0 means 65536) and gives
;           INT 8 back to the BIOS.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
RestoreTimerHandler:
        push    ax
        push    dx
        push    ds
        cli
        mov     al, 0x36
        out     0x43, al
        xor     al, al
        out     0x40, al
        out     0x40, al
        sti
        mov     dx, [old_timer_isr]
        mov     ax, [old_timer_isr+2]
        mov     ds, ax
        mov     ax, 0x2508
        int     0x21
        pop     ds
        pop     dx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; TimerISR  (hardware interrupt 8, 30 times a second)
; Purpose : counts ticks for the game. About 18 times a second it chains to
;           the original BIOS handler (which sends the EOI itself); otherwise
;           it sends the EOI and returns.
; Changes : nothing (registers and flags are restored)
;-----------------------------------------------------------------------------
TimerISR:
        push    ax
        push    ds
        mov     ax, cs
        mov     ds, ax
        inc     word [timer_ticks]
        add     word [bios_tick_acc], PIT_DIVISOR
        jc      .chain                  ; passed 65536: BIOS clock's turn
        mov     al, 0x20
        out     0x20, al                ; End Of Interrupt
        pop     ds
        pop     ax
        iret
.chain:
        pop     ds
        pop     ax
        jmp     far [cs:old_timer_isr]  ; old handler will IRET for us


;-----------------------------------------------------------------------------
; WaitForTick
; Purpose : frame step 1. Waits until the timer interrupt changes
;           timer_ticks, so every frame starts on a new tick (no delay loops).
; Inputs  : none
; Outputs : elapsed_ticks = ticks since the last frame (usually 1)
; Changes : nothing
;-----------------------------------------------------------------------------
WaitForTick:
        push    ax
.wait:
        mov     ax, [timer_ticks]
        cmp     ax, [last_tick]
        je      .wait
        sub     ax, [last_tick]
        cmp     ax, 5
        jbe     .store
        mov     ax, 5                   ; after a long stop do not jump ahead
.store:
        mov     [elapsed_ticks], ax
        mov     ax, [timer_ticks]
        mov     [last_tick], ax
        pop     ax
        ret


;-----------------------------------------------------------------------------
; UpdateClock
; Purpose : frame step 6. Every 30 timer ticks one second is taken off the
;           clock, and the invulnerability timer counts down every frame.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
UpdateClock:
        push    ax
        mov     ax, [elapsed_ticks]
        add     [clock_ticks], ax
.second:
        cmp     word [clock_ticks], TICKS_PER_SECOND
        jb      .invulnerable
        sub     word [clock_ticks], TICKS_PER_SECOND
        cmp     word [time_left], 0
        je      .second
        dec     word [time_left]
        jmp     .second
.invulnerable:
        cmp     byte [hero_invuln_timer], 0
        je      .done
        dec     byte [hero_invuln_timer]
.done:
        pop     ax
        ret


;#############################################################################
