; MODULE 4 : SPRITES
;#############################################################################

;-----------------------------------------------------------------------------
; DrawSprite
; Purpose : draws a 16 x 16 (or 16 x 32) picture into the frame buffer.
;           * colour 0 is transparent and is never drawn
;           * SPR_MIRROR draws it facing the other way (reads rows backwards)
;           * SPR_TALL   means the picture is 32 rows high
;           * SPR_BLINK  draws it only on every other pair of frames
;           * it is clipped at all four edges (y is clipped at 192 so the
;             bottom black strip is never touched), so x and y may be negative
; Inputs  : push x, push y, push address, push flags
;           ([bp+10] x, [bp+8] y, [bp+6] picture address, [bp+4] flags)
; Outputs : none
; Changes : nothing
; Locals  : [bp-2] first column  [bp-4] columns to draw  [bp-6] first row
;           [bp-8] rows to draw  [bp-10] picture step to the next row
;-----------------------------------------------------------------------------
DrawSprite:
        push    bp
        mov     bp, sp
        sub     sp, 10                  ; room for 5 local words
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        push    di
        push    es

        ; blinking: skip this frame?
        test    word [bp+4], SPR_BLINK
        jz      .no_blink
        test    word [frame_counter], 2
        jz      .no_blink
        jmp     .done                   ; (too far for a conditional jump)
.no_blink:
        mov     dx, 16                  ; DX = height
        test    word [bp+4], SPR_TALL
        jz      .height_ok
        mov     dx, 32
.height_ok:

        ; ---- horizontal clipping ----
        mov     word [bp-2], 0          ; first column
        mov     cx, 16                  ; one past the last column
        mov     bx, [bp+10]             ; x
        cmp     bx, 0
        jge     .x_left_ok
        mov     ax, bx
        neg     ax
        mov     [bp-2], ax              ; skip -x columns
.x_left_ok:
        mov     ax, SCREEN_WIDTH
        sub     ax, bx                  ; columns left before the right edge
        cmp     ax, 16
        jge     .x_right_ok
        mov     cx, ax
.x_right_ok:
        sub     cx, [bp-2]
        cmp     cx, 0
        jg      .some_columns
        jmp     .done                   ; completely off screen
.some_columns:
        mov     [bp-4], cx

        ; ---- vertical clipping ----
        mov     word [bp-6], 0          ; first row
        mov     cx, dx                  ; one past the last row
        mov     bx, [bp+8]              ; y
        cmp     bx, 0
        jge     .y_top_ok
        mov     ax, bx
        neg     ax
        mov     [bp-6], ax
.y_top_ok:
        mov     ax, PLAY_BOTTOM
        sub     ax, bx                  ; rows left before line 192
        cmp     ax, dx
        jge     .y_bottom_ok
        mov     cx, ax
.y_bottom_ok:
        sub     cx, [bp-6]
        cmp     cx, 0
        jle     .done
        mov     [bp-8], cx

        ; ---- where to start reading the picture ----
        mov     ax, [bp-6]
        mov     cl, 4
        shl     ax, cl                  ; first row * 16
        mov     si, [bp+6]
        add     si, ax
        test    word [bp+4], SPR_MIRROR
        jnz     .mirrored
        add     si, [bp-2]              ; normal: left to right
        mov     bx, 1
        mov     ax, 16
        sub     ax, [bp-4]
        mov     [bp-10], ax
        jmp     .source_ready
.mirrored:
        add     si, 15                  ; mirrored: right to left
        sub     si, [bp-2]
        mov     bx, -1
        mov     ax, 16
        add     ax, [bp-4]
        mov     [bp-10], ax
.source_ready:

        ; ---- where to start writing in the frame buffer ----
        mov     ax, [bp+10]
        add     ax, [bp-2]
        push    ax
        mov     ax, [bp+8]
        add     ax, [bp-6]
        push    ax
        call    CalcOffset
        mov     di, ax
        mov     es, [frame_buffer_seg]

        mov     dx, [bp-8]              ; rows to draw
.row:
        mov     cx, [bp-4]              ; pixels in this row
.pixel:
        mov     al, [si]
        cmp     al, 0
        je      .see_through            ; colour 0: leave the background
        mov     [es:di], al
.see_through:
        add     si, bx                  ; +1 or -1 (mirror)
        inc     di
        loop    .pixel
        add     si, [bp-10]             ; picture: start of the next row
        add     di, SCREEN_WIDTH
        sub     di, [bp-4]              ; screen: start of the next line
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
        mov     sp, bp                  ; throw away the local words
        pop     bp
        ret     8


;#############################################################################