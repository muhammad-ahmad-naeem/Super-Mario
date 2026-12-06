; MODULE 12 : BLOCKS, COINS AND POWER-UPS
;#############################################################################

;-----------------------------------------------------------------------------
; HitBlock
; Purpose : the hero's head hit tile (column, row) from below (section 5.9):
;           brick       small: just a bump   super: broken (+50)
;           "?" coin    becomes empty, coin pops out (+200, coins + 1)
;           "?" mushroom becomes empty, a mushroom appears on top
;           others      just a bump sound
;           Only the WORKING map is changed.
; Inputs  : push column, push row       ([bp+6] column, [bp+4] row)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
HitBlock:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        push    dx
        push    word [bp+6]
        push    word [bp+4]
        call    GetTileXY
        mov     cx, ax
        push    cx
        push    dx
        call    GetTile

        cmp     al, TILE_BRICK
        je      .brick
        cmp     al, TILE_QCOIN
        je      .coin_block
        cmp     al, TILE_QMUSHROOM
        je      .mushroom_block
        jmp     .bump

.brick:
        cmp     byte [hero_form], FORM_SUPER
        jne     .bump
        push    word [bp+6]
        push    word [bp+4]
        mov     ax, TILE_SKY
        push    ax
        call    SetTile
        mov     ax, 50
        push    ax
        push    cx
        push    dx
        call    AddScoreWithPopup
        push    cx
        push    dx
        call    SpawnBrickPieces
        mov     ax, SOUND_BREAK
        push    ax
        call    PlaySound
        jmp     .done

.coin_block:
        push    word [bp+6]
        push    word [bp+4]
        mov     ax, TILE_EMPTY
        push    ax
        call    SetTile
        mov     ax, FX_COIN
        push    ax
        push    cx
        mov     ax, dx
        sub     ax, TILE_SIZE
        push    ax
        xor     ax, ax
        push    ax
        call    SpawnEffect
        push    cx
        mov     ax, dx
        sub     ax, TILE_SIZE
        push    ax
        call    CollectCoin
        jmp     .done

.mushroom_block:
        push    word [bp+6]
        push    word [bp+4]
        mov     ax, TILE_EMPTY
        push    ax
        call    SetTile
        push    cx
        mov     ax, dx
        sub     ax, TILE_SIZE
        push    ax
        call    SpawnMushroom
        mov     ax, SOUND_POWER
        push    ax
        call    PlaySound
        jmp     .done

.bump:
        mov     ax, SOUND_BUMP
        push    ax
        call    PlaySound
.done:
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     4

;-----------------------------------------------------------------------------
; GetTileXY
; Purpose : pixel position of a tile: x = column * 16, y = row * 16.
; Inputs  : push column, push row       ([bp+6] column, [bp+4] row)
; Outputs : AX = x, DX = y
; Changes : AX and DX
;-----------------------------------------------------------------------------
GetTileXY:
        push    bp
        mov     bp, sp
        push    cx
        mov     cl, 4
        mov     ax, [bp+6]
        shl     ax, cl
        mov     dx, [bp+4]
        shl     dx, cl
        pop     cx
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; CollectCoin
; Purpose : +200 points, coins + 1. At 100 coins: +1 life and coins = 0.
; Inputs  : push x, push y (where the score pop-up appears)
;           ([bp+6] x, [bp+4] y)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
CollectCoin:
        push    bp
        mov     bp, sp
        push    ax
        mov     ax, 200
        push    ax
        push    word [bp+6]
        push    word [bp+4]
        call    AddScoreWithPopup
        mov     ax, SOUND_COIN
        push    ax
        call    PlaySound
        inc     word [coins]
        cmp     word [coins], COINS_FOR_LIFE
        jb      .done
        mov     word [coins], 0
        call    AddLife
.done:
        pop     ax
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; CollectMapCoins
; Purpose : takes every coin tile that the hero's hitbox overlaps (tested at
;           the corners and at the middle of both sides).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
CollectMapCoins:
        push    ax
        push    bx
        push    cx
        push    dx
        mov     bx, [hero_x]
        add     bx, HITBOX_LEFT
        mov     cx, [hero_x]
        add     cx, HITBOX_RIGHT
        mov     dx, [hero_y]
        push    bx
        push    dx
        call    TryCoinAt
        push    cx
        push    dx
        call    TryCoinAt
        mov     ax, [hero_height]
        shr     ax, 1
        add     dx, ax
        push    bx
        push    dx
        call    TryCoinAt
        push    cx
        push    dx
        call    TryCoinAt
        mov     dx, [hero_y]
        add     dx, [hero_height]
        dec     dx
        push    bx
        push    dx
        call    TryCoinAt
        push    cx
        push    dx
        call    TryCoinAt
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; TryCoinAt
; Purpose : if the tile under pixel (px, py) is a coin, it becomes sky in the
;           working map and is collected.
; Inputs  : push px, push py            ([bp+6] px, [bp+4] py)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
TryCoinAt:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        push    dx
        push    word [bp+6]
        push    word [bp+4]
        call    GetTile
        cmp     ax, TILE_COIN
        jne     .done
        mov     cl, 4
        mov     bx, [bp+6]
        shr     bx, cl
        mov     dx, [bp+4]
        shr     dx, cl
        push    bx
        push    dx
        mov     ax, TILE_SKY
        push    ax
        call    SetTile
        shl     bx, cl
        shl     dx, cl
        push    bx
        push    dx
        call    CollectCoin
