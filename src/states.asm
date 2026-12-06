
; MODULE 14 : GAME STATES, SCREENS AND MENUS
;#############################################################################
; The game is a state machine. game_state holds the state number and
; RunCurrentState jumps to its procedure through state_table.
;   TITLE       -> PLAYING (Enter on START) or EXIT (Enter on EXIT / Esc)
;   PLAYING     -> PAUSED (P), DYING (hero dies), WIN (flag), TITLE (Esc)
;   PAUSED      -> PLAYING (P) or TITLE (Esc)
;   DYING       -> LIFE LOST (lives left) or GAME OVER (no lives)
;   LIFE LOST   -> PLAYING after 2 seconds (level reset)
;   WIN         -> LEVEL COMPLETE after the slide and the walk
;   LEVEL DONE  -> TITLE (Enter)
;   GAME OVER   -> TITLE (Enter)
;   EXIT        -> back to DOS

;-----------------------------------------------------------------------------
; SetState
; Purpose : moves to a new state: resets the state timer and forgets old key
;           presses.
; Inputs  : push new state number       ([bp+4])
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
SetState:
        push    bp
        mov     bp, sp
        push    ax
        mov     al, [bp+4]
        mov     [game_state], al
        mov     word [state_timer], 0
        call    ClearKeyPresses
        pop     ax
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; GoToTitle
; Purpose : back to the title screen with START GAME highlighted.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
GoToTitle:
        push    ax
        call    SpeakerOff
        mov     byte [menu_choice], 0
        mov     ax, STATE_TITLE
        push    ax
        call    SetState
        pop     ax
        ret


;-----------------------------------------------------------------------------
; TitleState
; Purpose : Up/Down move the highlight, Enter chooses, Esc leaves the game,
;           T shows the colour and sprite test screen.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
TitleState:
        push    ax
        cmp     byte [key_pressed + KEY_UP], 0
        je      .not_up
        mov     byte [key_pressed + KEY_UP], 0
        mov     byte [menu_choice], 0
        mov     ax, SOUND_MENU
        push    ax
        call    PlaySound
.not_up:
        cmp     byte [key_pressed + KEY_DOWN], 0
        je      .not_down
        mov     byte [key_pressed + KEY_DOWN], 0
        mov     byte [menu_choice], 1
        mov     ax, SOUND_MENU
        push    ax
        call    PlaySound
.not_down:
        cmp     byte [key_pressed + KEY_ESC], 0
        jne     .exit
        cmp     byte [key_pressed + KEY_T], 0
        je      .not_test
        mov     ax, STATE_COLOUR_TEST
        push    ax
        call    SetState
        jmp     .draw
.not_test:
        cmp     byte [key_pressed + KEY_ENTER], 0
        je      .draw
        cmp     byte [menu_choice], 0
        jne     .exit
        call    NewGame                 ; START GAME
        mov     ax, STATE_PLAYING
        push    ax
        call    SetState
        call    DrawWorld
        jmp     .done
.exit:
        mov     ax, STATE_EXIT
        push    ax
        call    SetState
        jmp     .done
.draw:
        call    DrawTitleScreen
.done:
        pop     ax
        ret


;-----------------------------------------------------------------------------
; PlayingState
; Purpose : one frame of the game, in the order of section 5.13
;           (step 1 is WaitForTick and step 10 is PresentFrame, in main_loop).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
PlayingState:
        push    ax
        cmp     byte [key_pressed + KEY_ESC], 0
        je      .no_escape
        call    GoToTitle
        jmp     .done
.no_escape:
        cmp     byte [key_pressed + KEY_P], 0
        je      .no_pause
        mov     ax, STATE_PAUSED
        push    ax
        call    SetState
        call    SpeakerOff
        call    DrawWorld
        call    DrawPausedBox
        jmp     .done
