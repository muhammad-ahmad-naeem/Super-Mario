; MODULE 11 : ENEMIES AND SHELLS
;#############################################################################
; Enemies live in enemy_table: MAX_ENEMIES records of EN_SIZE bytes. BX
; points at one record and the fields are reached as [bx + EN_X] and so on
; (register + offset addressing).
;   WALKER    (manual: Goomba) 0.5 px/frame, turns at walls and other
;             enemies, walks off ledges. Stomped: flat for 1 s, then gone.
;   SHELLBACK (manual: Koopa)  0.75 px/frame, also turns at platform edges.
;             Stomped: becomes a shell lying still. A kicked shell slides at
;             3 px/frame, bounces off walls and removes every enemy it hits.

;-----------------------------------------------------------------------------
; ResetEnemies
; Purpose : empties the table and fills it again from enemy_spawn_list
;           (type, column, row for each enemy).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
ResetEnemies:
        push    ax
        push    bx
        push    cx
        push    si
        push    di
        push    es
        push    ds
        pop     es
        mov     di, enemy_table         ; clear every slot with REP STOSB
        mov     cx, MAX_ENEMIES*EN_SIZE
        xor     al, al
        cld
        rep     stosb
        mov     si, enemy_spawn_list
        mov     bx, enemy_table
        mov     cl, 4                   ; shift count: * 16
.next_enemy:
        mov     al, [si]
        cmp     al, ENEMY_NONE
        je      .done                   ; end of the list
        mov     [bx + EN_TYPE], al
        mov     byte [bx + EN_STATE], ES_SLEEP
        mov     byte [bx + EN_DIR], DIR_LEFT
        mov     al, [si+1]              ; column
        xor     ah, ah
        shl     ax, cl
        mov     [bx + EN_X], ax
        mov     al, [si+2]              ; row
        xor     ah, ah
        shl     ax, cl
        mov     [bx + EN_Y], ax
        mov     word [bx + EN_SPEED], WALKER_SPEED
        cmp     byte [bx + EN_TYPE], ENEMY_SHELLBACK
        jne     .speed_ok
        mov     word [bx + EN_SPEED], SHELLBACK_SPEED
.speed_ok:
        add     si, 3
        add     bx, EN_SIZE
        jmp     .next_enemy
.done:
        pop     es
        pop     di
        pop     si
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; UpdateEnemies
; Purpose : frame step 4 for enemies: walks through the table and updates
;           every slot that is in use.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
UpdateEnemies:
        push    bx
        push    cx
        mov     bx, enemy_table
        mov     cx, MAX_ENEMIES
.next:
        cmp     byte [bx + EN_TYPE], ENEMY_NONE
        je      .skip
        push    bx
        call    UpdateOneEnemy
.skip:
        add     bx, EN_SIZE
        loop    .next
        pop     cx
        pop     bx
        ret


;-----------------------------------------------------------------------------
; UpdateOneEnemy
; Purpose : wake up, timers, movement, enemy-to-enemy contact and removal
;           for one enemy.
; Inputs  : push address of the record  ([bp+4])
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
UpdateOneEnemy:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        mov     bx, [bp+4]
        mov     al, [bx + EN_STATE]

        cmp     al, ES_SLEEP
        jne     .awake
        ; waits until it is within one tile of the right edge of the screen
        mov     ax, [camera_x]
        add     ax, SCREEN_WIDTH+TILE_SIZE
        cmp     [bx + EN_X], ax
        jge     .done
        mov     byte [bx + EN_STATE], ES_WALK
        jmp     .done

.awake:
        cmp     al, ES_FLAT
        jne     .not_flat
        dec     byte [bx + EN_TIMER]    ; squashed walker: count down, then go
        jnz     .done
        mov     byte [bx + EN_TYPE], ENEMY_NONE
        jmp     .done

.not_flat:
        cmp     byte [bx + EN_TIMER], 0 ; kick grace time of a shell
        je      .move
        dec     byte [bx + EN_TIMER]
