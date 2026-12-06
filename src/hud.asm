; MODULE 13 : SCORE, HEALTH, LIVES, TEXT AND HUD
;#############################################################################

;-----------------------------------------------------------------------------
; AddScore
; Purpose : the one place where points are added. The score is 32 bits
;           (score_hi:score_lo) because it can go past 65,535: ADD the low
;           word, then ADC adds the carry into the high word. The result is
;           clamped to 999,999.
; Inputs  : push points                 ([bp+4])
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
AddScore:
        push    bp
        mov     bp, sp
        push    ax
        mov     ax, [bp+4]
        add     [score_lo], ax
        adc     word [score_hi], 0
        cmp     word [score_hi], MAX_SCORE_HI
        jb      .done
        ja      .clamp
        cmp     word [score_lo], MAX_SCORE_LO
        jbe     .done
.clamp:
        mov     word [score_hi], MAX_SCORE_HI
        mov     word [score_lo], MAX_SCORE_LO
.done:
        pop     ax
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; AddScoreWithPopup
; Purpose : AddScore plus a small number that rises from where it happened.
; Inputs  : push points, push x, push y ([bp+8] points, [bp+6] x, [bp+4] y)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
AddScoreWithPopup:
        push    bp
        mov     bp, sp
        push    ax
        push    word [bp+8]
        call    AddScore
        mov     ax, FX_POPUP
        push    ax
        push    word [bp+6]
        push    word [bp+4]
        push    word [bp+8]
        call    SpawnEffect
        pop     ax
        pop     bp
        ret     6


;-----------------------------------------------------------------------------
; AddLife
; Purpose : one more life, but never more than 99.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
AddLife:
        push    ax
        cmp     word [lives], MAX_LIVES
        jae     .done
        inc     word [lives]
        mov     ax, SOUND_ONE_UP
        push    ax
        call    PlaySound
.done:
        pop     ax
        ret


;-----------------------------------------------------------------------------
; CopyBiosFont
; Purpose : asks the BIOS where its 8x8 character shapes are
;           (INT 10h, AX = 1130h, BH = 3 -> ES:BP) and copies the first 128
;           characters into font_data with REP MOVSB, so our text routine can
;           draw letters into the frame buffer.
; Inputs  : none        Outputs : font_data        Changes : nothing
;-----------------------------------------------------------------------------
CopyBiosFont:
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        push    di
        push    bp
        push    ds
        push    es
        mov     ax, 0x1130
        mov     bh, 0x03                ; the 8x8 font, characters 0..127
        int     0x10                    ; ES:BP -> font
        mov     si, bp
        mov     ax, es
        mov     ds, ax                  ; DS:SI = BIOS font
        mov     ax, cs
        mov     es, ax
        mov     di, font_data           ; ES:DI = our copy
        mov     cx, 128*8
        cld
        rep     movsb
        pop     es
        pop     ds
        pop     bp
        pop     di
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawGlyph
; Purpose : draws one 8 x 8 character picture (one bit per pixel, bit 7 is
;           the left pixel). Scale 1 writes pixels directly; a bigger scale
;           draws every bit as a scale x scale square.
; Inputs  : push x, push y, push glyph address, push colour, push scale
;           ([bp+12] x [bp+10] y [bp+8] glyph [bp+6] colour [bp+4] scale)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawGlyph:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        push    dx
        push    si
        push    di
        push    es
        mov     si, [bp+8]
        cmp     word [bp+4], 1
        jne     .scaled

        ; ---- scale 1: the whole letter must be on the screen ----
        cmp     word [bp+12], SCREEN_WIDTH-8
        ja      .done                   ; (unsigned: negative x is huge)
        cmp     word [bp+10], SCREEN_HEIGHT-8
        ja      .done
        push    word [bp+12]
        push    word [bp+10]
        call    CalcOffset
        mov     di, ax
        mov     es, [frame_buffer_seg]
        mov     al, [bp+6]              ; colour
        mov     dx, 8                   ; 8 rows
.fast_row:
        mov     bl, [si]                ; bits of this row
        inc     si
        mov     cx, di                  ; remember where this row starts
