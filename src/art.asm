; PART D - COLOURS AND PIXEL ART
;=============================================================================
; Our own palette: red, green, blue for each colour (0..63 each, VGA DAC).
palette_data:
        db  0, 0, 0           ;  0 COL_BLACK
        db 22,38,62           ;  1 COL_SKY
        db 63,63,63           ;  2 COL_WHITE
        db  4, 3, 6           ;  3 COL_OUTLINE
        db 54,10,10           ;  4 COL_RED
        db 32, 5, 5           ;  5 COL_DARKRED
        db 63,47,33           ;  6 COL_SKIN
        db 40,22, 8           ;  7 COL_BROWN
        db 12,22,54           ;  8 COL_BLUE
        db 63,56,12           ;  9 COL_YELLOW
        db 61,38,10           ; 10 COL_ORANGE
        db 24,13, 5           ; 11 COL_DARKBROWN
        db 14,46,14           ; 12 COL_GREEN
        db  5,26, 8           ; 13 COL_DARKGREEN
        db 34,60,24           ; 14 COL_LIGHTGREEN
        db 55,43,27           ; 15 COL_TAN
        db 36,36,42           ; 16 COL_GREY
        db  3, 5,16           ; 17 COL_NAVY
        db 48,32, 4           ; 18 COL_GOLD
        db 50,52,58           ; 19 COL_LIGHTGREY

; Every picture is 16 pixels wide. One byte = one pixel = one colour number.
; The one letter colour names (see PART A) make each picture readable:
;   _ transparent  K outline   W white   R red      M dark red  S skin
;   N brown        B blue      Y yellow  O orange   D dark brown
;   G green        E dark green          L light green          T tan
;   A grey         Z light grey          V navy     U gold      C sky
; All artwork was drawn by our group for this project.

; small hero standing (16 x 16)
spr_hero_small_stand:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,K,K,K,K,K,K,_,_,_,_,_
        db _,_,_,_,K,R,R,R,R,R,R,K,_,_,_,_
        db _,_,_,K,R,R,R,W,W,R,R,R,K,_,_,_
        db _,_,_,K,R,R,R,R,R,R,R,R,R,K,K,_
        db _,_,_,K,K,K,K,K,K,K,K,K,K,K,K,K
        db _,_,_,K,N,N,S,S,S,K,S,K,_,_,_,_
        db _,_,_,K,N,S,S,S,S,K,S,K,K,_,_,_
        db _,_,_,_,K,S,S,S,S,S,S,S,S,K,_,_
        db _,_,_,_,_,K,K,S,S,S,S,K,K,_,_,_
        db _,_,_,_,K,R,R,B,B,B,B,R,R,K,_,_
        db _,_,_,K,S,R,K,B,Y,Y,B,K,R,S,K,_
        db _,_,_,K,S,K,B,B,B,B,B,B,K,S,K,_
        db _,_,_,_,K,B,B,B,B,B,B,B,B,K,_,_
        db _,_,_,K,N,N,N,K,_,_,K,N,N,N,K,_
        db _,_,_,K,K,K,K,K,_,_,K,K,K,K,K,_

; small hero running (16 x 16)
spr_hero_small_run:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,K,K,K,K,K,K,_,_,_,_,_
        db _,_,_,_,K,R,R,R,R,R,R,K,_,_,_,_
        db _,_,_,K,R,R,R,W,W,R,R,R,K,_,_,_
        db _,_,_,K,R,R,R,R,R,R,R,R,R,K,K,_
        db _,_,_,K,K,K,K,K,K,K,K,K,K,K,K,K
        db _,_,_,K,N,N,S,S,S,K,S,K,_,_,_,_
        db _,_,_,K,N,S,S,S,S,K,S,K,K,_,_,_
        db _,_,_,_,K,S,S,S,S,S,S,S,S,K,_,_
        db _,_,_,_,_,K,K,S,S,S,S,K,K,_,_,_
        db _,_,_,K,R,R,R,B,B,B,B,R,K,S,K,_
        db _,_,K,S,S,K,B,B,Y,Y,B,B,K,S,K,_
        db _,_,K,S,K,B,B,B,B,B,B,B,B,K,_,_
        db _,_,_,K,B,B,B,B,K,K,B,B,B,K,_,_
        db _,_,K,N,N,N,K,_,_,_,K,N,N,N,K,_
        db _,_,K,K,K,K,_,_,_,_,_,K,K,K,K,_