.no_pause:
        inc     word [frame_counter]
        call    DebugKeys
        call    UpdateHero              ; 2 + 3: keys, speed, jump, move
        call    UpdateEnemies           ; 4: enemies, shells ...
        call    UpdateItems             ;    ... and mushrooms
        call    UpdateEffects
        call    ResolveHeroVsEnemies    ; 5: stomp, damage, kick ...
        cmp     byte [game_state], STATE_PLAYING
        jne     .draw                   ;    (he died: everything freezes)
        call    ResolveHeroVsItems      ;    ... collect mushrooms
        call    CollectMapCoins         ;    ... and coins
        call    UpdateClock             ; 6: clock and invulnerability
        call    CheckDeathAndFlag       ; 7: pit, time out, flag pole
        call    UpdateCamera            ; 8: camera
.draw:
        call    DrawWorld               ; 9: draw everything
.done:
        pop     ax
        ret


;-----------------------------------------------------------------------------
; PausedState
; Purpose : nothing moves and the clock stops; the picture stays with a
;           PAUSED box on it. P resumes, Esc goes to the title.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
PausedState:
        push    ax
        cmp     byte [key_pressed + KEY_ESC], 0
        je      .no_escape
        call    GoToTitle
        jmp     .done
.no_escape:
        cmp     byte [key_pressed + KEY_P], 0
        je      .still_paused
        mov     ax, STATE_PLAYING
        push    ax
        call    SetState
        call    DrawWorld
        jmp     .done
.still_paused:
        call    DrawWorld
        call    DrawPausedBox
.done:
        pop     ax
        ret


;-----------------------------------------------------------------------------
; ExitState
; Purpose : nothing to do; main_loop sees STATE_EXIT and calls ExitGame.
;-----------------------------------------------------------------------------
ExitState:
        ret


;-----------------------------------------------------------------------------
; ColourTestState
; Purpose : the Module 2 / Module 4 test screen. Enter or Esc goes back.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
ColourTestState:
        cmp     byte [key_pressed + KEY_ENTER], 0
        jne     .back
        cmp     byte [key_pressed + KEY_ESC], 0
        jne     .back
        call    DrawColourTest
        ret
.back:
        call    GoToTitle
        ret


;-----------------------------------------------------------------------------
; DebugKeys
; Purpose : test keys for the demo (listed in the README):
;           1 = clock to 5 seconds, 2 = coins to 99, 3 = become super
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DebugKeys:
        cmp     byte [key_pressed + KEY_1], 0
        je      .key_2
        mov     byte [key_pressed + KEY_1], 0
        mov     word [time_left], 5
.key_2:
        cmp     byte [key_pressed + KEY_2], 0
        je      .key_3
        mov     byte [key_pressed + KEY_2], 0
        mov     word [coins], 99
.key_3:
        cmp     byte [key_pressed + KEY_3], 0
        je      .done
        mov     byte [key_pressed + KEY_3], 0
        call    MakeHeroSuper
.done:
        ret


;-----------------------------------------------------------------------------
; DrawWorld
; Purpose : frame step 9: clear the frame buffer (sky), then background
;           tiles, flag, mushrooms, enemies, hero, effects and the HUD.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawWorld:
        push    ax
        mov     ax, COL_SKY
        push    ax
        call    ClearFrameBuffer
        call    DrawMap
        call    DrawFlag
        call    DrawItems
        call    DrawEnemies
        call    DrawHero
        call    DrawEffects
        call    DrawHud
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawHero
; Purpose : picks the right picture and draws the hero:
;           in the air (or dying) = jump, moving on the ground = run and
;           stand pictures in turn every 4 frames (walking animation),
;           still = stand. Super form uses the tall pictures. Mirrored when
;           facing left, blinking while invulnerable.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawHero:
        push    ax
        push    bx
        push    cx
        push    dx
        cmp     byte [hero_hidden], 0
        jne     .done
        xor     dx, dx                  ; DX = sprite flags
        cmp     byte [hero_invuln_timer], 0
        je      .blink_ready
        mov     dx, SPR_BLINK
