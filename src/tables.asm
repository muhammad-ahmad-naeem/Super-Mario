; PART C - TABLES AND TEXT
;=============================================================================

; one procedure per game state, in the same order as the STATE_ numbers
state_table         dw TitleState, PlayingState, PausedState, DyingState
                    dw LifeLostState, WinState, LevelDoneState, GameOverState
                    dw ExitState, ColourTestState

; 1 = solid (the hero and the enemies cannot pass through it)
tile_is_solid       db 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1      ; tiles 0 .. 10
                    db 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0      ; tiles 11 .. 21

; 1 = every pixel is drawn with the fast row copy, 0 = colour 0 is
; see-through (drawn by DrawSprite, slower). All our tiles have their empty
; parts painted in the sky colour, so all of them can use the fast copy.
tile_is_opaque      db 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
                    db 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1

; picture used for every tile code
tile_graphics       dw 0, gfx_ground, gfx_brick, gfx_question, gfx_question
                    dw gfx_empty_block, gfx_pipe_tl, gfx_pipe_tr, gfx_pipe_bl
                    dw gfx_pipe_br, gfx_stair, gfx_coin_tile, gfx_pole, gfx_pole_top
                    dw gfx_cloud_l, gfx_cloud_r, gfx_bush_l, gfx_bush_r
                    dw gfx_castle, gfx_door_top, gfx_battlement, gfx_door

; hero pictures: index = form * 3 + pose
hero_sprite_table   dw spr_hero_small_stand, spr_hero_small_run, spr_hero_small_jump
                    dw spr_hero_super_stand, spr_hero_super_run, spr_hero_super_jump

; points for the 1st, 2nd ... 10th stomp in one jump (11th and more = 1-UP)
stomp_points_table  dw 100, 200, 400, 500, 800, 1000, 2000, 4000, 5000, 8000

; flag pole points by the map row of the hero's feet (rows 0 .. 11)
flag_points_by_row  dw 5000, 5000, 5000, 5000, 2000, 800
                    dw 400, 400, 100, 100, 100, 100

; enemies placed in the level: type, column, row (row the enemy stands in)
enemy_spawn_list    db ENEMY_WALKER,    16, 9
                    db ENEMY_WALKER,    24, 9
                    db ENEMY_SHELLBACK, 34, 9
                    db ENEMY_WALKER,    40, 9
                    db ENEMY_WALKER,    42, 9
                    db ENEMY_SHELLBACK, 48, 9
                    db 0                ; end of the list

; PC speaker sounds: PIT divisor (1193182 / frequency) and length in frames
sound_table         dw 1700, 4          ; SOUND_JUMP
                    dw  800, 4          ; SOUND_COIN
                    dw 3000, 3          ; SOUND_STOMP
                    dw 8000, 3          ; SOUND_BUMP
                    dw 6000, 4          ; SOUND_BREAK
                    dw 1200, 8          ; SOUND_POWER
                    dw 4000, 8          ; SOUND_HURT
                    dw 9900, 20         ; SOUND_DIE
                    dw  600, 10         ; SOUND_ONE_UP
                    dw 1350, 15         ; SOUND_FLAG
                    dw 2400, 3          ; SOUND_KICK
                    dw 1000, 2          ; SOUND_MENU

; 8 x 8 heart pictures for the HUD (one bit per pixel, bit 7 = left pixel)
glyph_heart_full    db 01101100b, 11111110b, 11111110b, 11111110b
                    db 01111100b, 00111000b, 00010000b, 00000000b
glyph_heart_empty   db 01101100b, 10010010b, 10000010b, 10000010b
                    db 01000100b, 00101000b, 00010000b, 00000000b

;------------------------------- text ----------------------------------------
str_title_1         db 'PIXEL', 0
str_title_2         db 'PLUMBER', 0
str_engine          db 'E N G I N E', 0
str_start_on        db '> START GAME', 0
str_start_off       db '  START GAME', 0
str_exit_on         db '> EXIT', 0
str_exit_off        db '  EXIT', 0
str_menu_help       db 'UP/DOWN + ENTER', 0
str_team            db 'GROUP #XX | NAME 1, NAME 2, NAME 3', 0
str_hud_score       db 'SCORE', 0
str_hud_coins       db 'COINS', 0
str_hud_world       db 'WORLD', 0
str_hud_time        db 'TIME', 0
str_hud_lives       db 'LIVES', 0
str_hud_health      db 'HEALTH', 0
str_world_number    db '1-1', 0
str_world_full      db 'WORLD 1-1', 0
str_x               db 'x', 0
str_lives_left      db 'LIVES LEFT', 0
str_paused          db 'PAUSED', 0
str_press_p         db 'PRESS P TO RESUME', 0
str_game_over       db 'GAME OVER', 0
str_final_score     db 'FINAL SCORE:', 0
str_coins_colon     db 'COINS:', 0
str_time_colon      db 'TIME:', 0
str_press_enter_t   db 'PRESS ENTER FOR THE TITLE', 0
str_level_complete  db 'LEVEL COMPLETE!', 0
str_score           db 'SCORE', 0
str_coins           db 'COINS', 0
str_time_left       db 'TIME LEFT', 0
str_times_50        db ' x 50 =', 0
str_time_bonus      db 'TIME BONUS', 0
str_plus            db '+', 0
str_final           db 'FINAL SCORE', 0
str_press_enter_c   db 'PRESS ENTER TO CONTINUE', 0
str_one_up          db '1UP', 0
str_test_title      db 'COLOUR + SPRITE TEST', 0
str_test_help       db 'ENTER = BACK TO TITLE', 0
str_title_help      db 'T = COLOUR TEST', 0
msg_no_memory       db 'Not enough memory for the frame buffer.', 13, 10, '$'
msg_goodbye         db 'Thanks for playing PIXEL PLUMBER!', 13, 10, '$'
