; PART F - CODE
;=============================================================================

;#############################################################################
; MODULE 1 : PROGRAM START, MAIN LOOP AND CLEAN EXIT
;#############################################################################

start:
        cld                             ; string instructions count upwards
        call    SetupMemory             ; second segment for the frame buffer
        call    CopyBiosFont            ; our own copy of the 8x8 letters
        call    SetGraphicsMode         ; VGA mode 13h, 320 x 200
        call    SetPalette              ; load our colours
        call    PrepareHudLabels        ; draw the fixed HUD words once
        call    InstallKeyboardHandler  ; from now on INT 9 is ours
        call    InstallTimerHandler     ; and INT 8 too (30 ticks a second)
        call    GoToTitle

main_loop:
        call    WaitForTick             ; frame step 1: wait for a timer tick
        call    RunCurrentState         ; steps 2 to 9 (depends on the state)
        cmp     byte [game_state], STATE_EXIT
        je      .leave
        call    UpdateSound
        call    PresentFrame            ; step 10: frame buffer -> screen
        jmp     main_loop
.leave:
        call    ExitGame                ; does not come back


;-----------------------------------------------------------------------------
; RunCurrentState
; Purpose : calls the procedure of the current game state through the jump
;           table (state_table), indexed by the state number.
; Inputs  : none (reads game_state)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
RunCurrentState:
        push    bx
        mov     bl, [game_state]
        xor     bh, bh
        shl     bx, 1                   ; every table entry is one word
        call    [state_table + bx]      ; indexed indirect call
        pop     bx
        ret


;-----------------------------------------------------------------------------
; ExitGame
; Purpose : puts everything back the way DOS had it and ends the program:
;           speaker off, timer and keyboard vectors restored, frame buffer
;           memory freed, text mode, then INT 21h / AH = 4Ch.
; Inputs  : none
; Outputs : none (never returns)
;-----------------------------------------------------------------------------
ExitGame:
        call    SpeakerOff
        call    RestoreTimerHandler
        call    RestoreKeyboardHandler
        call    FreeFrameBuffer
        call    SetTextMode
        mov     dx, msg_goodbye
        mov     ah, 0x09                ; DOS: print a '$' ended string
        int     0x21
        mov     ax, 0x4C00              ; DOS: end program, return code 0
        int     0x21


;#############################################################################