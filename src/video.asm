; MODULE 2 : VIDEO MODE, COLOURS AND BASIC DRAWING
;#############################################################################

;-----------------------------------------------------------------------------
; SetGraphicsMode / SetTextMode
; Purpose : BIOS INT 10h, AH = 0: switch to mode 13h (320x200, 256 colours)
;           or back to mode 03h (80x25 text).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
SetGraphicsMode:
        push    ax
        mov     ax, 0x0013
        int     0x10
        pop     ax
        ret

SetTextMode:
        push    ax
        mov     ax, 0x0003
        int     0x10
        pop     ax
        ret


;-----------------------------------------------------------------------------
; SetPalette
; Purpose : writes our own colours into the VGA colour registers.
;           Port 3C8h gets the first colour number, then port 3C9h gets red,
;           green and blue (0..63) for each colour one after another.
; Inputs  : none (reads palette_data)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
SetPalette:
        push    ax
        push    cx
        push    dx
        push    si
        mov     dx, 0x03C8
        xor     al, al                  ; start with colour 0
        out     dx, al
        mov     dx, 0x03C9
        mov     si, palette_data
        mov     cx, PALETTE_COLOURS*3   ; three bytes per colour
.next_byte:
        mov     al, [si]
        out     dx, al
        inc     si
        loop    .next_byte
        pop     si
        pop     dx
        pop     cx
        pop     ax
        ret


;-----------------------------------------------------------------------------
; CalcOffset
; Purpose : finds where pixel (x, y) is inside a 320 pixel wide screen:
;           offset = y * 320 + x = (y * 256) + (y * 64) + x, done with shifts.
; Inputs  : push x, push y          ([bp+6] = x, [bp+4] = y)
; Outputs : AX = offset
; Changes : AX only
;-----------------------------------------------------------------------------
CalcOffset:
        push    bp
        mov     bp, sp
        push    cx
        push    dx
        mov     ax, [bp+4]              ; AX = y
        mov     cl, 6
        shl     ax, cl                  ; AX = y * 64
        mov     dx, ax                  ; keep y * 64
        mov     cl, 2
        shl     ax, cl                  ; AX = y * 256
        add     ax, dx                  ; AX = y * 320
        add     ax, [bp+6]              ; + x
        pop     dx
        pop     cx
        pop     bp
        ret     4


;-----------------------------------------------------------------------------
; PutPixel
; Purpose : sets one pixel in the frame buffer. Pixels outside the screen
;           are ignored (an unsigned compare also catches negative numbers).
; Inputs  : push x, push y, push colour   ([bp+8] x, [bp+6] y, [bp+4] colour)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
PutPixel:
        push    bp
        mov     bp, sp
        push    ax
        push    di
        push    es
        cmp     word [bp+8], SCREEN_WIDTH
        jae     .done
        cmp     word [bp+6], SCREEN_HEIGHT
        jae     .done
        push    word [bp+8]
        push    word [bp+6]
        call    CalcOffset
        mov     di, ax
        mov     es, [frame_buffer_seg]
        mov     al, [bp+4]
        mov     [es:di], al
.done:
        pop     es
        pop     di
        pop     ax
        pop     bp
        ret     6


;-----------------------------------------------------------------------------
; FillRect
; Purpose : fills a rectangle of the frame buffer with one colour. Whatever
;           lies outside the screen is cut off, so any x, y are safe.
; Inputs  : push x, push y, push width, push height, push colour
;           [bp+12] x  [bp+10] y  [bp+8] width  [bp+6] height  [bp+4] colour
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
FillRect:
        push    bp
        mov     bp, sp
        push    ax
        push    bx
        push    cx
        push    dx
        push    di
        push    es

        ; left/right edges (signed): AX = first column, BX = one past the last
        mov     ax, [bp+12]
        mov     bx, ax
        add     bx, [bp+8]
        cmp     ax, 0
        jge     .left_ok
        xor     ax, ax