.blink_ready:
        mov     bx, POSE_JUMP
        cmp     byte [game_state], STATE_DYING
        je      .pose_ready
        cmp     byte [hero_on_ground], 0
        je      .pose_ready
        mov     bx, POSE_STAND
        cmp     word [hero_vx], 0
        je      .pose_ready
        test    word [frame_counter], 4
        jz      .pose_ready
        mov     bx, POSE_RUN
.pose_ready:
        cmp     byte [hero_form], FORM_SUPER
        jne     .form_ready
        add     bx, 3                   ; the super pictures come after
        or      dx, SPR_TALL
.form_ready:
        shl     bx, 1
        mov     cx, [hero_sprite_table + bx]
        cmp     byte [hero_facing], FACE_LEFT
        jne     .facing_ready
        or      dx, SPR_MIRROR
.facing_ready:
        mov     ax, [hero_x]
        sub     ax, [camera_x]          ; screen x = world x - camera x
        push    ax
        push    word [hero_y]
        push    cx
        push    dx
        call    DrawSprite
.done:
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawFlag
; Purpose : the flag hangs on the left side of the pole at height flag_y
;           (it slides down during the win sequence).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawFlag:
        push    ax
        mov     ax, FLAG_POLE_COL*TILE_SIZE-10
        sub     ax, [camera_x]
        push    ax
        push    word [flag_y]
        mov     ax, spr_flag
        push    ax
        xor     ax, ax
        push    ax
        call    DrawSprite
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawSmallText
; Purpose : DrawText at scale 1 (used a lot by the screens below).
; Inputs  : push x, push y, push text, push colour
;           ([bp+10] x, [bp+8] y, [bp+6] text, [bp+4] colour)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawSmallText:
        push    bp
        mov     bp, sp
        push    ax
        push    word [bp+10]
        push    word [bp+8]
        push    word [bp+6]
        push    word [bp+4]
        mov     ax, 1
        push    ax
        call    DrawText
        pop     ax
        pop     bp
        ret     8


;-----------------------------------------------------------------------------
; DrawPausedBox
; Purpose : the PAUSED message on top of the frozen game picture.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawPausedBox:
        push    ax
        mov     ax, 80
        push    ax
        mov     ax, 76
        push    ax
        mov     ax, 160
        push    ax
        mov     ax, 44
        push    ax
        mov     ax, COL_OUTLINE
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawBox
        mov     ax, 84
        push    ax
        mov     ax, str_paused
        push    ax
        mov     ax, COL_YELLOW
        push    ax
        mov     ax, 2
        push    ax
        call    DrawTextCentered
        mov     ax, 106
        push    ax
        mov     ax, str_press_p
        push    ax
        mov     ax, COL_WHITE
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawTitleScreen
; Purpose : bricks around the edge, ground at the bottom, the game name, the
;           START GAME / EXIT menu, the hero and an enemy, and the team line.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawTitleScreen:
        push    ax
        push    bx
        push    cx
        push    dx
        mov     ax, COL_SKY
        push    ax
        call    ClearFrameBuffer

        ; ---- bricks along the top, ground along the bottom ----
        xor     bx, bx                  ; BX = x
.top_and_bottom:
        push    bx
        xor     ax, ax
        push    ax
        mov     ax, TILE_BRICK
        push    ax
        call    DrawTile
        push    bx
        mov     ax, GROUND_TOP
        push    ax
        mov     ax, TILE_GROUND
        push    ax
        call    DrawTile
        push    bx
        mov     ax, GROUND_TOP+TILE_SIZE
        push    ax
        mov     ax, TILE_GROUND
        push    ax
        call    DrawTile
        add     bx, TILE_SIZE
        cmp     bx, SCREEN_WIDTH
        jb      .top_and_bottom

        ; ---- bricks down both sides ----
        mov     dx, TILE_SIZE           ; DX = y