; small hero jumping (16 x 16)
spr_hero_small_jump:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,K,K,_
        db _,_,_,_,_,K,K,K,K,K,K,_,K,S,S,K
        db _,_,_,_,K,R,R,R,R,R,R,K,K,S,S,K
        db _,_,_,K,R,R,R,W,W,R,R,R,K,R,K,_
        db _,_,_,K,R,R,R,R,R,R,R,R,R,K,K,_
        db _,_,_,K,K,K,K,K,K,K,K,K,K,K,K,K
        db _,_,_,K,N,N,S,S,S,K,S,K,R,R,K,_
        db _,_,_,K,N,S,S,S,S,K,S,K,K,R,K,_
        db _,_,_,_,K,S,S,S,S,S,S,S,S,K,_,_
        db _,_,_,K,K,K,S,S,S,S,K,K,B,K,_,_
        db _,_,K,S,S,R,R,B,B,B,B,B,B,K,_,_
        db _,_,K,S,S,K,B,B,Y,Y,B,B,K,_,_,_
        db _,_,_,K,K,B,B,B,B,B,B,B,B,K,_,_
        db _,_,_,K,N,N,K,B,B,B,B,B,N,N,K,_
        db _,_,K,N,N,N,K,_,K,K,K,N,N,N,K,_
        db _,_,K,K,K,K,_,_,_,_,_,K,K,K,K,_

; super hero standing (16 x 32)
spr_hero_super_stand:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,K,K,K,K,K,K,_,_,_,_,_
        db _,_,_,_,K,R,R,R,R,R,R,K,_,_,_,_
        db _,_,_,K,R,R,R,R,W,W,R,R,K,_,_,_
        db _,_,_,K,R,R,R,W,W,W,W,R,R,K,_,_
        db _,_,_,K,R,R,R,R,W,W,R,R,R,R,K,K
        db _,_,_,K,R,R,R,R,R,R,R,R,R,R,R,K
        db _,_,_,K,K,K,K,K,K,K,K,K,K,K,K,K
        db _,_,_,K,N,N,S,S,S,S,K,S,K,_,_,_
        db _,_,_,K,N,S,S,S,S,S,K,S,K,_,_,_
        db _,_,_,K,N,S,S,S,S,S,S,S,S,S,K,_
        db _,_,_,_,K,S,S,S,S,S,S,S,S,S,K,_
        db _,_,_,_,_,K,S,S,S,S,S,S,K,K,_,_
        db _,_,_,_,_,_,K,K,K,K,K,K,_,_,_,_
        db _,_,_,_,K,K,R,R,S,S,R,R,K,K,_,_
        db _,_,_,K,R,R,R,R,K,K,R,R,R,R,K,_
        db _,_,K,R,R,R,R,B,B,B,B,R,R,R,R,K
        db _,_,K,R,R,R,B,B,B,B,B,B,R,R,R,K
        db _,_,K,R,R,K,B,Y,B,B,Y,B,K,R,R,K
        db _,_,K,S,S,K,B,B,B,B,B,B,K,S,S,K
        db _,_,K,S,S,K,B,B,B,B,B,B,K,S,S,K
        db _,_,_,K,K,B,B,B,B,B,B,B,B,K,K,_
        db _,_,_,_,K,B,B,B,B,B,B,B,B,K,_,_
        db _,_,_,_,K,B,B,B,B,B,B,B,B,K,_,_
        db _,_,_,_,K,B,B,B,K,K,B,B,B,K,_,_
        db _,_,_,_,K,B,B,B,K,K,B,B,B,K,_,_
        db _,_,_,_,K,B,B,K,_,_,K,B,B,K,_,_
        db _,_,_,K,K,N,N,K,_,_,K,N,N,K,K,_
        db _,_,K,N,N,N,N,K,_,_,K,N,N,N,N,K
        db _,_,K,N,N,N,N,K,_,_,K,N,N,N,N,K
        db _,_,K,K,K,K,K,K,_,_,K,K,K,K,K,K