.move:
        xor     ax, ax                  ; movement flags
        cmp     byte [bx + EN_TYPE], ENEMY_SHELLBACK
        jne     .flags_ready
        cmp     byte [bx + EN_STATE], ES_WALK
        jne     .flags_ready
        mov     ax, MOVE_TURN_AT_LEDGES ; only a walking shellback does this
.flags_ready:
        push    bx
        push    ax
        call    MoveEntity

        cmp     byte [bx + EN_STATE], ES_WALK
        jne     .not_walking
        push    bx
        call    EnemyBumpsOthers
        jmp     .removal
.not_walking:
        cmp     byte [bx + EN_STATE], ES_SLIDE
        jne     .removal
        push    bx
        call    ShellHitsOthers

.removal:
        cmp     word [bx + EN_Y], SCREEN_HEIGHT
        jge     .remove                 ; fell below the map
        mov     ax, [camera_x]
        sub     ax, 32
        cmp     [bx + EN_X], ax
        jge     .done                   ; still near the screen
.remove:
        mov     byte [bx + EN_TYPE], ENEMY_NONE
.done:
        pop     bx
        pop     ax
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; MoveEntity
; Purpose : shared movement for enemies, shells and mushrooms (16 x 16):
;           walk with EN_SPEED in EN_DIR, turn around at walls, optionally
;           turn at platform edges, fall with gravity, land on solid tiles.
; Inputs  : push address of the record, push flags
;           ([bp+6] record, [bp+4] flags: MOVE_TURN_AT_LEDGES)
; Outputs : none (the record is updated)
; Changes : nothing
;-----------------------------------------------------------------------------
MoveEntity:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        mov     si, [bp+6]

        ; ---- sideways ----
        mov     ax, [si + EN_SPEED]
        cmp     byte [si + EN_DIR], DIR_LEFT
        jne     .speed_ready
        neg     ax                      ; moving left = negative speed
.speed_ready:
        mov     bl, al
        mov     al, ah
        cbw
        add     [si + EN_XFRAC], bl
        adc     [si + EN_X], ax

        ; DX = x of the front edge
        mov     dx, [si + EN_X]
        cmp     byte [si + EN_DIR], DIR_LEFT
        je      .front_ready
        add     dx, 15
.front_ready:
        push    dx                      ; wall test near the top ...
        mov     ax, [si + EN_Y]
        add     ax, 2
        push    ax
        call    IsSolidAt
        mov     cx, ax
        push    dx                      ; ... and near the bottom
        mov     ax, [si + EN_Y]
        add     ax, 14
        push    ax
        call    IsSolidAt
        or      cx, ax
        jz      .no_wall
        and     dx, 0xFFF0              ; left edge of the wall tile
        cmp     byte [si + EN_DIR], DIR_LEFT
        je      .wall_on_left
        sub     dx, 16                  ; stand just left of it
        jmp     .wall_fix
.wall_on_left:
        add     dx, 16                  ; stand just right of it
.wall_fix:
        mov     [si + EN_X], dx
        mov     byte [si + EN_XFRAC], 0
        xor     byte [si + EN_DIR], 1   ; turn around
        jmp     .vertical
.no_wall:
        test    word [bp+4], MOVE_TURN_AT_LEDGES
        jz      .vertical
        cmp     byte [si + EN_ONGROUND], 0
        je      .vertical
        push    dx                      ; is there floor under the front foot?
        mov     ax, [si + EN_Y]
        add     ax, 16
        push    ax

        call    IsSolidAt
        cmp     ax, 0
        jne     .vertical
        xor     byte [si + EN_DIR], 1   ; edge of the platform: turn around

        ; ---- up and down ----
.vertical:
        mov     ax, [si + EN_VY]
        add     ax, GRAVITY
        cmp     ax, MAX_FALL_SPEED
        jle     .vy_ok
        mov     ax, MAX_FALL_SPEED