.sides:
        xor     ax, ax
        push    ax
        push    dx
        mov     ax, TILE_BRICK
        push    ax
        call    DrawTile
        mov     ax, SCREEN_WIDTH-TILE_SIZE
        push    ax
        push    dx
        mov     ax, TILE_BRICK
        push    ax
        call    DrawTile
        add     dx, TILE_SIZE
        cmp     dx, GROUND_TOP
        jb      .sides

        ; ---- two clouds ----
        mov     ax, 28
        push    ax
        mov     ax, 22
        push    ax
        mov     ax, TILE_CLOUD_L
        push    ax
        call    DrawTile
        mov     ax, 44
        push    ax
        mov     ax, 22
        push    ax
        mov     ax, TILE_CLOUD_R
        push    ax
        call    DrawTile
        mov     ax, 248
        push    ax
        mov     ax, 40
        push    ax
        mov     ax, TILE_CLOUD_L
        push    ax
        call    DrawTile
        mov     ax, 264
        push    ax
        mov     ax, 40
        push    ax
        mov     ax, TILE_CLOUD_R
        push    ax
        call    DrawTile

        ; ---- game name, big letters with a dark shadow ----
        mov     ax, 102                 ; "PIXEL" shadow
        push    ax
        mov     ax, 22
        push    ax
        mov     ax, str_title_1
        push    ax
        mov     ax, COL_OUTLINE
        push    ax
        mov     ax, 3
        push    ax
        call    DrawText
        mov     ax, 100                 ; "PIXEL"
        push    ax
        mov     ax, 20
        push    ax
        mov     ax, str_title_1
        push    ax
        mov     ax, COL_RED
        push    ax
        mov     ax, 3
        push    ax
        call    DrawText
        mov     ax, 78                  ; "PLUMBER" shadow
        push    ax
        mov     ax, 50
        push    ax
        mov     ax, str_title_2
        push    ax
        mov     ax, COL_OUTLINE
        push    ax
        mov     ax, 3
        push    ax
        call    DrawText
        mov     ax, 76                  ; "PLUMBER"
        push    ax
        mov     ax, 48
        push    ax
        mov     ax, str_title_2
        push    ax
        mov     ax, COL_ORANGE
        push    ax
        mov     ax, 3
        push    ax
        call    DrawText
        mov     ax, 78
        push    ax
        mov     ax, str_engine
        push    ax
        mov     ax, COL_WHITE
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered

        ; ---- menu box ----
        mov     ax, 96
        push    ax
        mov     ax, 92
        push    ax
        mov     ax, 128
        push    ax
        mov     ax, 44
        push    ax
        mov     ax, COL_OUTLINE
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawBox
        mov     bx, str_start_on        ; pick highlighted / normal texts
        mov     cx, COL_YELLOW
        mov     dx, str_exit_off
        cmp     byte [menu_choice], 0
        je      .menu_texts_ready
        mov     bx, str_start_off
        mov     cx, COL_WHITE
        mov     dx, str_exit_on
.menu_texts_ready:
        mov     ax, 112
        push    ax
        mov     ax, 102
        push    ax
        push    bx
        push    cx
        call    DrawSmallText
        mov     ax, 112
        push    ax
        mov     ax, 118
        push    ax
        push    dx
        cmp     cx, COL_YELLOW          ; the other line gets the other colour
        mov     cx, COL_YELLOW
        jne     .exit_colour_ready
        mov     cx, COL_WHITE
