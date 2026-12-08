; MODULE 10 : COLLISION DETECTION
;#############################################################################

;-----------------------------------------------------------------------------
; HeroSideBlocked
; Purpose : is there a solid tile at column px, at the hero's top, middle or
;           bottom? (three points are enough because they are never more
;           than 16 pixels apart)
; Inputs  : push px                     ([bp+4] px)
; Outputs : AX = 1 blocked, 0 free
; Changes : AX only
;-----------------------------------------------------------------------------
HeroSideBlocked:
        push    bp
        mov     bp, sp
        push    bx
        push    dx
        mov     bx, [hero_y]            ; top
        push    word [bp+4]
        push    bx
        call    IsSolidAt
        cmp     ax, 0
        jne     .done
        mov     dx, [hero_height]       ; middle
        shr     dx, 1
        add     dx, bx
        push    word [bp+4]
        push    dx
        call    IsSolidAt
        cmp     ax, 0
        jne     .done
        mov     dx, bx                  ; bottom line
        add     dx, [hero_height]
        dec     dx
        push    word [bp+4]
        push    dx
        call    IsSolidAt
.done:
        pop     dx
        pop     bx
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; HeroRowBlocked
; Purpose : is there a solid tile on line py under the left or the right
;           edge of the hero's hitbox? (used for feet and head)
; Inputs  : push py                     ([bp+4] py)
; Outputs : AX = 1 blocked, 0 free
; Changes : AX only
;-----------------------------------------------------------------------------
HeroRowBlocked:
        push    bp
        mov     bp, sp
        push    bx
        mov     bx, [hero_x]
        add     bx, HITBOX_LEFT
        push    bx
        push    word [bp+4]
        call    IsSolidAt
        cmp     ax, 0
        jne     .done
        mov     bx, [hero_x]
        add     bx, HITBOX_RIGHT
        push    bx
        push    word [bp+4]
        call    IsSolidAt
.done:
        pop     bx
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; RectsOverlap
; Purpose : rectangle overlap test used for every entity collision.
;           They overlap when  x1 < x2 + w2  and  x2 < x1 + w1
;                         and  y1 < y2 + h2  and  y2 < y1 + h1
; Inputs  : push x1, y1, w1, h1, x2, y2, w2, h2   (in this order)
;           [bp+18] x1 [bp+16] y1 [bp+14] w1 [bp+12] h1
;           [bp+10] x2 [bp+8]  y2 [bp+6]  w2 [bp+4]  h2
; Outputs : AX = 1 overlap, 0 no overlap
; Changes : AX only
;-----------------------------------------------------------------------------
RectsOverlap:
        push    bp
        mov     bp, sp
        push    bx
        xor     ax, ax                  ; assume "no"
        mov     bx, [bp+10]
        add     bx, [bp+6]
        cmp     [bp+18], bx             ; x1 < x2 + w2 ?
        jge     .done
        mov     bx, [bp+18]
        add     bx, [bp+14]
        cmp     [bp+10], bx             ; x2 < x1 + w1 ?
        jge     .done
        mov     bx, [bp+8]
        add     bx, [bp+4]
        cmp     [bp+16], bx             ; y1 < y2 + h2 ?
        jge     .done
        mov     bx, [bp+16]
        add     bx, [bp+12]
        cmp     [bp+8], bx              ; y2 < y1 + h1 ?
        jge     .done
        mov     ax, 1
.done:
        pop     bx
        pop     bp
        ret     16


