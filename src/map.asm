; MODULE 3 : LEVEL MAP AND TILE DRAWING
;#############################################################################

;-----------------------------------------------------------------------------
; MapIndex
; Purpose : position of (column, row) inside the map table:
;           index = row * 60 + column. Fast multiplication with shifts:
;           row * 60 = row * 64 - row * 4.
; Inputs  : push column, push row       ([bp+6] column, [bp+4] row)
; Outputs : AX = index
; Changes : AX only
;-----------------------------------------------------------------------------
MapIndex:
        push    bp
        mov     bp, sp
        push    cx
        push    dx
        mov     ax, [bp+4]              ; row
        mov     cl, 2
        shl     ax, cl                  ; row * 4
        mov     dx, ax
        mov     cl, 4
        shl     ax, cl                  ; row * 64
        sub     ax, dx                  ; row * 60
        add     ax, [bp+6]              ; + column
        pop     dx
        pop     cx
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; GetTile
; Purpose : tells which tile is under a pixel of the world. All collision and
;           block logic asks this procedure.
;           Left of 0 or right of the level  -> TILE_GROUND (a solid wall)
;           Above 0 or below the map         -> TILE_SKY    (empty)
; Inputs  : push px, push py            ([bp+6] px, [bp+4] py)
; Outputs : AX = tile code
; Changes : AX only
;-----------------------------------------------------------------------------
GetTile:
        push    bp
        mov     bp, sp
        push    bx
        push    cx
        mov     ax, [bp+6]              ; px
        cmp     ax, 0
        jl      .wall
        cmp     ax, LEVEL_WIDTH
        jge     .wall
        mov     ax, [bp+4]              ; py
        cmp     ax, 0
        jl      .sky
        cmp     ax, PLAY_BOTTOM
        jge     .sky
        mov     cl, 4
        shr     ax, cl                  ; row    = py / 16
        mov     bx, [bp+6]
        shr     bx, cl                  ; column = px / 16
        push    bx
        push    ax
        call    MapIndex
        mov     bx, ax
        mov     al, [level_working + bx]
        xor     ah, ah
        jmp     .done
.wall:
        mov     ax, TILE_GROUND
        jmp     .done
.sky:
        mov     ax, TILE_SKY
.done:
        pop     cx
        pop     bx
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; IsSolidAt
; Purpose : 1 if the tile under the pixel is solid, otherwise 0.
; Inputs  : push px, push py            ([bp+6] px, [bp+4] py)
; Outputs : AX = 1 or 0
; Changes : AX only
;-----------------------------------------------------------------------------
IsSolidAt:
        push    bp
        mov     bp, sp
        push    bx
        push    word [bp+6]
        push    word [bp+4]
        call    GetTile
        mov     bx, ax
        mov     al, [tile_is_solid + bx]
        xor     ah, ah
        pop     bx
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; SetTile
; Purpose : changes one tile of the WORKING map (the original never changes).
; Inputs  : push column, push row, push tile code
;           ([bp+8] column, [bp+6] row, [bp+4] code)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
SetTile:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    word [bp+8]
        push    word [bp+6]
        call    MapIndex
        mov     bx, ax
        mov     al, [bp+4]
        mov     [level_working + bx], al
        pop     bx
        pop     ax
        pop     bp
        ret     6


;-----------------------------------------------------------------------------
; ResetMap
; Purpose : copies the original map over the working map with one block move
;           (REP MOVSW), so every brick, block and coin comes back.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
ResetMap:
        push    cx
        push    si
        push    di
        push    es
        push    ds
        pop     es                      ; ES = DS = our segment
        mov     si, level_original
        mov     di, level_working
        mov     cx, MAP_SIZE/2          ; 720 bytes = 360 words
        cld
        rep     movsw
        pop     es
        pop     di
        pop     si
        pop     cx
        ret


;-----------------------------------------------------------------------------
; DrawTile
; Purpose : draws one 16 x 16 tile at a screen position.
;           Solid looking tiles (ground, bricks ...) are copied row by row with
;           REP MOVSW. Tiles with see-through parts go through DrawSprite.
;           Tiles may hang over the left or right edge; they are clipped.
; Inputs  : push screen x, push screen y, push tile code
;           ([bp+8] x, [bp+6] y, [bp+4] code)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawTile:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        push    di
        push    es

        mov     bx, [bp+4]              ; tile code
        cmp     bx, TILE_SKY
        je      .nothing                ; sky: nothing to draw
        cmp     bx, TILE_COUNT
        jb      .known_tile