.fast_pixel:
        or      bl, bl
        jz      .fast_row_done          ; no more pixels in this row
        shl     bl, 1                   ; next bit goes into the carry flag
        jnc     .fast_skip
        mov     [es:di], al
.fast_skip:
        inc     di
        jmp     .fast_pixel
.fast_row_done:
        mov     di, cx
        add     di, SCREEN_WIDTH        ; start of the next row
        dec     dx
        jnz     .fast_row
        jmp     .done

        ; ---- bigger scale: FillRect for every set bit (it clips) ----
.scaled:
        mov     dx, [bp+10]             ; DX = y of this row
        mov     bh, 8                   ; rows left
.big_row:
        mov     bl, [si]
        inc     si
        mov     ax, [bp+12]             ; AX = x of this column
        mov     ch, 8                   ; columns left
.big_pixel:
        shl     bl, 1
        jnc     .big_skip
        push    ax
        push    dx
        push    word [bp+4]
        push    word [bp+4]
        push    word [bp+6]
        call    FillRect
.big_skip:
        add     ax, [bp+4]
        dec     ch
        jnz     .big_pixel
        add     dx, [bp+4]
        dec     bh
        jnz     .big_row
.done:
        pop     es
        pop     di
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     10


;-----------------------------------------------------------------------------
; DrawText
; Purpose : draws a text that ends with a 0 byte, one character after the
;           other (8 x scale pixels apart).
; Inputs  : push x, push y, push text address, push colour, push scale
;           ([bp+12] x [bp+10] y [bp+8] text [bp+6] colour [bp+4] scale)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawText:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        push    si
        mov     si, [bp+8]
        mov     bx, [bp+12]             ; BX = x of the next character
        mov     cl, 3
.next_char:
        mov     al, [si]
        cmp     al, 0
        je      .done
        and     ax, 0x007F              ; only the 128 characters we copied
        shl     ax, cl                  ; * 8 bytes per character
        add     ax, font_data
        push    bx
        push    word [bp+10]
        push    ax
        push    word [bp+6]
        push    word [bp+4]
        call    DrawGlyph
        mov     ax, [bp+4]
        shl     ax, cl                  ; 8 * scale
        add     bx, ax
        inc     si
        jmp     .next_char
.done:
        pop     si
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     10


;-----------------------------------------------------------------------------
; StringLength
; Purpose : counts the characters of a 0 ended text.
; Inputs  : push text address           ([bp+4])
; Outputs : AX = length
; Changes : AX only
;-----------------------------------------------------------------------------
StringLength:
        push    bp
        mov     bp, sp
        push    si
        mov     si, [bp+4]
        xor     ax, ax
.count:
        cmp     byte [si], 0
        je      .done
        inc     ax
        inc     si
        jmp     .count
.done:
        pop     si
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; DrawTextCentered
; Purpose : DrawText with x chosen so the text sits in the middle:
;           x = (320 - length * 8 * scale) / 2
; Inputs  : push y, push text address, push colour, push scale
;           ([bp+10] y [bp+8] text [bp+6] colour [bp+4] scale)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawTextCentered:
        push    bp
        mov     bp, sp
        push    ax
        push    cx
        push    dx
        push    word [bp+8]
        call    StringLength
        mov     cl, 3
        shl     ax, cl                  ; length * 8
        mul     word [bp+4]             ; * scale  (DX:AX, DX is 0 here)
        mov     dx, SCREEN_WIDTH
        sub     dx, ax
        sar     dx, 1                   ; half of the space that is left
        push    dx
        push    word [bp+10]
        push    word [bp+8]
        push    word [bp+6]
        push    word [bp+4]
        call    DrawText
        pop     dx
        pop     cx
        pop     ax
        pop     bp
        ret     8