.exit_colour_ready:
        push    cx
        call    DrawSmallText

        ; ---- help lines ----
        mov     ax, 140
        push    ax
        mov     ax, str_menu_help
        push    ax
        mov     ax, COL_WHITE
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered
        mov     ax, 150
        push    ax
        mov     ax, str_title_help
        push    ax
        mov     ax, COL_NAVY
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered

        ; ---- the hero and an enemy standing on the ground ----
        mov     ax, 40
        push    ax
        mov     ax, GROUND_TOP-16
        push    ax
        mov     ax, spr_hero_small_stand
        push    ax
        xor     ax, ax
        push    ax
        call    DrawSprite
        mov     ax, 264
        push    ax
        mov     ax, GROUND_TOP-16
        push    ax
        mov     ax, spr_walker
        push    ax
        xor     ax, ax
        push    ax
        call    DrawSprite

        ; ---- team details in the black strip at the bottom ----
        mov     ax, PLAY_BOTTOM
        push    ax
        mov     ax, str_team
        push    ax
        mov     ax, COL_WHITE
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawLifeLostScreen
; Purpose : "WORLD 1-1", the hero, "x lives" and "LIVES LEFT" on black.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawLifeLostScreen:
        push    ax
        mov     ax, COL_BLACK


        push    ax
        call    ClearFrameBuffer
        mov     ax, 56
        push    ax
        mov     ax, str_world_full
        push    ax
        mov     ax, COL_WHITE
        push    ax
        mov     ax, 2
        push    ax
        call    DrawTextCentered
        mov     ax, 116
        push    ax
        mov     ax, 92
        push    ax
        mov     ax, spr_hero_small_stand
        push    ax
        xor     ax, ax
        push    ax
        call    DrawSprite
        mov     ax, 148
        push    ax
        mov     ax, 98
        push    ax
        mov     ax, str_x
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        push    word [lives]            ; lives as text ...
        xor     ax, ax
        push    ax
        mov     ax, 1
        push    ax
        call    NumberToText
        mov     cx, ax
        mov     ax, 164                 ; ... drawn twice as big
        push    ax
        mov     ax, 92
        push    ax
        push    cx
        mov     ax, COL_WHITE
        push    ax
        mov     ax, 2
        push    ax
        call    DrawText
        mov     ax, 136
        push    ax
        mov     ax, str_lives_left
        push    ax
        mov     ax, COL_YELLOW
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawGameOverScreen
; Purpose : GAME OVER, final score, coins and time, and the Enter hint.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawGameOverScreen:
        push    ax
        mov     ax, COL_BLACK
        push    ax
        call    ClearFrameBuffer
        mov     ax, 24
        push    ax
        push    ax
        mov     ax, 272
        push    ax
        mov     ax, 148
        push    ax
        mov     ax, COL_RED
        push    ax
        call    DrawFrame
        mov     ax, 44
        push    ax
        mov     ax, str_game_over
        push    ax
        mov     ax, COL_RED
        push    ax
        mov     ax, 3
        push    ax
        call    DrawTextCentered
        mov     ax, 64                  ; FINAL SCORE: 001250
        push    ax
        mov     ax, 92
        push    ax
        mov     ax, str_final_score
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        mov     ax, 168
        push    ax
        mov     ax, 92
        push    ax
        push    word [score_lo]
        push    word [score_hi]
        mov     ax, 6
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber
        mov     ax, 64                  ; COINS: 12
        push    ax
        mov     ax, 112
        push    ax
        mov     ax, str_coins_colon
        push    ax
        mov     ax, COL_YELLOW
        push    ax
        call    DrawSmallText
        mov     ax, 120
        push    ax
        mov     ax, 112
        push    ax
        push    word [coins]
        xor     ax, ax
        push    ax
        mov     ax, 2
        push    ax
        mov     ax, COL_YELLOW
        push    ax
        call    DrawNumber
        mov     ax, 176                 ; TIME: 000
        push    ax
        mov     ax, 112
        push    ax
        mov     ax, str_time_colon
        push    ax
        mov     ax, COL_YELLOW
        push    ax
        call    DrawSmallText
        mov     ax, 224
        push    ax
        mov     ax, 112
        push    ax
        push    word [time_left]
        xor     ax, ax
        push    ax
        mov     ax, 3
        push    ax
        mov     ax, COL_YELLOW
        push    ax
        call    DrawNumber
        mov     ax, 144
        push    ax
        mov     ax, str_press_enter_t
        push    ax
        mov     ax, COL_LIGHTGREEN
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawLevelDoneScreen
; Purpose : LEVEL COMPLETE with score, coins, time left x 50, the time bonus
;           and the final score.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawLevelDoneScreen:
        push    ax
        mov     ax, COL_NAVY
        push    ax
        call    ClearFrameBuffer
        mov     ax, 16
        push    ax
        mov     ax, 12
        push    ax
        mov     ax, 288
        push    ax
        mov     ax, 172
        push    ax
        mov     ax, COL_GOLD
        push    ax
        call    DrawFrame
        mov     ax, 28
        push    ax
        mov     ax, str_level_complete
        push    ax
        mov     ax, COL_YELLOW
        push    ax
        mov     ax, 2
        push    ax
        call    DrawTextCentered

        mov     ax, 40                  ; SCORE        004850
        push    ax
        mov     ax, 64
        push    ax
        mov     ax, str_score
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        mov     ax, 152
        push    ax
        mov     ax, 64
        push    ax
        push    word [score_before_lo]
        push    word [score_before_hi]
        mov     ax, 6
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber

        mov     ax, 40                  ; COINS        x 12
        push    ax
        mov     ax, 80
        push    ax
        mov     ax, str_coins
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        mov     ax, 152
        push    ax
        mov     ax, 80
        push    ax
        mov     ax, str_x
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        mov     ax, 168
        push    ax
        mov     ax, 80
        push    ax
        push    word [coins]
        xor     ax, ax
        push    ax
        mov     ax, 2
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber

        mov     ax, 40                  ; TIME LEFT    187 x 50 = 9350
        push    ax
        mov     ax, 96
        push    ax
        mov     ax, str_time_left
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        mov     ax, 152
        push    ax
        mov     ax, 96
        push    ax
        push    word [time_left]
        xor     ax, ax
        push    ax
        mov     ax, 3
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber
        mov     ax, 176
        push    ax
        mov     ax, 96
        push    ax
        mov     ax, str_times_50
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        mov     ax, 240
        push    ax
        mov     ax, 96
        push    ax
        push    word [time_bonus]
        xor     ax, ax
        push    ax
        mov     ax, 1
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber

        mov     ax, 40                  ; TIME BONUS   + 9350
        push    ax
        mov     ax, 112
        push    ax
        mov     ax, str_time_bonus
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        mov     ax, 152
        push    ax
        mov     ax, 112
        push    ax
        mov     ax, str_plus
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        mov     ax, 168
        push    ax
        mov     ax, 112
        push    ax
        push    word [time_bonus]
        xor     ax, ax
        push    ax
        mov     ax, 1
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber

        mov     ax, 40                  ; FINAL SCORE  014200
        push    ax
        mov     ax, 136
        push    ax
        mov     ax, str_final
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawSmallText
        mov     ax, 152
        push    ax
        mov     ax, 136
        push    ax
        push    word [score_lo]
        push    word [score_hi]
        mov     ax, 6
        push    ax
        mov     ax, COL_YELLOW
        push    ax
        call    DrawNumber

        mov     ax, 164
        push    ax
        mov     ax, str_press_enter_c
        push    ax
        mov     ax, COL_LIGHTGREEN
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawColourTest
; Purpose : test screen for Modules 2 and 4: every colour as a box (DrawBox,
;           position worked out with DIV), a PutPixel border round the
;           screen, every sprite normal and mirrored, and sprites hanging
;           over all four edges to show the clipping.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawColourTest:
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        mov     ax, COL_BLACK
        push    ax
        call    ClearFrameBuffer
        mov     ax, 4
        push    ax
        mov     ax, str_test_title
        push    ax
        mov     ax, COL_WHITE
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered

        ; ---- one box per colour, 10 per row ----
        xor     cx, cx                  ; CX = colour number
