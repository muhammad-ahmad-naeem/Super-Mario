; MODULE 9 : PLAYER MOVEMENT AND PHYSICS
;#############################################################################
; Speeds are 8.8 fixed point words (high byte = pixels, low byte = 1/256).
; Positions need more than 255 pixels (the level is 960 wide), so a position
; is a word of whole pixels plus a byte of fraction. To add a speed:
;       fraction += low byte of speed            (may carry)
;       pixels   += high byte of speed (signed, CBW) + carry      (ADC)

;-----------------------------------------------------------------------------
; UpdateHero
; Purpose : frame step 3. Horizontal speed, jump and gravity, then the move
;           itself, one axis at a time with tile collision.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
UpdateHero:
        push    ax
        mov     ax, [hero_y]
        mov     [hero_prev_y], ax       ; remembered for the stomp test
        call    HeroHorizontalSpeed
        call    HeroJumpAndGravity
        call    HeroMoveX               ; first sideways ...
        call    HeroMoveY               ; ... then up or down
        pop     ax
        ret


;-----------------------------------------------------------------------------
; HeroHorizontalSpeed
; Purpose : Left/Right accelerate up to the walk speed (run speed while Left
;           Shift is held). With no direction key, friction slows him to 0.
;           The opposite key brakes with the full acceleration, which is twice
;           the friction. Air control uses the same rules.
; Inputs  : none (reads key_state)
; Outputs : hero_vx, hero_facing
; Changes : nothing
;-----------------------------------------------------------------------------
HeroHorizontalSpeed:
        push    ax
        push    bx
        push    cx
        push    dx
        mov     dx, MAX_WALK_SPEED
        cmp     byte [key_state + KEY_LSHIFT], 0
        je      .limit_ready
        mov     dx, MAX_RUN_SPEED
.limit_ready:
        mov     ax, [hero_vx]
        mov     bl, [key_state + KEY_LEFT]
        mov     bh, [key_state + KEY_RIGHT]
        cmp     bl, bh
        je      .friction               ; none or both keys: slow down
        cmp     bh, 0
        jne     .go_right
.go_left:
        mov     byte [hero_facing], FACE_LEFT
        sub     ax, WALK_ACCEL
        mov     cx, dx
        neg     cx                      ; CX = -limit
        cmp     ax, cx
        jge     .store
        mov     ax, cx
        jmp     .store
.go_right:
        mov     byte [hero_facing], FACE_RIGHT
        add     ax, WALK_ACCEL
        cmp     ax, dx
        jle     .store
        mov     ax, dx
        jmp     .store
.friction:
        cmp     ax, 0
        je      .store
        jg      .slow_down_right
        add     ax, FRICTION            ; moving left: speed rises towards 0
        cmp     ax, 0
        jle     .store
        xor     ax, ax
        jmp     .store
.slow_down_right:
        sub     ax, FRICTION
        cmp     ax, 0
        jge     .store
        xor     ax, ax
.store:
        mov     [hero_vx], ax
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; HeroJumpAndGravity
; Purpose : * Space starts a jump only when he stands on solid ground
;           * variable height: if Space is let go while rising faster than
;             the cut-off speed, the speed is cut (short tap = small hop)
;           * gravity is added every frame, up to the maximum fall speed
; Inputs  : none        Outputs : hero_vy        Changes : nothing
;-----------------------------------------------------------------------------
HeroJumpAndGravity:
        push    ax
        cmp     byte [key_pressed + KEY_SPACE], 0
        je      .no_new_jump
        mov     byte [key_pressed + KEY_SPACE], 0       ; use the press once
        cmp     byte [hero_on_ground], 0
        je      .no_new_jump                            ; no double jump
        mov     word [hero_vy], JUMP_SPEED
        mov     byte [hero_on_ground], 0
        mov     ax, SOUND_JUMP
        push    ax
        call    PlaySound
.no_new_jump:
        mov     ax, [hero_vy]
        cmp     ax, 0
        jge     .gravity                ; not rising
        cmp     byte [key_state + KEY_SPACE], 0
        jne     .gravity                ; Space still held: full jump
        cmp     ax, JUMP_CUTOFF
        jge     .gravity                ; already slower than the cut-off
        mov     ax, JUMP_CUTOFF
.gravity:
        add     ax, GRAVITY
        cmp     ax, MAX_FALL_SPEED
        jle     .store
        mov     ax, MAX_FALL_SPEED
.store:
        mov     [hero_vy], ax
        pop     ax
        ret