.vy_ok:
        mov     [si + EN_VY], ax
        mov     bl, al
        mov     al, ah
        cbw
        add     [si + EN_YFRAC], bl
        adc     [si + EN_Y], ax
        mov     dx, [si + EN_Y]
        add     dx, 16                  ; first line under the feet
        mov     ax, [si + EN_X]
        add     ax, 2
        push    ax
        push    dx
        call    IsSolidAt
        mov     cx, ax
        mov     ax, [si + EN_X]
        add     ax, 13
        push    ax
        push    dx
        call    IsSolidAt
        or      cx, ax
        jz      .in_the_air
        and     dx, 0xFFF0
        sub     dx, 16
        mov     [si + EN_Y], dx         ; stand on the tile
        mov     byte [si + EN_YFRAC], 0
        mov     word [si + EN_VY], 0
        mov     byte [si + EN_ONGROUND], 1
        jmp     .done
.in_the_air:
        mov     byte [si + EN_ONGROUND], 0
.done:
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; EntityBoxesOverlap
; Purpose : do two 16 x 16 records overlap?
; Inputs  : push first record, push second record   ([bp+6], [bp+4])
; Outputs : AX = 1 or 0
; Changes : AX only
;-----------------------------------------------------------------------------
EntityBoxesOverlap:
        push    bp
        mov     bp, sp
        push    bx
        push    si
        mov     si, [bp+6]
        mov     bx, [bp+4]
        push    word [si + EN_X]
        push    word [si + EN_Y]
        mov     ax, 16
        push    ax
        push    ax
        push    word [bx + EN_X]
        push    word [bx + EN_Y]
        push    ax
        push    ax
        call    RectsOverlap
        pop     si
        pop     bx
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; EnemyBumpsOthers
; Purpose : a walking enemy turns around when it runs into another enemy
;           that is in front of it.
; Inputs  : push address of the walking enemy   ([bp+4])
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
EnemyBumpsOthers:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        push    si
        mov     si, [bp+4]
        mov     bx, enemy_table
        mov     cx, MAX_ENEMIES
.next:
        cmp     bx, si
        je      .skip                   ; do not test against itself
        cmp     byte [bx + EN_TYPE], ENEMY_NONE
        je      .skip
        mov     al, [bx + EN_STATE]
        cmp     al, ES_SLEEP
        je      .skip
        cmp     al, ES_FLAT
        je      .skip
        cmp     al, ES_SLIDE
        je      .skip                   ; a sliding shell kills, see below
        push    si
        push    bx
        call    EntityBoxesOverlap
        cmp     ax, 0
        je      .skip
        mov     ax, [bx + EN_X]         ; only turn if the other one is ahead
        cmp     byte [si + EN_DIR], DIR_RIGHT
        jne     .facing_left
        cmp     ax, [si + EN_X]
        jl      .skip
        jmp     .turn
.facing_left:
        cmp     ax, [si + EN_X]
        jg      .skip
.turn:
        xor     byte [si + EN_DIR], 1
        jmp     .done
.skip:
        add     bx, EN_SIZE
        loop    .next
.done:
        pop     si
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; ShellHitsOthers
; Purpose : a sliding shell removes every enemy it touches, +500 each.
; Inputs  : push address of the shell   ([bp+4])
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
ShellHitsOthers:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        push    si
        mov     si, [bp+4]
        mov     bx, enemy_table
        mov     cx, MAX_ENEMIES
.next:
        cmp     bx, si
        je      .skip
        cmp     byte [bx + EN_TYPE], ENEMY_NONE
        je      .skip
        mov     al, [bx + EN_STATE]
        cmp     al, ES_SLEEP
        je      .skip
        cmp     al, ES_FLAT
        je      .skip
        push    si
        push    bx
        call    EntityBoxesOverlap
        cmp     ax, 0
        je      .skip
        mov     byte [bx + EN_TYPE], ENEMY_NONE
        mov     ax, 500
        push    ax
        push    word [bx + EN_X]
        push    word [bx + EN_Y]
        call    AddScoreWithPopup
        mov     ax, SOUND_KICK
        push    ax
        call    PlaySound