.done:
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; SpawnMushroom
; Purpose : puts a mushroom in a free slot of item_table. It starts moving
;           right at 1 px/frame.
; Inputs  : push x, push y              ([bp+6] x, [bp+4] y)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
SpawnMushroom:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        mov     bx, item_table
        mov     cx, MAX_ITEMS
.find:
        cmp     byte [bx + EN_TYPE], ENEMY_NONE
        je      .found
        add     bx, EN_SIZE
        loop    .find
        jmp     .done
.found:
        mov     byte [bx + EN_TYPE], ITEM_MUSHROOM
        mov     byte [bx + EN_STATE], ES_WALK
        mov     ax, [bp+6]
        mov     [bx + EN_X], ax
        mov     ax, [bp+4]
        mov     [bx + EN_Y], ax
        mov     byte [bx + EN_XFRAC], 0
        mov     byte [bx + EN_YFRAC], 0
        mov     byte [bx + EN_DIR], DIR_RIGHT
        mov     word [bx + EN_VY], 0
        mov     word [bx + EN_SPEED], MUSHROOM_SPEED
        mov     byte [bx + EN_ONGROUND], 0
.done:
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     4
;-----------------------------------------------------------------------------
; UpdateItems
; Purpose : frame step 4 for mushrooms: move (walls turn them, gravity pulls
;           them), remove them when they fall into a pit or leave the screen
;           on the left.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
UpdateItems:
        push    ax
        push    bx
        push    cx
        mov     bx, item_table
        mov     cx, MAX_ITEMS
.next:
        cmp     byte [bx + EN_TYPE], ENEMY_NONE
        je      .skip
        push    bx
        xor     ax, ax
        push    ax
        call    MoveEntity
        cmp     word [bx + EN_Y], SCREEN_HEIGHT
        jge     .remove
        mov     ax, [camera_x]
        sub     ax, 16
        cmp     [bx + EN_X], ax
        jge     .skip
.remove:
        mov     byte [bx + EN_TYPE], ENEMY_NONE
.skip:
        add     bx, EN_SIZE
        loop    .next
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; ResolveHeroVsItems
; Purpose : frame step 5 for mushrooms: touching one gives +1000 and turns a
;           small hero into a super hero (HP 2).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
ResolveHeroVsItems:
        push    ax
        push    bx
        push    cx
        mov     bx, item_table
        mov     cx, MAX_ITEMS
.next:
        cmp     byte [bx + EN_TYPE], ENEMY_NONE
        je      .skip
        push    bx
        call    HeroTouchesEntity
        cmp     ax, 0
        je      .skip
        mov     byte [bx + EN_TYPE], ENEMY_NONE
        mov     ax, 1000
        push    ax
        push    word [bx + EN_X]
        push    word [bx + EN_Y]
        call    AddScoreWithPopup
        call    MakeHeroSuper
        mov     ax, SOUND_POWER
        push    ax
        call    PlaySound
.skip:
        add     bx, EN_SIZE
        loop    .next
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawItems
; Purpose : draws the mushrooms that are on the screen.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawItems:
        push    ax
        push    bx
        push    cx
        mov     bx, item_table
        mov     cx, MAX_ITEMS
.next:
        cmp     byte [bx + EN_TYPE], ENEMY_NONE
        je      .skip
        mov     ax, [bx + EN_X]
        sub     ax, [camera_x]
        push    ax
        push    word [bx + EN_Y]
        mov     ax, spr_mushroom
        push    ax
        xor     ax, ax
        push    ax
        call    DrawSprite
.skip:
        add     bx, EN_SIZE
        loop    .next
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; SpawnEffect
; Purpose : adds a short visual effect in a free slot of effect_table:
;           FX_POPUP : points rising for 24 frames (value = points)
;           FX_COIN  : a coin jumping out of a "?" block
;           FX_PIECE : one of four brick pieces (value 0..3 = direction)
; Inputs  : push type, push x, push y, push value
;           ([bp+10] type, [bp+8] x, [bp+6] y, [bp+4] value)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
SpawnEffect:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        mov     bx, effect_table
        mov     cx, MAX_EFFECTS