.swatch:
        mov     ax, cx
        mov     bl, 10
        div     bl                      ; AL = row (colour / 10), AH = column
        mov     dl, al                  ; keep the row
        mov     al, ah
        mov     bl, 30
        mul     bl                      ; AX = column * 30
        add     ax, 10
        push    ax                      ; x
        mov     al, dl
        mov     bl, 24
        mul     bl                      ; AX = row * 24
        add     ax, 16
        push    ax                      ; y
        mov     ax, 26
        push    ax
        mov     ax, 20
        push    ax
        push    cx                      ; fill = this colour
        mov     ax, COL_GREY
        push    ax                      ; border
        call    DrawBox
        inc     cx
        cmp     cx, PALETTE_COLOURS
        jb      .swatch

        ; ---- border of single pixels round the screen ----
        xor     bx, bx
.border_x:
        push    bx
        xor     ax, ax
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    PutPixel
        push    bx
        mov     ax, SCREEN_HEIGHT-1
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    PutPixel
        inc     bx
        cmp     bx, SCREEN_WIDTH
        jb      .border_x
        xor     bx, bx
.border_y:
        xor     ax, ax
        push    ax
        push    bx
        mov     ax, COL_WHITE
        push    ax
        call    PutPixel
        mov     ax, SCREEN_WIDTH-1
        push    ax
        push    bx
        mov     ax, COL_WHITE
        push    ax
        call    PutPixel
        inc     bx
        cmp     bx, SCREEN_HEIGHT
        jb      .border_y

        ; ---- 16 x 16 sprites: normal on one line, mirrored below ----
        mov     si, test_sprite_list
        mov     bx, 12                  ; BX = x