.skip:
        add     bx, EN_SIZE
        loop    .next
        pop     si
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; ResolveHeroVsEnemies
; Purpose : frame step 5 for enemies: every awake enemy that touches the
;           hero is handled by HeroMeetsEnemy.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
ResolveHeroVsEnemies:
        push    ax
        push    bx
        push    cx
        mov     bx, enemy_table
        mov     cx, MAX_ENEMIES
.next:
        cmp     byte [game_state], STATE_PLAYING
        jne     .done                   ; he died: stop checking
        cmp     byte [bx + EN_TYPE], ENEMY_NONE
        je      .skip
        mov     al, [bx + EN_STATE]
        cmp     al, ES_SLEEP
        je      .skip
        cmp     al, ES_FLAT
        je      .skip                   ; a flat walker is harmless
        push    bx
        call    HeroTouchesEntity
        cmp     ax, 0
        je      .skip
        push    bx
        call    HeroMeetsEnemy
.skip:
        add     bx, EN_SIZE
        loop    .next
.done:
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; HeroMeetsEnemy
; Purpose : the collision outcome table of section 5.6.
;           resting shell  : touch or stomp kicks it (+400), never hurts
;           stomp          : walker -> flat, shellback -> shell, sliding
;                            shell -> stops; stomp chain points; bounce
;           side contact   : the hero is hurt (unless invulnerable or the
;                            shell was kicked a moment ago)

; Inputs  : push address of the enemy   ([bp+4])
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
HeroMeetsEnemy:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        mov     bx, [bp+4]

        cmp     byte [bx + EN_STATE], ES_SHELL
        jne     .not_resting_shell
        ; ---- shell lying still: kick it ----
        cmp     byte [bx + EN_TIMER], 0
        je      .kick
        jmp     .done                   ; just stopped: give the hero a moment
.kick:
        mov     byte [bx + EN_STATE], ES_SLIDE
        mov     word [bx + EN_SPEED], SHELL_SPEED
        mov     byte [bx + EN_TIMER], KICK_GRACE_FRAMES
        mov     byte [bx + EN_DIR], DIR_RIGHT
        mov     ax, [hero_x]            ; slide away from the hero
        cmp     ax, [bx + EN_X]
        jl      .kick_dir_ok
        mov     byte [bx + EN_DIR], DIR_LEFT
.kick_dir_ok:
        mov     ax, 400
        push    ax
        push    word [bx + EN_X]
        push    word [bx + EN_Y]
        call    AddScoreWithPopup
        mov     ax, SOUND_KICK
        push    ax
        call    PlaySound
        push    bx                      ; kicked by stomping it: small bounce
        call    IsStomp
        cmp     ax, 0
        je      .done
        mov     word [hero_vy], STOMP_BOUNCE
        jmp     .done

.not_resting_shell:
        push    bx
        call    IsStomp
        cmp     ax, 0
        je      .side_contact
        ; ---- stomp ----
        push    word [bx + EN_X]
        push    word [bx + EN_Y]
        call    AwardStomp
        cmp     byte [bx + EN_STATE], ES_SLIDE
        je      .stop_shell
        cmp     byte [bx + EN_TYPE], ENEMY_WALKER
        jne     .make_shell
        mov     byte [bx + EN_STATE], ES_FLAT
        mov     byte [bx + EN_TIMER], FLAT_FRAMES
        jmp     .done
.make_shell:                            ; shellback hides in its shell
.stop_shell:                            ; or a sliding shell stops
        mov     byte [bx + EN_STATE], ES_SHELL
        mov     word [bx + EN_SPEED], 0
        mov     byte [bx + EN_TIMER], KICK_GRACE_FRAMES
        jmp     .done

.side_contact:
        cmp     byte [bx + EN_STATE], ES_SLIDE
        jne     .hurt
        cmp     byte [bx + EN_TIMER], 0
        jne     .done                   ; shell we kicked a moment ago