;-----------------------------------------------------------------------------
; HeroTouchesEntity
; Purpose : does the hero's hitbox overlap an enemy or a mushroom?
;           Entity box = 12 x 13 inside its 16 x 16 picture.
; Inputs  : push address of the record  ([bp+4])
; Outputs : AX = 1 or 0
; Changes : AX only
;-----------------------------------------------------------------------------
HeroTouchesEntity:
        push    bp
        mov     bp, sp
        push    bx
        mov     bx, [bp+4]
        mov     ax, [hero_x]
        add     ax, HITBOX_LEFT
        push    ax                      ; x1
        push    word [hero_y]           ; y1
        mov     ax, HITBOX_WIDTH
        push    ax                      ; w1
        push    word [hero_height]      ; h1
        mov     ax, [bx + EN_X]
        add     ax, 2
        push    ax                      ; x2
        mov     ax, [bx + EN_Y]
        add     ax, 3
        push    ax                      ; y2
        mov     ax, 12
        push    ax                      ; w2
        mov     ax, 13
        push    ax                      ; h2
        call    RectsOverlap
        pop     bx
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; IsStomp
; Purpose : the stomp test of section 5.6: the hero is moving down AND in the
;           previous frame his feet were above the upper half of the enemy.
; Inputs  : push address of the enemy   ([bp+4])
; Outputs : AX = 1 stomp, 0 side or bottom contact
; Changes : AX only
;-----------------------------------------------------------------------------
IsStomp:
        push    bp
        mov     bp, sp
        push    bx
        push    cx
        push    dx
        mov     bx, [bp+4]
        xor     ax, ax
        cmp     word [hero_vy], 0
        jle     .done                   ; not moving down
        mov     dx, [hero_prev_y]
        add     dx, [hero_height]       ; feet in the previous frame
        mov     cx, [bx + EN_Y]
        add     cx, 8                   ; middle of the enemy
        cmp     dx, cx
        jg      .done
        mov     ax, 1
.done:
        pop     dx
        pop     cx
        pop     bx
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; CheckDeathAndFlag
; Purpose : frame step 7. Pit (top of the hero at y >= 192), clock at 0, and
;           the flag pole. Changes the state when one of them happens.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
CheckDeathAndFlag:
        push    ax
        cmp     byte [game_state], STATE_PLAYING
        jne     .done                   ; an enemy already killed him
        cmp     word [hero_y], PLAY_BOTTOM
        jl      .no_pit
        mov     ax, DEATH_BY_PIT
        push    ax
        call    KillHero
        jmp     .done
.no_pit:
        cmp     word [time_left], 0
        jne     .time_ok
        mov     ax, DEATH_BY_ENEMY      ; same animation as an enemy hit
        push    ax
        call    KillHero
        jmp     .done
.time_ok:
        call    CheckFlagPole
.done:
        pop     ax
        ret


;-----------------------------------------------------------------------------
; CheckFlagPole
; Purpose : if the centre column of the hero touches a pole tile, give the
;           flag points (by the row of his feet, flag_points_by_row) and start
;           the win sequence.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
CheckFlagPole:
        push    ax
        push    bx
        push    cx
        push    dx
        mov     bx, [hero_x]
        add     bx, 8                   ; centre column of the hero
        mov     dx, [hero_y]            ; top
        push    bx
        push    dx
        call    GetTile
        cmp     ax, TILE_POLE
        je      .touched
        mov     ax, [hero_height]       ; middle
        shr     ax, 1
        add     dx, ax
        push    bx
        push    dx
        call    GetTile
        cmp     ax, TILE_POLE
        je      .touched
        mov     dx, [hero_y]            ; bottom
        add     dx, [hero_height]
        dec     dx
        push    bx
        push    dx
        call    GetTile
        cmp     ax, TILE_POLE
        jne     .done
.touched:
        mov     ax, [hero_y]
        add     ax, [hero_height]
        dec     ax                      ; bottom line of the hero
        cmp     ax, 0
        jge     .not_above
        xor     ax, ax
.not_above:
        mov     cl, 4
        shr     ax, cl                  ; map row of his feet
        cmp     ax, MAP_ROWS-1
        jbe     .row_ok
        mov     ax, MAP_ROWS-1
.row_ok:
        mov     bx, ax
        shl     bx, 1                   ; word table
        push    word [flag_points_by_row + bx]
        push    word [hero_x]
        push    word [hero_y]
        call    AddScoreWithPopup
        call    StartWinSequence
.done:
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret

;#############################################################################
