; MODULE 15 : WIN, LOSE, RESTART AND CLEAN EXIT
;#############################################################################

;-----------------------------------------------------------------------------
; KillHero
; Purpose : section 5.8 step 1: the hero dies. Enemies, clock and keys
;           freeze because we leave the PLAYING state.
; Inputs  : push cause (DEATH_BY_ENEMY or DEATH_BY_PIT)   ([bp+4])
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
KillHero:
        push    bp
        mov     bp, sp
        push    ax
        mov     al, [bp+4]
        mov     [death_cause], al
        mov     ax, STATE_DYING
        push    ax
        call    SetState
        mov     byte [hero_hp], 0
        mov     byte [hero_invuln_timer], 0
        mov     word [hero_vx], 0
        mov     word [hero_vy], 0
        mov     ax, SOUND_DIE
        push    ax
        call    PlaySound
        pop     ax
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; DyingState
; Purpose : death animation (about 1.5 s) with the jump picture: a short
;           stop, a hop of about 48 pixels, then a fall with gravity and no
;           collisions until he is below the screen. A pit death skips the
;           hop. Then lives - 1 and the next screen.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DyingState:
        push    ax
        push    bx
        inc     word [state_timer]
        cmp     byte [death_cause], DEATH_BY_PIT
        je      .fall
        cmp     word [state_timer], DEATH_PAUSE_FRAMES
        jb      .draw                   ; short freeze first
        jne     .fall
        mov     word [hero_vy], DEATH_HOP_SPEED
.fall:
        mov     ax, [hero_vy]
        add     ax, GRAVITY
        cmp     ax, MAX_FALL_SPEED
        jle     .speed_ok
        mov     ax, MAX_FALL_SPEED
.speed_ok:
        mov     [hero_vy], ax
        mov     bl, al
        mov     al, ah
        cbw
        add     [hero_y_frac], bl
        adc     [hero_y], ax
.draw:
        call    DrawWorld
        cmp     word [state_timer], DEATH_FRAMES
        jb      .done
        cmp     word [hero_y], SCREEN_HEIGHT
        jl      .done                   ; still on the screen: keep falling
        dec     word [lives]            ; step 3: lives - 1
        mov     ax, STATE_LIFE_LOST
        cmp     word [lives], 0
        jne     .next_state
        mov     ax, STATE_GAME_OVER     ; step 5: no lives left
.next_state:
        push    ax
        call    SetState
.done:
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; LifeLostState
; Purpose : shows the lives left for about 2 seconds, then restarts the
;           level (score and coins are kept).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
LifeLostState:
        push    ax
        inc     word [state_timer]
        call    DrawLifeLostScreen
        cmp     word [state_timer], LIFE_LOST_FRAMES
        jb      .done
        call    ResetLevel
        mov     ax, STATE_PLAYING
        push    ax
        call    SetState
.done:
        pop     ax
        ret


;-----------------------------------------------------------------------------
; StartWinSequence
; Purpose : section 5.11 step 1-2: the hero touched the pole. Clock and
;           keys stop (we leave PLAYING) and he snaps to the pole.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
StartWinSequence:
        push    ax
        mov     ax, STATE_WIN
        push    ax
        call    SetState
        mov     byte [win_phase], 0
        mov     word [hero_x], FLAG_POLE_COL*TILE_SIZE-8
        mov     byte [hero_x_frac], 0
        mov     word [hero_vx], 0
        mov     word [hero_vy], 0
        mov     byte [hero_on_ground], 0
        mov     byte [hero_facing], FACE_RIGHT
        mov     byte [hero_invuln_timer], 0
        mov     ax, SOUND_FLAG
        push    ax
        call    PlaySound
        pop     ax
        ret


;-----------------------------------------------------------------------------
; WinState
; Purpose : phase 0: slide down the pole with the flag (about 1 second)
;           phase 1: step off and walk to the castle door (about 1 second)
;           phase 2: a short wait, then the LEVEL COMPLETE screen
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
WinState:
        push    ax
        inc     word [state_timer]
        inc     word [frame_counter]    ; keeps the walking animation going
        call    UpdateEffects           ; let the flag points rise
        cmp     byte [win_phase], 1
        je      .walk
        ja      .wait

        ; ---- phase 0: slide ----
        cmp     word [flag_y], FLAG_BOTTOM_Y
        jge     .flag_down
        add     word [flag_y], 3
.flag_down:
        mov     ax, [hero_y]
        add     ax, [hero_height]       ; feet
        cmp     ax, POLE_BASE_TOP
        jge     .at_bottom
        add     word [hero_y], 3
        jmp     .draw
.at_bottom:
        mov     ax, POLE_BASE_TOP
        sub     ax, [hero_height]
        mov     [hero_y], ax            ; feet exactly on the base block
        cmp     word [state_timer], TICKS_PER_SECOND
        jb      .draw
        mov     byte [win_phase], 1     ; step off to the right of the pole
        mov     word [hero_x], (FLAG_POLE_COL+1)*TILE_SIZE
        mov     ax, GROUND_TOP
        sub     ax, [hero_height]
        mov     [hero_y], ax
        mov     byte [hero_on_ground], 1
        mov     word [hero_vx], 0x0100  ; only so the walking pose is shown
        jmp     .draw

        ; ---- phase 1: walk into the castle ----