; super hero running (16 x 32)
spr_hero_super_run:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,K,K,K,K,K,K,_,_,_,_,_
        db _,_,_,_,K,R,R,R,R,R,R,K,_,_,_,_
        db _,_,_,K,R,R,R,R,W,W,R,R,K,_,_,_
        db _,_,_,K,R,R,R,W,W,W,W,R,R,K,_,_
        db _,_,_,K,R,R,R,R,W,W,R,R,R,R,K,K
        db _,_,_,K,R,R,R,R,R,R,R,R,R,R,R,K
        db _,_,_,K,K,K,K,K,K,K,K,K,K,K,K,K
        db _,_,_,K,N,N,S,S,S,S,K,S,K,_,_,_
        db _,_,_,K,N,S,S,S,S,S,K,S,K,_,_,_
        db _,_,_,K,N,S,S,S,S,S,S,S,S,S,K,_
        db _,_,_,_,K,S,S,S,S,S,S,S,S,S,K,_
        db _,_,_,_,_,K,S,S,S,S,S,S,K,K,_,_
        db _,_,_,_,_,_,K,K,K,K,K,K,_,_,_,_
        db _,_,_,_,K,K,R,R,S,S,R,R,K,K,_,_
        db _,_,_,K,R,R,R,R,K,K,R,R,R,R,K,_
        db _,_,K,R,R,R,R,B,B,B,B,R,R,R,R,K
        db _,_,K,R,R,R,B,B,B,B,B,B,R,K,S,K
        db _,_,K,R,R,K,B,Y,B,B,Y,B,K,K,S,K
        db _,_,K,S,S,K,B,B,B,B,B,B,B,K,K,_
        db _,_,K,S,S,K,B,B,B,B,B,B,B,K,_,_
        db _,_,_,K,K,B,B,B,B,B,B,B,B,K,_,_
        db _,_,_,_,K,B,B,B,B,B,B,B,B,K,_,_
        db _,_,_,K,B,B,B,B,K,K,B,B,B,B,K,_
        db _,_,_,K,B,B,B,K,_,_,K,B,B,B,K,_
        db _,_,K,B,B,B,K,_,_,_,_,K,B,B,B,K
        db _,_,K,B,B,K,_,_,_,_,_,_,K,B,B,K
        db _,K,N,N,N,K,_,_,_,_,_,_,K,N,N,K
        db K,N,N,N,N,K,_,_,_,_,_,K,N,N,N,K
        db K,N,N,N,N,K,_,_,_,_,_,K,N,N,N,K
        db K,K,K,K,K,K,_,_,_,_,_,K,K,K,K,K

; super hero jumping (16 x 32)
spr_hero_super_jump:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,K,K
        db _,_,_,_,_,_,_,_,_,_,_,_,_,K,S,K
        db _,_,_,_,_,K,K,K,K,K,K,_,_,K,S,K
        db _,_,_,_,K,R,R,R,R,R,R,K,_,K,S,K
        db _,_,_,K,R,R,R,R,W,W,R,R,K,R,R,K
        db _,_,_,K,R,R,R,W,W,W,W,R,R,K,R,K
        db _,_,_,K,R,R,R,R,W,W,R,R,R,R,K,K
        db _,_,_,K,R,R,R,R,R,R,R,R,R,R,R,K
        db _,_,_,K,K,K,K,K,K,K,K,K,K,K,K,K
        db _,_,_,K,N,N,S,S,S,S,K,S,K,R,R,K
        db _,_,_,K,N,S,S,S,S,S,K,S,K,R,R,K
        db _,_,_,K,N,S,S,S,S,S,S,S,S,S,K,_
        db _,_,_,_,K,S,S,S,S,S,S,S,S,S,K,_
        db _,_,_,_,_,K,S,S,S,S,S,S,K,K,_,_
        db _,_,_,_,_,_,K,K,K,K,K,K,_,_,_,_
        db _,_,_,_,K,K,R,R,S,S,R,R,K,_,_,_
        db _,_,_,K,R,R,R,R,K,K,R,R,K,_,_,_
        db _,_,K,R,R,R,R,B,B,B,B,R,K,_,_,_
        db _,_,K,R,R,R,B,B,B,B,B,B,K,_,_,_
        db _,_,K,R,R,K,B,Y,B,B,Y,B,K,_,_,_
        db _,_,K,S,S,K,B,B,B,B,B,B,K,_,_,_
        db _,_,K,S,S,K,B,B,B,B,B,B,B,K,_,_
        db _,_,_,K,K,B,B,B,B,B,B,B,B,K,_,_
        db _,_,_,_,K,B,B,B,B,B,B,B,B,B,K,_
        db _,_,_,_,K,B,B,B,K,K,K,B,B,B,K,_
        db _,_,_,K,B,B,B,K,_,_,_,K,B,B,K,_
        db _,_,_,K,N,N,K,_,_,_,_,K,B,B,K,_
        db _,_,K,N,N,N,K,_,_,_,K,N,N,N,K,_
        db _,_,K,N,N,N,K,_,_,_,K,N,N,N,N,K
        db _,_,K,K,K,K,_,_,_,_,K,N,N,N,N,K
        db _,_,_,_,_,_,_,_,_,_,K,K,K,K,K,K
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_