.hurt:
        call    HurtHero
.done:
        pop     bx
        pop     ax
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; AwardStomp
; Purpose : one more stomp before landing: bounce (higher while Space is
;           held), stomp chain + 1, and the chain points from
;           stomp_points_table. The 11th stomp and later give a 1-UP.
; Inputs  : push x, push y of the enemy (for the score pop-up)
;           ([bp+6] x, [bp+4] y)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
AwardStomp:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        mov     ax, STOMP_BOUNCE
        cmp     byte [key_state + KEY_SPACE], 0
        je      .bounce
        mov     ax, JUMP_SPEED          ; jump key held: higher bounce
.bounce:
        mov     [hero_vy], ax
        mov     byte [hero_on_ground], 0
        inc     byte [hero_stomp_chain]
        mov     bl, [hero_stomp_chain]
        cmp     bl, 10
        ja      .one_up
        dec     bl                      ; stomp 1 -> entry 0
        xor     bh, bh
        shl     bx, 1                   ; word table
        push    word [stomp_points_table + bx]
        push    word [bp+6]
        push    word [bp+4]
        call    AddScoreWithPopup
        jmp     .sound
.one_up:
        call    AddLife
        mov     ax, FX_POPUP
        push    ax
        push    word [bp+6]
        push    word [bp+4]
        mov     ax, POPUP_ONE_UP
        push    ax
        call    SpawnEffect
.sound:
        mov     ax, SOUND_STOMP
        push    ax
        call    PlaySound
        pop     bx
        pop     ax
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; HurtHero
; Purpose : section 5.7. Nothing while invulnerable. Super -> Small with
;           2 seconds of blinking. Small -> dies.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
HurtHero:
        push    ax
        cmp     byte [hero_invuln_timer], 0
        jne     .done
        cmp     byte [hero_form], FORM_SUPER
        jne     .dies
        call    MakeHeroSmall           ; HUD hearts and sprite change at once
        mov     byte [hero_invuln_timer], INVULN_FRAMES
        mov     ax, SOUND_HURT
        push    ax
        call    PlaySound
        jmp     .done
.dies:
        mov     ax, DEATH_BY_ENEMY
        push    ax
        call    KillHero
.done:
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawEnemies
; Purpose : draws every enemy that is on the screen (-16 < screen x < 320).
;           Walkers waddle by mirroring every 8 frames; shellbacks face the
;           way they walk.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawEnemies:
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        mov     bx, enemy_table
        mov     cx, MAX_ENEMIES
.next:
        cmp     byte [bx + EN_TYPE], ENEMY_NONE
        je      .skip
        mov     ax, [bx + EN_X]
        sub     ax, [camera_x]          ; screen x
        cmp     ax, -16
        jle     .skip
        cmp     ax, SCREEN_WIDTH
        jge     .skip
        xor     dx, dx                  ; DX = flags
        cmp     byte [bx + EN_TYPE], ENEMY_WALKER
        jne     .shellback
        mov     si, spr_walker_flat
        cmp     byte [bx + EN_STATE], ES_FLAT
        je      .draw
        mov     si, spr_walker
        test    word [frame_counter], 8
        jz      .draw
        mov     dx, SPR_MIRROR          ; waddle
        jmp     .draw
.shellback:
        mov     si, spr_shell
        cmp     byte [bx + EN_STATE], ES_SHELL
        je      .draw
        cmp     byte [bx + EN_STATE], ES_SLIDE
        je      .draw
        mov     si, spr_shellback
        cmp     byte [bx + EN_DIR], DIR_LEFT
        je      .draw
        mov     dx, SPR_MIRROR          ; the picture faces left
.draw:
        push    ax
        push    word [bx + EN_Y]
        push    si
        push    dx
        call    DrawSprite
.skip:
        add     bx, EN_SIZE
        loop    .next
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret


;#############################################################################