;-----------------------------------------------------------------------------
; HeroMoveX
; Purpose : adds hero_vx to the position, keeps him inside the level and
;           stops him against walls (tested at his front edge).
; Inputs  : none        Outputs : hero_x        Changes : nothing
;-----------------------------------------------------------------------------
HeroMoveX:
        push    ax
        push    bx
        mov     ax, [hero_vx]
        mov     bl, al                  ; fraction part of the speed
        mov     al, ah
        cbw                             ; AX = whole pixels, with sign
        add     [hero_x_frac], bl
        adc     [hero_x], ax
        cmp     word [hero_x], HERO_MAX_X
        jle     .inside_level
        mov     word [hero_x], HERO_MAX_X       ; right end of the level
        mov     byte [hero_x_frac], 0
        mov     word [hero_vx], 0
.inside_level:
        cmp     word [hero_vx], 0
        je      .done
        jl      .moving_left
        ; moving right: test the right edge of the hitbox
        mov     ax, [hero_x]
        add     ax, HITBOX_RIGHT
        push    ax
        call    HeroSideBlocked
        cmp     ax, 0
        je      .done
        mov     ax, [hero_x]
        add     ax, HITBOX_RIGHT
        and     ax, 0xFFF0              ; left edge of the wall tile
        sub     ax, HITBOX_RIGHT+1      ; stand just in front of it
        mov     [hero_x], ax
        jmp     .stop
.moving_left:
        mov     ax, [hero_x]
        add     ax, HITBOX_LEFT
        push    ax
        call    HeroSideBlocked
        cmp     ax, 0
        je      .done
        mov     ax, [hero_x]
        add     ax, HITBOX_LEFT
        and     ax, 0xFFF0
        add     ax, TILE_SIZE-HITBOX_LEFT       ; just right of the wall tile
        mov     [hero_x], ax
.stop:
        mov     byte [hero_x_frac], 0
        mov     word [hero_vx], 0
.done:
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; HeroMoveY
; Purpose : adds hero_vy to the position.
;           Falling: if the row under his feet is solid he lands on it
;                    (on_ground = 1, stomp chain = 0).
;           Rising : if his head enters a solid tile he stops, starts falling
;                    and the block above the centre of his head is hit.
; Inputs  : none        Outputs : hero_y, hero_vy, hero_on_ground
; Changes : nothing
;-----------------------------------------------------------------------------
HeroMoveY:
        push    ax
        push    bx
        push    cx
        push    dx
        mov     ax, [hero_vy]
        mov     bl, al
        mov     al, ah
        cbw
        add     [hero_y_frac], bl
        adc     [hero_y], ax
        cmp     word [hero_vy], 0
        jl      .rising

        ; ---- falling (or standing): look at the line just below the feet ----
        mov     dx, [hero_y]
        add     dx, [hero_height]       ; DX = first line under the feet
        push    dx
        call    HeroRowBlocked
        cmp     ax, 0
        je      .in_the_air
        and     dx, 0xFFF0              ; top of that tile
        sub     dx, [hero_height]
        mov     [hero_y], dx            ; stand exactly on it
        mov     byte [hero_y_frac], 0
        mov     word [hero_vy], 0
        mov     byte [hero_on_ground], 1
        mov     byte [hero_stomp_chain], 0
        jmp     .done
.in_the_air:
        mov     byte [hero_on_ground], 0
        jmp     .done

        ; ---- rising: look at the top line of the head ----
.rising:
        mov     byte [hero_on_ground], 0
        mov     dx, [hero_y]
        push    dx
        call    HeroRowBlocked
        cmp     ax, 0
        je      .done
        and     dx, 0xFFF0
        add     dx, TILE_SIZE           ; just under the tile he bumped
        mov     [hero_y], dx
        mov     byte [hero_y_frac], 0
        mov     word [hero_vy], 0
        ; hit the block above the horizontal centre of his head
        mov     ax, [hero_x]
        add     ax, 8
        mov     cl, 4
        shr     ax, cl                  ; column
        push    ax
        mov     ax, dx
        shr     ax, cl
        dec     ax                      ; row of the block
        push    ax
        call    HitBlock
.done:
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; MakeHeroSuper / MakeHeroSmall
; Purpose : change the hero's form. The feet stay where they are, so the top
;           moves: y_top = y_feet - height.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
MakeHeroSuper:
        cmp     byte [hero_form], FORM_SUPER
        je      .done                   ; already super: HP never goes above 2
        mov     byte [hero_form], FORM_SUPER
        mov     byte [hero_hp], 2
        sub     word [hero_y], SUPER_HEIGHT-SMALL_HEIGHT
        mov     word [hero_height], SUPER_HEIGHT
.done:
        ret

MakeHeroSmall:
        mov     byte [hero_form], FORM_SMALL
        mov     byte [hero_hp], 1
        cmp     word [hero_height], SUPER_HEIGHT
        jne     .height_ok
        add     word [hero_y], SUPER_HEIGHT-SMALL_HEIGHT
.height_ok:
        mov     word [hero_height], SMALL_HEIGHT
        ret


;#############################################################################