; walker enemy (manual: Goomba) - grumpy acorn (16 x 16)
spr_walker:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,K,K,K,K,_,_,_,_,_,_
        db _,_,_,_,K,K,T,T,T,T,K,K,_,_,_,_
        db _,_,_,K,T,T,T,T,T,T,T,T,K,_,_,_
        db _,_,K,D,D,D,D,D,D,D,D,D,D,K,_,_
        db _,_,K,N,N,N,N,N,N,N,N,N,N,K,_,_
        db _,K,N,K,K,N,N,N,N,N,N,K,K,N,K,_
        db _,K,N,N,W,K,K,N,N,K,K,W,N,N,K,_
        db _,K,N,N,W,W,K,N,N,K,W,W,N,N,K,_
        db _,K,N,N,N,N,N,N,N,N,N,N,N,N,K,_
        db _,_,K,N,N,N,K,K,K,K,N,N,N,K,_,_
        db _,_,_,K,N,N,N,N,N,N,N,N,K,_,_,_
        db _,_,_,_,K,K,K,K,K,K,K,K,_,_,_,_
        db _,_,_,K,D,D,K,_,_,K,D,D,K,_,_,_
        db _,_,K,D,D,D,D,K,_,K,D,D,D,D,K,_
        db _,_,K,K,K,K,K,K,_,K,K,K,K,K,K,_

; walker enemy squashed flat (16 x 16)
spr_walker_flat:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,K,K,K,K,K,K,K,K,_,_,_,_
        db _,_,K,K,T,T,T,T,T,T,T,T,K,K,_,_
        db _,K,D,D,D,D,D,D,D,D,D,D,D,D,K,_
        db _,K,N,K,K,K,N,N,N,N,K,K,K,N,K,_
        db _,K,N,N,N,N,N,N,N,N,N,N,N,N,K,_
        db _,K,K,K,K,K,K,K,K,K,K,K,K,K,K,_

; shellback enemy (manual: Koopa), faces left (16 x 16)
spr_shellback:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,K,K,K,K,_,_,_,_,_,_,_,_,_,_
        db _,K,L,L,L,L,K,_,_,_,_,_,_,_,_,_
        db _,K,L,W,K,L,K,_,_,K,K,K,K,K,_,_
        db _,K,L,W,K,L,K,_,K,G,G,G,G,G,K,_
        db _,K,L,L,L,L,K,K,G,L,L,G,G,G,G,K
        db _,_,K,L,L,L,K,G,L,G,G,L,G,G,G,K
        db _,_,K,K,L,L,K,G,G,L,L,G,G,L,G,K
        db _,_,_,K,L,L,K,G,G,G,G,G,L,G,G,K
        db _,_,_,_,K,K,K,G,L,G,G,L,G,G,G,K
        db _,_,_,_,K,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,K
        db _,_,_,_,K,Y,K,K,K,K,K,K,K,K,Y,K
        db _,_,_,_,_,K,L,L,K,_,_,K,L,L,K,_
        db _,_,_,_,K,L,L,L,K,_,K,L,L,L,K,_
        db _,_,_,_,K,K,K,K,K,_,K,K,K,K,K,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_

; empty shell of the shellback (16 x 16)
spr_shell:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,K,K,K,K,K,_,_,_,_,_
        db _,_,_,_,K,K,G,G,G,G,G,K,K,_,_,_
        db _,_,_,K,G,G,L,L,G,L,L,G,G,K,_,_
        db _,_,K,G,L,G,G,L,G,L,G,G,L,G,K,_
        db _,_,K,G,G,L,L,G,G,G,L,L,G,G,K,_
        db _,_,K,G,G,G,G,L,L,L,G,G,G,G,K,_
        db _,_,K,K,G,G,L,G,G,G,L,G,G,K,K,_
        db _,_,K,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,K,_
        db _,_,K,Y,K,K,K,K,K,K,K,K,K,Y,K,_
        db _,_,_,K,K,K,_,_,_,_,_,K,K,K,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_