;-----------------------------------------------------------------------------
; NumberToText
; Purpose : turns a 32-bit number into decimal digits by dividing by 10 again
;           and again. Each remainder is one digit (last digit first), so the
;           remainders are PUSHed and then POPped in reverse order.
;           High word first:  hi / 10 -> new hi, remainder R
;           then low word:    (R:lo) / 10 -> new lo, digit
;           (two small divisions, so DIV never overflows)
; Inputs  : push low word, push high word, push minimum digits
;           ([bp+8] low, [bp+6] high, [bp+4] minimum digits, zero padded)
; Outputs : AX = address of the text (number_buffer, ends with 0)
; Changes : AX only
;-----------------------------------------------------------------------------
NumberToText:
        push    bp
        mov     bp, sp
        push    bx
        push    cx
        push    dx
        push    si
        push    di
        mov     si, [bp+8]              ; SI = low word
        mov     di, [bp+6]              ; DI = high word
        mov     bx, 10
        xor     cx, cx                  ; digits made so far
.divide:
        mov     ax, di
        xor     dx, dx
        div     bx                      ; high word / 10
        mov     di, ax
        mov     ax, si
        div     bx                      ; (remainder:low word) / 10
        mov     si, ax
        push    dx                      ; DX = one digit (0..9)
        inc     cx
        mov     ax, si
        or      ax, di
        jnz     .divide                 ; number not finished yet
        cmp     cx, [bp+4]
        jb      .divide                 ; add leading zeros
        mov     di, number_buffer
.store:
        pop     ax
        add     al, '0'                 ; digit -> ASCII character
        mov     [di], al
        inc     di
        loop    .store
        mov     byte [di], 0
        mov     ax, number_buffer
        pop     di
        pop     si
        pop     dx
        pop     cx
        pop     bx
        pop     bp
        ret     6


;-----------------------------------------------------------------------------
; DrawNumber
; Purpose : NumberToText followed by DrawText at scale 1.
; Inputs  : push x, push y, push low, push high, push min digits, push colour
;           ([bp+14] x [bp+12] y [bp+10] low [bp+8] high [bp+6] digits
;            [bp+4] colour)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawNumber:
        push    bp
        mov     bp, sp
        push    ax
        push    word [bp+10]
        push    word [bp+8]
        push    word [bp+6]
        call    NumberToText
        push    word [bp+14]
        push    word [bp+12]
        push    ax
        push    word [bp+4]
        mov     ax, 1
        push    ax
        call    DrawText
        pop     ax
        pop     bp
        ret     12


;-----------------------------------------------------------------------------
; PrepareHudLabels
; Purpose : the HUD labels (SCORE, COINS ...) never change, so they are drawn
;           only once, at the start, and the first 8 lines of the frame buffer
;           are saved in hud_labels_image (REP MOVSW). DrawHud then copies
;           them back every frame, which is much faster than drawing 30
;           letters again and again.
; Inputs  : none        Outputs : hud_labels_image        Changes : nothing
;-----------------------------------------------------------------------------
PrepareHudLabels:
        push    ax
        push    cx
        push    si
        push    di
        push    ds
        push    es
        mov     ax, COL_BLACK
        push    ax
        call    ClearFrameBuffer
        mov     ax, 8
        push    ax
        mov     ax, str_hud_score
        push    ax
        call    DrawHudLabel
        mov     ax, 64
        push    ax
        mov     ax, str_hud_coins
        push    ax
        call    DrawHudLabel
        mov     ax, 120
        push    ax
        mov     ax, str_hud_world
        push    ax
        call    DrawHudLabel
        mov     ax, 176
        push    ax
        mov     ax, str_hud_time
        push    ax
        call    DrawHudLabel
        mov     ax, 216
        push    ax
        mov     ax, str_hud_lives
        push    ax
        call    DrawHudLabel
        mov     ax, 264
        push    ax
        mov     ax, str_hud_health
        push    ax
        call    DrawHudLabel
        mov     ax, cs
        mov     es, ax
        mov     di, hud_labels_image    ; ES:DI = our buffer
        mov     ax, [frame_buffer_seg]
        mov     ds, ax
        xor     si, si                  ; DS:SI = first line of the frame buffer
        mov     cx, (SCREEN_WIDTH*8)/2
        cld
        rep     movsw
        pop     es
        pop     ds
        pop     di
        pop     si
        pop     cx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawHud
; Purpose : the top 16 pixel strip (map row 0): labels on line 0 (copied
;           from hud_labels_image), and on line 8 the values: SCORE
;           (6 digits), COINS (x + 2 digits), WORLD 1-1, TIME (3 digits,
;           blinks red under 100), LIVES (x + number), HEALTH (two hearts).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
DrawHud:
        push    ax
        push    cx
        push    si
        push    di
        push    es
        mov     es, [frame_buffer_seg]  ; labels: one block move
        xor     di, di
        mov     si, hud_labels_image
        mov     cx, (SCREEN_WIDTH*8)/2
        cld
        rep     movsw
        pop     es
        pop     di
        pop     si
        xor     ax, ax                  ; black strip under the labels
        push    ax
        mov     ax, 8
        push    ax
        mov     ax, SCREEN_WIDTH
        push    ax
        mov     ax, 8
        push    ax
        mov     ax, COL_BLACK
        push    ax
        call    FillRect

        ; ---- values on the second line (y = 8) ----
        mov     ax, 8                   ; score: 6 digits
        push    ax
        push    ax
        push    word [score_lo]
        push    word [score_hi]
        mov     ax, 6
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber

        mov     ax, 64                  ; coins: "x" and 2 digits
        push    ax
        mov     ax, str_x
        push    ax
        call    DrawHudValue
        mov     ax, 72
        push    ax
        mov     ax, 8
        push    ax
        push    word [coins]
        xor     ax, ax
        push    ax
        mov     ax, 2
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber

        mov     ax, 128                 ; world
        push    ax
        mov     ax, str_world_number
        push    ax
        call    DrawHudValue

        mov     cx, COL_WHITE           ; time: red on/off when under 100
        cmp     word [time_left], HURRY_TIME
        jae     .time_colour_ok
        test    word [frame_counter], 8
        jz      .time_colour_ok
        mov     cx, COL_RED
.time_colour_ok:
        mov     ax, 176
        push    ax
        mov     ax, 8
        push    ax
        push    word [time_left]
        xor     ax, ax
        push    ax
        mov     ax, 3
        push    ax
        push    cx
        call    DrawNumber

        mov     ax, 216                 ; lives: "x" and the number
        push    ax
        mov     ax, str_x
        push    ax
        call    DrawHudValue
        mov     ax, 224
        push    ax
        mov     ax, 8
        push    ax
        push    word [lives]
        xor     ax, ax
        push    ax
        mov     ax, 1
        push    ax
        mov     ax, COL_WHITE
        push    ax
        call    DrawNumber

        mov     ax, 272                 ; health: first heart needs HP 1
        push    ax
        mov     ax, 1
        push    ax
        call    DrawHeart
        mov     ax, 284                 ; second heart needs HP 2
        push    ax
        mov     ax, 2
        push    ax
        call    DrawHeart
        pop     cx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; DrawHudLabel / DrawHudValue
; Purpose : HUD text in yellow on line 0 (labels) or white on line 8 (values).
; Inputs  : push x, push text address   ([bp+6] x, [bp+4] text)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawHudLabel:
        push    bp
        mov     bp, sp
        push    ax
        push    word [bp+6]
        xor     ax, ax
        push    ax                      ; y = 0
        push    word [bp+4]
        mov     ax, COL_YELLOW
        push    ax
        mov     ax, 1
        push    ax
        call    DrawText
        pop     ax
        pop     bp
        ret     4

DrawHudValue:
        push    bp
        mov     bp, sp
        push    ax
        push    word [bp+6]
        mov     ax, 8
        push    ax                      ; y = 8
        push    word [bp+4]
        mov     ax, COL_WHITE
        push    ax
        mov     ax, 1
        push    ax
        call    DrawText
        pop     ax
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; DrawHeart
; Purpose : one HUD heart: full and red if hero_hp is at least the given HP,
;           otherwise an empty grey outline.
; Inputs  : push x, push HP needed      ([bp+6] x, [bp+4] HP needed)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawHeart:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        mov     bx, glyph_heart_full
        mov     cx, COL_RED
        mov     al, [hero_hp]
        cmp     al, [bp+4]
        jae     .picked
        mov     bx, glyph_heart_empty
        mov     cx, COL_GREY
.picked:
        push    word [bp+6]
        mov     ax, 8
        push    ax
        push    bx
        push    cx
        mov     ax, 1
        push    ax
        call    DrawGlyph
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     4

;#############################################################################