.left_ok:
        cmp     bx, SCREEN_WIDTH
        jle     .right_ok
        mov     bx, SCREEN_WIDTH
.right_ok:
        sub     bx, ax                  ; BX = visible width
        jle     .done                   ; nothing left to draw

        ; top/bottom edges: CX = first row, DX = one past the last row
        mov     cx, [bp+10]
        mov     dx, cx
        add     dx, [bp+6]
        cmp     cx, 0
        jge     .top_ok
        xor     cx, cx
.top_ok:
        cmp     dx, SCREEN_HEIGHT
        jle     .bottom_ok
        mov     dx, SCREEN_HEIGHT
.bottom_ok:
        sub     dx, cx                  ; DX = visible height
        jle     .done

        push    ax                      ; x of the top-left corner
        push    cx                      ; y of the top-left corner
        call    CalcOffset
        mov     di, ax
        mov     es, [frame_buffer_seg]
        mov     al, [bp+4]              ; colour
        mov     ah, al                  ; same colour in both bytes
        cld
.row:
        mov     cx, bx
        shr     cx, 1
        rep     stosw                   ; one line, two pixels per store
        jnc     .even_width
        stosb                           ; the odd last pixel
.even_width:
        add     di, SCREEN_WIDTH
        sub     di, bx                  ; down to the start of the next line
        dec     dx
        jnz     .row
.done:
        pop     es
        pop     di
        pop     dx
        pop     cx
        pop     bx
        pop     ax
        pop     bp
        ret     10


;-----------------------------------------------------------------------------
; DrawBox
; Purpose : a filled rectangle with a 2 pixel border (menus and messages).
; Inputs  : push x, push y, push width, push height, push fill colour,
;           push border colour
;           [bp+14] x [bp+12] y [bp+10] w [bp+8] h [bp+6] fill [bp+4] border
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawBox:
        push    bp
        mov     bp, sp
        push    ax
        ; whole box in the border colour
        push    word [bp+14]
        push    word [bp+12]
        push    word [bp+10]
        push    word [bp+8]
        push    word [bp+4]
        call    FillRect
        ; inside, 2 pixels smaller on every side, in the fill colour
        mov     ax, [bp+14]
        add     ax, 2
        push    ax
        mov     ax, [bp+12]
        add     ax, 2
        push    ax
        mov     ax, [bp+10]
        sub     ax, 4
        push    ax
        mov     ax, [bp+8]
        sub     ax, 4
        push    ax
        push    word [bp+6]
        call    FillRect
        pop     ax
        pop     bp
        ret     12


;-----------------------------------------------------------------------------
; DrawFrame
; Purpose : only the outline of a rectangle, 3 pixels thick (end screens).
; Inputs  : push x, push y, push width, push height, push colour
;           [bp+12] x  [bp+10] y  [bp+8] width  [bp+6] height  [bp+4] colour
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
DrawFrame:
        push    bp
        mov     bp, sp
        push    ax
        ; top side
        push    word [bp+12]
        push    word [bp+10]
        push    word [bp+8]
        mov     ax, 3
        push    ax
        push    word [bp+4]
        call    FillRect
        ; bottom side
        push    word [bp+12]
        mov     ax, [bp+10]
        add     ax, [bp+6]
        sub     ax, 3
        push    ax
        push    word [bp+8]
        mov     ax, 3
        push    ax
        push    word [bp+4]
        call    FillRect
        ; left side
        push    word [bp+12]
        push    word [bp+10]
        mov     ax, 3
        push    ax
        push    word [bp+6]
        push    word [bp+4]
        call    FillRect
        ; right side
        mov     ax, [bp+12]
        add     ax, [bp+8]
        sub     ax, 3
        push    ax
        push    word [bp+10]
        mov     ax, 3
        push    ax
        push    word [bp+6]
        push    word [bp+4]
        call    FillRect
        pop     ax
        pop     bp
        ret     10


;#############################################################################