; power-up mushroom (16 x 16)
spr_mushroom:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,K,K,K,K,K,K,_,_,_,_,_
        db _,_,_,K,K,O,O,Y,Y,O,O,K,K,_,_,_
        db _,_,K,O,O,O,Y,Y,Y,Y,O,O,O,K,_,_
        db _,K,O,Y,Y,O,O,Y,Y,O,O,Y,Y,O,K,_
        db _,K,Y,Y,Y,Y,O,O,O,O,Y,Y,Y,Y,K,_
        db K,O,Y,Y,Y,O,O,O,O,O,O,Y,Y,Y,O,K
        db K,O,O,O,O,O,O,O,O,O,O,O,O,O,O,K
        db K,K,O,O,K,K,K,K,K,K,K,K,O,O,K,K
        db _,K,K,K,T,T,T,T,T,T,T,T,K,K,K,_
        db _,_,_,K,T,T,K,T,T,K,T,T,K,_,_,_
        db _,_,_,K,T,T,K,T,T,K,T,T,K,_,_,_
        db _,_,_,K,T,T,T,T,T,T,T,T,K,_,_,_
        db _,_,_,_,K,T,T,T,T,T,T,K,_,_,_,_
        db _,_,_,_,_,K,K,K,K,K,K,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_

; coin (16 x 16), also used as the coin tile
spr_coin:
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,K,K,K,K,_,_,_,_,_,_
        db _,_,_,_,_,K,Y,Y,Y,Y,K,_,_,_,_,_
        db _,_,_,_,K,Y,Y,W,Y,Y,U,K,_,_,_,_
        db _,_,_,_,K,Y,W,Y,Y,Y,U,K,_,_,_,_
        db _,_,_,_,K,Y,W,Y,U,Y,U,K,_,_,_,_
        db _,_,_,_,K,Y,W,Y,U,Y,U,K,_,_,_,_
        db _,_,_,_,K,Y,W,Y,U,Y,U,K,_,_,_,_
        db _,_,_,_,K,Y,W,Y,U,Y,U,K,_,_,_,_
        db _,_,_,_,K,Y,W,Y,U,Y,U,K,_,_,_,_
        db _,_,_,_,K,Y,Y,Y,U,Y,U,K,_,_,_,_
        db _,_,_,_,K,Y,Y,Y,Y,Y,U,K,_,_,_,_
        db _,_,_,_,_,K,U,U,U,U,K,_,_,_,_,_
        db _,_,_,_,_,_,K,K,K,K,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_

; flag on the pole, hangs to the left (16 x 16)
spr_flag:
        db _,_,_,_,_,_,_,_,_,_,_,K,K,K,K,K
        db _,_,_,_,_,_,_,_,K,K,K,W,W,W,W,K
        db _,_,_,_,_,K,K,K,W,W,W,W,W,W,W,K
        db _,_,K,K,K,W,W,W,W,G,G,W,W,W,W,K
        db K,K,W,W,W,W,W,W,G,G,G,G,W,W,W,K
        db _,_,K,K,K,W,W,W,W,G,G,W,W,W,W,K
        db _,_,_,_,_,K,K,K,W,W,W,W,W,W,W,K
        db _,_,_,_,_,_,_,_,K,K,K,W,W,W,W,K
        db _,_,_,_,_,_,_,_,_,_,_,K,K,K,K,K
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_
        db _,_,_,_,_,_,_,_,_,_,_,_,_,_,_,_

; ground tile (opaque)
gfx_ground:
        db L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L
        db L,G,L,L,L,G,L,L,L,L,G,L,L,L,G,L
        db G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
        db E,G,E,G,G,E,G,G,E,G,G,E,G,E,G,E
        db D,D,D,D,D,D,D,D,D,D,D,D,D,D,D,D
        db N,N,N,N,N,N,N,N,N,N,N,N,N,N,N,N
        db N,N,D,N,N,N,N,N,N,N,D,N,N,N,N,N
        db N,N,N,N,N,N,N,T,N,N,N,N,N,N,N,N
        db N,N,N,N,D,N,N,N,N,N,N,N,N,D,N,N
        db N,N,N,N,N,N,N,N,N,N,N,N,N,N,N,N
        db N,T,N,N,N,N,N,N,D,N,N,N,N,N,N,N
        db N,N,N,N,N,N,N,N,N,N,N,N,N,T,N,N
        db N,N,N,D,N,N,N,N,N,N,N,N,N,N,N,N
        db N,N,N,N,N,N,N,T,N,N,N,D,N,N,N,N
        db N,N,N,N,N,N,N,N,N,N,N,N,N,N,N,N
        db D,D,D,D,D,D,D,D,D,D,D,D,D,D,D,D