.nothing:
        jmp     .done                   ; sky or an unknown code
.known_tile:
        mov     dl, [tile_is_opaque + bx]
        shl     bx, 1
        mov     si, [tile_graphics + bx]        ; SI = picture of this tile
        cmp     dl, 0
        jne     .opaque

        ; see-through tile: let DrawSprite skip colour 0
        push    word [bp+8]
        push    word [bp+6]
        push    si
        xor     ax, ax                  ; no flags
        push    ax
        call    DrawSprite
        jmp     .done

.opaque:
        mov     ax, [bp+8]              ; AX = x
        mov     cx, TILE_SIZE           ; CX = pixels per row to copy
        cmp     ax, 0
        jge     .left_ok
        add     cx, ax                  ; part of the tile is left of the screen
        sub     si, ax                  ; skip those pixels in the picture
        xor     ax, ax
.left_ok:
        mov     dx, SCREEN_WIDTH
        sub     dx, ax                  ; room left on this line
        cmp     cx, dx
        jle     .right_ok
        mov     cx, dx                  ; cut what hangs over the right edge
.right_ok:
        cmp     cx, 0
        jle     .done
        mov     bx, cx                  ; BX = width to copy (kept for each row)
        push    ax
        push    word [bp+6]
        call    CalcOffset
        mov     di, ax
        mov     es, [frame_buffer_seg]
        mov     dx, TILE_SIZE           ; 16 rows
        cld
        cmp     bx, TILE_SIZE
        jne     .row                    ; tile is cut: use the general loop
.full_row:                              ; whole tile visible: 8 words per row
        mov     cx, TILE_SIZE/2
        rep     movsw                   ; SI moves to the next picture row
        add     di, SCREEN_WIDTH-TILE_SIZE
        dec     dx
        jnz     .full_row
        jmp     .done
.row:
        push    si
        push    di
        mov     cx, bx
        shr     cx, 1                   ; copy words ...
        rep     movsw
        jnc     .even                   ; ... and one more byte if width is odd
        movsb
.even:
        pop     di
        pop     si
        add     si, TILE_SIZE           ; next row of the picture
        add     di, SCREEN_WIDTH        ; next line of the screen
        dec     dx
        jnz     .row
.done:
        pop     es
        pop     di
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     6


;-----------------------------------------------------------------------------
; DrawMap
; Purpose : draws the visible part of the level (rows 1 to 11; row 0 is the
;           HUD). The first column is camera_x / 16 (shift right by 4) and it
;           starts at screen x = -(camera_x mod 16) (mask with 15), so the
;           picture scrolls one pixel at a time.
; Inputs  : none (reads camera_x and level_working)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawMap:
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        push    di

        mov     bx, [camera_x]
        mov     cl, 4
        shr     bx, cl                  ; BX = first visible column
        mov     dx, TILE_SIZE           ; DX = screen y, start with row 1
.row_loop:
        ; SI -> first visible tile of this row in the working map
        mov     ax, dx
        mov     cl, 4
        shr     ax, cl                  ; AX = row number
        push    bx
        push    ax
        call    MapIndex
        mov     si, ax
        add     si, level_working
        ; DI = screen x of the first column
        mov     di, [camera_x]
        and     di, 15
        neg     di
        ; CX = number of columns: 21, or fewer near the end of the level
        mov     cx, MAP_COLS
        sub     cx, bx
        cmp     cx, VISIBLE_COLS
        jbe     .col_loop
        mov     cx, VISIBLE_COLS
.col_loop:
        mov     al, [si]
        xor     ah, ah
        cmp     al, TILE_SKY
        je      .next_col               ; sky is already there (frame clear)
        push    di
        push    dx
        push    ax
        call    DrawTile
.next_col:
        inc     si
        add     di, TILE_SIZE
        loop    .col_loop
        add     dx, TILE_SIZE
        cmp     dx, PLAY_BOTTOM
        jb      .row_loop

        pop     di
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret


;#############################################################################