.walk:
        inc     word [hero_x]
        cmp     word [hero_x], CASTLE_DOOR_X
        jl      .draw
        mov     byte [hero_hidden], 1
        mov     byte [win_phase], 2
        mov     word [state_timer], 0
        jmp     .draw

        ; ---- phase 2: wait a moment ----
.wait:
        cmp     word [state_timer], 20
        jb      .draw
        call    EnterLevelComplete
.draw:
        call    DrawWorld
        pop     ax
        ret


;-----------------------------------------------------------------------------
; EnterLevelComplete
; Purpose : section 5.11 step 4: time left x 50 (MUL) is added to the score
;           and the LEVEL COMPLETE screen starts.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
EnterLevelComplete:
        push    ax
        push    bx
        push    dx
        mov     ax, [score_lo]          ; remember the score before the bonus
        mov     [score_before_lo], ax
        mov     ax, [score_hi]
        mov     [score_before_hi], ax
        mov     ax, [time_left]
        mov     bx, TIME_BONUS_PER_SEC
        mul     bx                      ; DX:AX = time * 50 (fits in AX)
        mov     [time_bonus], ax
        push    ax
        call    AddScore
        mov     ax, STATE_LEVEL_DONE
        push    ax
        call    SetState
        pop     dx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; LevelDoneState / GameOverState
; Purpose : show the end screen until Enter is pressed, then go to the title.
;           (A finished level does not give a life.)
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
LevelDoneState:
        cmp     byte [key_pressed + KEY_ENTER], 0
        jne     .to_title
        call    DrawLevelDoneScreen
        ret
.to_title:
        call    GoToTitle
        ret

GameOverState:
        cmp     byte [key_pressed + KEY_ENTER], 0
        jne     .to_title
        call    DrawGameOverScreen
        ret
.to_title:
        call    GoToTitle
        ret


;-----------------------------------------------------------------------------
; NewGame
; Purpose : score 0, coins 0, lives 3, then a fresh level.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
NewGame:
        mov     word [score_lo], 0
        mov     word [score_hi], 0
        mov     word [coins], 0
        mov     word [lives], START_LIVES
        call    ResetLevel
        ret


;-----------------------------------------------------------------------------
; ResetLevel
; Purpose : everything that starts again after a lost life or a new game:
;           map (block move from the original), enemies, mushrooms, effects,
;           clock 300, camera 0, small hero at the start position.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
ResetLevel:
        push    ax
        push    cx
        push    di
        push    es
        call    ResetMap
        call    ResetEnemies
        push    ds
        pop     es
        xor     al, al
        cld
        mov     di, item_table          ; no mushrooms
        mov     cx, MAX_ITEMS*EN_SIZE
        rep     stosb
        mov     di, effect_table        ; no effects
        mov     cx, MAX_EFFECTS*FX_SIZE
        rep     stosb
        mov     word [time_left], LEVEL_TIME
        mov     word [clock_ticks], 0
        mov     word [camera_x], 0
        mov     word [flag_y], FLAG_TOP_Y
        mov     byte [win_phase], 0
        mov     byte [hero_hidden], 0
        mov     word [hero_x], HERO_START_X
        mov     byte [hero_x_frac], 0
        mov     word [hero_y], HERO_START_Y
        mov     byte [hero_y_frac], 0
        mov     word [hero_vx], 0
        mov     word [hero_vy], 0
        mov     word [hero_height], SMALL_HEIGHT
        mov     byte [hero_form], FORM_SMALL
        mov     byte [hero_hp], 1
        mov     byte [hero_facing], FACE_RIGHT
        mov     byte [hero_on_ground], 0
        mov     byte [hero_invuln_timer], 0
        mov     byte [hero_stomp_chain], 0
        pop     es
        pop     di
        pop     cx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; PlaySound  (bonus: sound effects)
; Purpose : starts a beep on the PC speaker. PIT channel 2 gets the tone
;           (port 43h mode, port 42h divisor) and bits 0-1 of port 61h switch
;           the speaker on. UpdateSound switches it off after a few frames.
; Inputs  : push sound number           ([bp+4], index into sound_table)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
PlaySound:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        mov     bx, [bp+4]
        shl     bx, 1
        shl     bx, 1                   ; 4 bytes per entry
        mov     al, 0xB6                ; channel 2, low then high byte, square wave
        out     0x43, al
        mov     ax, [sound_table + bx]
        out     0x42, al
        mov     al, ah
        out     0x42, al
        mov     al, [sound_table + bx + 2]
        mov     [sound_timer], al
        in      al, 0x61
        or      al, 00000011b           ; speaker on
        out     0x61, al
        pop     bx
        pop     ax
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; UpdateSound / SpeakerOff
; Purpose : counts the beep down once per frame and silences the speaker
;           (clear bits 0-1 of port 61h) when it is over.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
UpdateSound:
        cmp     byte [sound_timer], 0
        je      .done
        dec     byte [sound_timer]
        jnz     .done
        call    SpeakerOff
.done:
        ret

SpeakerOff:
        push    ax
        mov     byte [sound_timer], 0
        in      al, 0x61
        and     al, 11111100b
        out     0x61, al
        pop     ax
        ret

;=============================================================================
; END OF MARIO.ASM
;=============================================================================