.find:
        cmp     byte [bx + FX_TYPE], FX_NONE
        je      .found
        add     bx, FX_SIZE
        loop    .find
        jmp     .done
.found:
        mov     al, [bp+10]
        mov     [bx + FX_TYPE], al
        mov     ax, [bp+8]
        mov     [bx + FX_X], ax
        mov     ax, [bp+6]
        mov     [bx + FX_Y], ax
        mov     ax, [bp+4]
        mov     [bx + FX_VALUE], ax
        mov     word [bx + FX_VX], 0
        cmp     byte [bp+10], FX_POPUP
        jne     .not_popup
        mov     word [bx + FX_VY], -1
        mov     byte [bx + FX_TIMER], 24
        jmp     .done
.not_popup:
        cmp     byte [bp+10], FX_COIN
        jne     .piece
        mov     word [bx + FX_VY], -6
        mov     byte [bx + FX_TIMER], 12
        jmp     .done
.piece:
        mov     byte [bx + FX_TIMER], 30
        mov     word [bx + FX_VX], -2
        test    word [bp+4], 1
        jz      .piece_vy
        mov     word [bx + FX_VX], 2
.piece_vy:
        mov     word [bx + FX_VY], -6
        test    word [bp+4], 2
        jz      .done
        mov     word [bx + FX_VY], -3
.done:
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     8


;-----------------------------------------------------------------------------
; SpawnBrickPieces
; Purpose : four pieces fly out of a broken brick.
; Inputs  : push x, push y of the brick ([bp+6] x, [bp+4] y)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
SpawnBrickPieces:
        push    bp
        mov     bp, sp
        push    ax
        push    cx
        xor     cx, cx
.next_piece:
        mov     ax, FX_PIECE
        push    ax
        mov     ax, [bp+6]
        add     ax, 6
        push    ax
        mov     ax, [bp+4]
        add     ax, 6
        push    ax
        push    cx
        call    SpawnEffect
        inc     cx
        cmp     cx, 4
        jb      .next_piece
        pop     cx
        pop     ax
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; UpdateEffects
; Purpose : moves every effect, pulls coins and pieces down (+1 px/frame
;           every frame), counts down and frees finished effects.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
UpdateEffects:
        push    ax
        push    bx
        push    cx
        mov     bx, effect_table
        mov     cx, MAX_EFFECTS
.next:
        cmp     byte [bx + FX_TYPE], FX_NONE
        je      .skip
        mov     ax, [bx + FX_VX]
        add     [bx + FX_X], ax
        mov     ax, [bx + FX_VY]
        add     [bx + FX_Y], ax
        cmp     byte [bx + FX_TYPE], FX_POPUP
        je      .count_down
        inc     word [bx + FX_VY]
.count_down:
        dec     byte [bx + FX_TIMER]
        jnz     .skip
        mov     byte [bx + FX_TYPE], FX_NONE
.skip:
        add     bx, FX_SIZE
        loop    .next
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawEffects
; Purpose : draws score pop-ups, jumping coins and brick pieces.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawEffects:
        push    ax
        push    bx
        push    cx
        push    dx
        mov     bx, effect_table
        mov     cx, MAX_EFFECTS
.next:
        cmp     byte [bx + FX_TYPE], FX_NONE
        je      .skip
        mov     dx, [bx + FX_X]
        sub     dx, [camera_x]
        cmp     byte [bx + FX_TYPE], FX_POPUP
        je      .popup
        cmp     byte [bx + FX_TYPE], FX_COIN
        je      .coin
        push    dx
        push    word [bx + FX_Y]
        mov     ax, 5
        push    ax
        push    ax
        mov     ax, COL_DARKRED
        push    ax
        call    FillRect
        mov     ax, dx
        inc     ax
        push    ax
        mov     ax, [bx + FX_Y]
        inc     ax
        push    ax
        mov     ax, 3
        push    ax
        push    ax
        mov     ax, COL_ORANGE
        push    ax
        call    FillRect
        jmp     .skip
.coin:
        push    dx
        push    word [bx + FX_Y]
        mov     ax, spr_coin
        push    ax
        xor     ax, ax
        push    ax
        call    DrawSprite
        jmp     .skip
.popup:
        cmp     word [bx + FX_VALUE], POPUP_ONE_UP
        jne     .points
        push    dx
        push    word [bx + FX_Y]
        mov     ax, str_one_up
        push    ax
        mov     ax, COL_LIGHTGREEN
        push    ax
        mov     ax, 1
        push    ax
        call    DrawText
        jmp     .skip
.points:
        push    dx
        push    word [bx + FX_Y]
        push    word [bx + FX_VALUE]
        xor     ax, ax
        push    ax
        mov     ax, 1
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber
.skip:
        add     bx, FX_SIZE
        dec     cx
        jz      .finished
        jmp     .next
.finished:
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret

;#############################################################################