; coin tile (same coin on a sky background)
gfx_coin_tile:
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,K,K,K,K,C,C,C,C,C,C
        db C,C,C,C,C,K,Y,Y,Y,Y,K,C,C,C,C,C
        db C,C,C,C,K,Y,Y,W,Y,Y,U,K,C,C,C,C
        db C,C,C,C,K,Y,W,Y,Y,Y,U,K,C,C,C,C
        db C,C,C,C,K,Y,W,Y,U,Y,U,K,C,C,C,C
        db C,C,C,C,K,Y,W,Y,U,Y,U,K,C,C,C,C
        db C,C,C,C,K,Y,W,Y,U,Y,U,K,C,C,C,C
        db C,C,C,C,K,Y,W,Y,U,Y,U,K,C,C,C,C
        db C,C,C,C,K,Y,W,Y,U,Y,U,K,C,C,C,C
        db C,C,C,C,K,Y,Y,Y,U,Y,U,K,C,C,C,C
        db C,C,C,C,K,Y,Y,Y,Y,Y,U,K,C,C,C,C
        db C,C,C,C,C,K,U,U,U,U,K,C,C,C,C,C
        db C,C,C,C,C,C,K,K,K,K,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C

; brick tile (opaque)
gfx_brick:
        db O,O,O,O,O,O,O,M,O,O,O,O,O,O,O,M
        db O,R,R,R,R,R,R,M,O,R,R,R,R,R,R,M
        db O,R,R,R,R,R,R,M,O,R,R,R,R,R,R,M
        db M,M,M,M,M,M,M,M,M,M,M,M,M,M,M,M
        db O,O,O,M,O,O,O,O,O,O,O,M,O,O,O,O
        db R,R,R,M,O,R,R,R,R,R,R,M,O,R,R,R
        db R,R,R,M,O,R,R,R,R,R,R,M,O,R,R,R
        db M,M,M,M,M,M,M,M,M,M,M,M,M,M,M,M
        db O,O,O,O,O,O,O,M,O,O,O,O,O,O,O,M
        db O,R,R,R,R,R,R,M,O,R,R,R,R,R,R,M
        db O,R,R,R,R,R,R,M,O,R,R,R,R,R,R,M
        db M,M,M,M,M,M,M,M,M,M,M,M,M,M,M,M
        db O,O,O,M,O,O,O,O,O,O,O,M,O,O,O,O
        db R,R,R,M,O,R,R,R,R,R,R,M,O,R,R,R
        db R,R,R,M,O,R,R,R,R,R,R,M,O,R,R,R
        db M,M,M,M,M,M,M,M,M,M,M,M,M,M,M,M

; "?" block tile (opaque)
gfx_question:
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db K,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,Y,U,K
        db K,Y,K,O,O,O,O,O,O,O,O,O,O,K,U,K
        db K,Y,O,O,O,O,K,K,K,K,O,O,O,O,U,K
        db K,Y,O,O,O,K,W,W,W,W,K,O,O,O,U,K
        db K,Y,O,O,K,W,W,K,K,W,W,K,O,O,U,K
        db K,Y,O,O,O,K,K,O,O,K,W,W,K,O,U,K
        db K,Y,O,O,O,O,O,O,K,W,W,K,O,O,U,K
        db K,Y,O,O,O,O,O,K,W,W,K,O,O,O,U,K
        db K,Y,O,O,O,O,O,K,W,W,K,O,O,O,U,K
        db K,Y,O,O,O,O,O,O,K,K,O,O,O,O,U,K
        db K,Y,O,O,O,O,O,K,W,W,K,O,O,O,U,K
        db K,Y,O,O,O,O,O,K,W,W,K,O,O,O,U,K
        db K,Y,K,O,O,O,O,O,K,K,O,O,O,K,U,K
        db K,U,U,U,U,U,U,U,U,U,U,U,U,U,U,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

; empty block tile (opaque)
gfx_empty_block:
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,N,K
        db K,N,K,N,N,N,N,N,N,N,N,N,N,K,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,N,N,N,N,N,N,N,N,N,N,N,N,D,K
        db K,N,K,N,N,N,N,N,N,N,N,N,N,K,D,K
        db K,D,D,D,D,D,D,D,D,D,D,D,D,D,D,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

; stair block tile (opaque)
gfx_stair:
        db W,W,W,W,W,W,W,W,W,W,W,W,W,W,W,T
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db W,T,T,T,T,T,T,T,T,T,T,T,T,T,T,N
        db T,N,N,N,N,N,N,N,N,N,N,N,N,N,N,D

; pipe top, left half
gfx_pipe_tl:
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db K,L,L,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,W,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,L,L,L,G,G,G,G,G,G,G,G,G,G,G,G
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db C,C,K,L,L,L,G,G,G,G,G,G,G,G,G,G