.small_sprite:
        mov     ax, [si]
        cmp     ax, 0
        je      .tall_sprites
        push    bx
        mov     dx, 66
        push    dx
        push    ax
        xor     dx, dx
        push    dx
        call    DrawSprite
        push    bx
        mov     dx, 86
        push    dx
        push    ax
        mov     dx, SPR_MIRROR
        push    dx
        call    DrawSprite
        add     bx, 24
        add     si, 2
        jmp     .small_sprite

        ; ---- 16 x 32 super hero pictures, normal and mirrored ----
.tall_sprites:
        mov     si, hero_sprite_table+6 ; the three super pictures
        mov     bx, 60
        mov     cx, 3
.tall_sprite:
        push    bx
        mov     ax, 108
        push    ax
        push    word [si]
        mov     ax, SPR_TALL
        push    ax
        call    DrawSprite
        mov     ax, bx
        add     ax, 120
        push    ax
        mov     ax, 108
        push    ax
        push    word [si]
        mov     ax, SPR_TALL+SPR_MIRROR
        push    ax
        call    DrawSprite
        add     bx, 24
        add     si, 2
        loop    .tall_sprite

        ; ---- clipping: sprites half off the left, right, top and bottom ----
        mov     ax, -8
        push    ax
        mov     ax, 150
        push    ax
        mov     ax, spr_hero_super_stand
        push    ax
        mov     ax, SPR_TALL
        push    ax
        call    DrawSprite
        mov     ax, SCREEN_WIDTH-8
        push    ax
        mov     ax, 150
        push    ax
        mov     ax, spr_hero_super_stand
        push    ax
        mov     ax, SPR_TALL+SPR_MIRROR
        push    ax
        call    DrawSprite
        mov     ax, 290
        push    ax
        mov     ax, -8
        push    ax
        mov     ax, spr_walker
        push    ax
        xor     ax, ax
        push    ax
        call    DrawSprite
        mov     ax, 150
        push    ax
        mov     ax, PLAY_BOTTOM-8
        push    ax
        mov     ax, spr_walker
        push    ax
        xor     ax, ax
        push    ax
        call    DrawSprite

        mov     ax, 160
        push    ax
        mov     ax, str_test_help
        push    ax
        mov     ax, COL_YELLOW
        push    ax
        mov     ax, 1
        push    ax
        call    DrawTextCentered
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret

test_sprite_list    dw spr_hero_small_stand, spr_hero_small_run
                    dw spr_hero_small_jump, spr_walker, spr_walker_flat
                    dw spr_shellback, spr_shell, spr_mushroom, spr_coin
                    dw spr_flag, gfx_question, gfx_brick, 0

;#############################################################################
