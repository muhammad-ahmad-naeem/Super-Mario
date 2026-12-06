; PART B - VARIABLES
;=============================================================================

;------------------------------- system --------------------------------------
old_keyboard_isr    dd 0                ; offset and segment of the BIOS INT 9
old_timer_isr       dd 0                ; offset and segment of the BIOS INT 8
frame_buffer_seg    dw 0                ; segment of our off-screen frame buffer

;------------------------------- keyboard ------------------------------------
key_state           times 128 db 0      ; 1 while a key is held down
key_pressed         times 128 db 0      ; 1 when a key went down (game clears it)
key_extended        db 0                ; 1 right after an E0h prefix byte

;------------------------------- timer ---------------------------------------
timer_ticks         dw 0                ; +1 on every timer interrupt
bios_tick_acc       dw 0                ; decides when the BIOS clock gets a tick
last_tick           dw 0                ; timer_ticks when the last frame began
elapsed_ticks       dw 0                ; ticks that went by since the last frame
frame_counter       dw 0                ; +1 every game frame (animations, blinking)

;------------------------------- game state ----------------------------------
game_state          db STATE_TITLE
state_timer         dw 0                ; frames spent in the current state
menu_choice         db 0                ; 0 = START GAME, 1 = EXIT
death_cause         db DEATH_BY_ENEMY
win_phase           db 0                ; 0 = slide, 1 = walk, 2 = wait
hero_hidden         db 0                ; 1 = hero has walked into the castle
sound_timer         db 0                ; frames until the speaker is switched off

;------------------------------- hero ----------------------------------------
hero_x              dw HERO_START_X     ; world x of the sprite's left edge
hero_x_frac         db 0                ; fraction of a pixel (1/256 steps)
hero_y              dw HERO_START_Y     ; y of the sprite's top edge
hero_y_frac         db 0
hero_vx             dw 0                ; horizontal speed (8.8, + = right)
hero_vy             dw 0                ; vertical speed   (8.8, + = down)
hero_prev_y         dw 0                ; top y in the previous frame
hero_height         dw SMALL_HEIGHT     ; 16 small, 32 super
hero_on_ground      db 0
hero_form           db FORM_SMALL
hero_hp             db 1                ; 1 = small, 2 = super
hero_facing         db FACE_RIGHT
hero_invuln_timer   db 0                ; frames of blinking left after a hit
hero_stomp_chain    db 0                ; stomps since the hero last landed

;------------------------------- camera, score and clock ---------------------
camera_x            dw 0                ; world x of the screen's left edge
score_lo            dw 0                ; the score is 32 bits:
score_hi            dw 0                ;     score_hi:score_lo
coins               dw 0
lives               dw START_LIVES
time_left           dw LEVEL_TIME
clock_ticks         dw 0                ; ticks collected towards the next second
flag_y              dw FLAG_TOP_Y
time_bonus          dw 0                ; filled in when the level is complete
score_before_lo     dw 0                ; score before the time bonus was added
score_before_hi     dw 0

;------------------------------- tables of things in the level ---------------
enemy_table         times MAX_ENEMIES*EN_SIZE db 0
item_table          times MAX_ITEMS*EN_SIZE db 0
effect_table        times MAX_EFFECTS*FX_SIZE db 0

;------------------------------- work areas ----------------------------------
number_buffer       times 8 db 0        ; digits of a number, ready to print
hud_labels_image    times SCREEN_WIDTH*8 db 0   ; top HUD line, drawn once
font_data           times 128*8 db 0    ; 8x8 character shapes copied from BIOS
level_working       times MAP_SIZE db 0 ; the copy of the map that changes