; pipe top, right half
gfx_pipe_tr:
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db G,G,G,G,G,G,G,G,G,E,E,G,E,E,E,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C

; pipe body, left half
gfx_pipe_bl:
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G
        db C,C,K,L,W,L,G,G,G,G,G,G,G,G,G,G

; pipe body, right half
gfx_pipe_br:
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C
        db G,G,G,G,G,G,G,E,E,G,E,E,E,K,C,C

; flag pole tile
gfx_pole:
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C

; ball on top of the flag pole
gfx_pole_top:
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,K,K,K,K,C,C,C,C,C,C
        db C,C,C,C,C,K,L,L,G,G,K,C,C,C,C,C
        db C,C,C,C,K,L,W,L,G,G,G,K,C,C,C,C
        db C,C,C,C,K,L,L,G,G,G,G,K,C,C,C,C
        db C,C,C,C,K,G,G,G,G,G,E,K,C,C,C,C
        db C,C,C,C,C,K,G,G,G,E,K,C,C,C,C,C
        db C,C,C,C,C,C,K,K,K,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C
        db C,C,C,C,C,C,K,L,G,K,C,C,C,C,C,C

; cloud, left half (decoration)
gfx_cloud_l:
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,K,K,K,K,C,C,C,C
        db C,C,C,C,C,C,K,K,W,W,W,W,K,C,C,C
        db C,C,C,C,C,K,W,W,W,W,W,W,W,K,C,C
        db C,C,C,K,K,W,W,W,W,W,W,W,W,W,K,K
        db C,C,K,W,W,W,W,W,W,W,W,W,W,W,W,W
        db C,K,W,W,W,W,W,W,W,W,W,W,W,W,W,W
        db C,K,W,W,W,W,W,W,W,W,W,W,W,W,W,W
        db K,W,W,W,W,W,W,W,W,W,W,W,W,W,W,W
        db K,W,W,Z,W,W,W,W,W,W,W,W,W,W,W,W
        db K,Z,W,Z,Z,W,W,W,W,W,W,W,W,Z,W,W
        db C,K,Z,Z,Z,Z,Z,W,W,W,Z,Z,Z,Z,Z,Z
        db C,C,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C

; cloud, right half (decoration)
gfx_cloud_r:
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,K,K,K,K,C,C,C,C,C,C,C,C,C
        db C,C,K,W,W,W,W,K,K,C,C,C,C,C,C,C
        db K,K,W,W,W,W,W,W,W,K,C,C,C,C,C,C
        db W,W,W,W,W,W,W,W,W,W,K,K,C,C,C,C
        db W,W,W,W,W,W,W,W,W,W,W,W,K,C,C,C
        db W,W,W,W,W,W,W,W,W,W,W,W,W,K,C,C
        db W,W,W,W,W,W,W,W,W,W,W,W,W,W,K,C
        db W,W,W,W,W,W,W,W,W,W,W,Z,W,W,K,C
        db W,W,W,W,Z,W,W,W,W,W,Z,Z,W,Z,K,C
        db Z,Z,Z,Z,Z,Z,W,W,W,Z,Z,Z,Z,K,C,C
        db K,K,K,K,K,K,K,K,K,K,K,K,K,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C

; bush, left half (decoration)
gfx_bush_l:
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,K,K,K,K,C,C,C,C
        db C,C,C,C,C,C,K,K,L,L,G,G,K,C,C,C
        db C,C,C,C,C,K,L,L,L,G,G,G,G,K,C,C
        db C,C,C,K,K,L,L,G,G,G,G,G,G,G,K,K
        db C,C,K,L,L,G,G,G,G,G,G,G,G,G,G,G
        db C,K,L,L,G,G,G,G,G,G,G,E,G,G,G,G
        db C,K,L,G,G,G,G,G,E,G,G,G,G,G,G,G
        db K,L,G,G,G,E,G,G,G,G,G,G,G,E,G,G
        db K,G,G,G,G,G,G,G,G,E,G,G,G,G,G,G
        db K,G,G,E,G,G,G,G,G,G,G,G,G,G,G,E

; bush, right half (decoration)
gfx_bush_r:
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db C,C,C,K,K,K,K,C,C,C,C,C,C,C,C,C
        db C,C,K,L,L,G,G,K,K,C,C,C,C,C,C,C
        db K,K,L,L,G,G,G,G,G,K,C,C,C,C,C,C
        db G,G,G,G,G,G,G,G,G,G,K,K,C,C,C,C
        db G,G,G,G,E,G,G,G,G,G,G,G,K,C,C,C
        db G,G,G,G,G,G,G,G,G,E,G,G,G,K,C,C
        db G,E,G,G,G,G,G,G,G,G,G,G,G,G,K,C
        db G,G,G,G,G,E,G,G,G,G,E,G,G,G,K,C
        db G,G,G,G,G,G,G,G,G,G,G,G,G,E,G,K

; castle stone wall (decoration, opaque)
gfx_castle:
        db Z,Z,Z,Z,Z,Z,Z,K,Z,Z,Z,Z,Z,Z,Z,K
        db Z,A,A,A,A,A,A,K,Z,A,A,A,A,A,A,K
        db Z,A,A,A,A,A,A,K,Z,A,A,A,A,A,A,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db Z,Z,Z,K,Z,Z,Z,Z,Z,Z,Z,K,Z,Z,Z,Z
        db A,A,A,K,Z,A,A,A,A,A,A,K,Z,A,A,A
        db A,A,A,K,Z,A,A,A,A,A,A,K,Z,A,A,A
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db Z,Z,Z,Z,Z,Z,Z,K,Z,Z,Z,Z,Z,Z,Z,K
        db Z,A,A,A,A,A,A,K,Z,A,A,A,A,A,A,K
        db Z,A,A,A,A,A,A,K,Z,A,A,A,A,A,A,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db Z,Z,Z,K,Z,Z,Z,Z,Z,Z,Z,K,Z,Z,Z,Z
        db A,A,A,K,Z,A,A,A,A,A,A,K,Z,A,A,A
        db A,A,A,K,Z,A,A,A,A,A,A,K,Z,A,A,A
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

; castle door, upper half with the arch (opaque)
gfx_door_top:
        db Z,Z,Z,Z,Z,Z,Z,K,Z,Z,Z,Z,Z,Z,Z,K
        db Z,A,A,A,A,A,A,K,Z,A,A,A,A,A,A,K
        db Z,A,A,A,A,K,K,K,K,K,K,A,A,A,A,K
        db K,K,K,K,K,V,V,V,V,V,V,K,K,K,K,K
        db Z,Z,Z,K,V,V,V,V,V,V,V,V,K,Z,Z,Z
        db A,A,K,V,V,V,V,V,V,V,V,V,V,K,A,A
        db A,A,K,V,V,V,V,V,V,V,V,V,V,K,A,A
        db K,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db K,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,Z
        db A,K,V,V,V,V,V,V,V,V,V,V,V,V,K,A
        db A,K,V,V,V,V,V,V,V,V,V,V,V,V,K,A
        db K,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K

; castle door, lower half (opaque)
gfx_door:
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db K,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,Z
        db A,K,V,V,V,V,V,V,V,V,V,V,V,V,K,A
        db A,K,V,V,V,V,V,V,V,V,V,V,V,V,K,A
        db K,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db K,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K
        db Z,K,V,V,V,V,V,V,V,V,V,V,V,V,K,Z
        db A,K,V,V,V,V,V,V,V,V,V,V,V,V,K,A
        db A,K,V,V,V,V,V,V,V,V,V,V,V,V,K,A
        db K,K,V,V,V,V,V,V,V,V,V,V,V,V,K,K

; castle top with gaps (decoration)
gfx_battlement:
        db C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C
        db K,K,K,K,K,K,C,C,K,K,K,K,K,K,C,C
        db K,Z,Z,Z,Z,K,C,C,K,Z,Z,Z,Z,K,C,C
        db K,Z,A,A,A,K,C,C,K,Z,A,A,A,K,C,C
        db K,Z,A,A,A,K,C,C,K,Z,A,A,A,K,C,C
        db K,Z,A,A,A,K,K,K,K,Z,A,A,A,K,K,K
        db K,Z,A,A,A,Z,Z,Z,Z,Z,A,A,A,Z,Z,Z
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db Z,Z,Z,K,Z,Z,Z,Z,Z,Z,Z,K,Z,Z,Z,Z
        db A,A,A,K,Z,A,A,A,A,A,A,K,Z,A,A,A
        db A,A,A,K,Z,A,A,A,A,A,A,K,Z,A,A,A
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K
        db Z,Z,Z,Z,Z,Z,Z,K,Z,Z,Z,Z,Z,Z,Z,K
        db Z,A,A,A,A,A,A,K,Z,A,A,A,A,A,A,K
        db Z,A,A,A,A,A,A,K,Z,A,A,A,A,A,A,K
        db K,K,K,K,K,K,K,K,K,K,K,K,K,K,K,K

;=============================================================================
