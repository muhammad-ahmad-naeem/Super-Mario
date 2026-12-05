; PART A - CONSTANTS
;=============================================================================

;------------------------------- screen --------------------------------------
SCREEN_WIDTH        equ 320
SCREEN_HEIGHT       equ 200
PLAY_BOTTOM         equ 192             ; 12 tile rows; the last 8 lines stay black
VIDEO_SEGMENT       equ 0xA000          ; VGA mode 13h video memory
FRAME_BUFFER_PARAS  equ 4000            ; 64000 bytes / 16 = paragraphs to allocate
PROGRAM_PARAS       equ 0x1000          ; keep 64 KB for our own .COM program

;------------------------------- tiles and map -------------------------------
TILE_SIZE           equ 16
MAP_COLS            equ 60              ; level is 60 tiles wide (3 screens)
MAP_ROWS            equ 12
MAP_SIZE            equ MAP_COLS*MAP_ROWS       ; 720 bytes
LEVEL_WIDTH         equ MAP_COLS*TILE_SIZE      ; 960 pixels
VISIBLE_COLS        equ 21              ; 20 full columns + 1 partly visible

TILE_SKY            equ 0
TILE_GROUND         equ 1
TILE_BRICK          equ 2
TILE_QCOIN          equ 3               ; "?" block that holds a coin
TILE_QMUSHROOM      equ 4               ; "?" block that holds a mushroom
TILE_EMPTY          equ 5               ; used-up block
TILE_PIPE_TL        equ 6
TILE_PIPE_TR        equ 7
TILE_PIPE_BL        equ 8
TILE_PIPE_BR        equ 9
TILE_STAIR          equ 10
TILE_COIN           equ 11
TILE_POLE           equ 12
TILE_POLE_TOP       equ 13              ; the ball on top of the pole (decoration)
TILE_CLOUD_L        equ 14              ; tiles 14 to 21 are decoration only
TILE_CLOUD_R        equ 15
TILE_BUSH_L         equ 16
TILE_BUSH_R         equ 17
TILE_CASTLE         equ 18
TILE_DOOR_TOP       equ 19
TILE_BATTLEMENT     equ 20
TILE_DOOR           equ 21
TILE_COUNT          equ 22

;------------------------------- level landmarks -----------------------------
GROUND_TOP          equ 160             ; y where the ground (row 10) starts
FLAG_POLE_COL       equ 54              ; column of the flag pole
FLAG_TOP_Y          equ 33              ; flag starts just under the ball
FLAG_BOTTOM_Y       equ 128             ; flag stops at row 8
POLE_BASE_TOP       equ 144             ; top of the base block under the pole
CASTLE_DOOR_X       equ 57*TILE_SIZE    ; hero disappears here after winning

;------------------------------- hero ----------------------------------------
HERO_START_X        equ 32              ; level start: world x = 32
HERO_START_Y        equ GROUND_TOP-16   ; small hero standing on the ground
HERO_MAX_X          equ LEVEL_WIDTH-16  ; 944: right end of the level
HITBOX_LEFT         equ 2               ; hitbox is 12 pixels wide, centred
HITBOX_RIGHT        equ 13              ; in the 16 pixel wide sprite
HITBOX_WIDTH        equ 12
SMALL_HEIGHT        equ 16
SUPER_HEIGHT        equ 32

FORM_SMALL          equ 0
FORM_SUPER          equ 1
FACE_RIGHT          equ 0
FACE_LEFT           equ 1
POSE_STAND          equ 0
POSE_RUN            equ 1
POSE_JUMP           equ 2

;------------------------------- camera --------------------------------------
CAMERA_FOLLOW_X     equ 160             ; camera follows once the hero passes this
CAMERA_MAX          equ LEVEL_WIDTH-SCREEN_WIDTH    ; 640

;------------------------------- physics (8.8 fixed point, px per frame) -----
; high byte = whole pixels, low byte = 1/256 parts. Example: 0x0180 = 1.5
WALK_ACCEL          equ 0x0020          ;  0.125
FRICTION            equ 0x0010          ;  0.0625
MAX_WALK_SPEED      equ 0x0180          ;  1.5
MAX_RUN_SPEED       equ 0x0280          ;  2.5
GRAVITY             equ 0x0040          ;  0.25
JUMP_SPEED          equ -0x0580         ; -5.5   (0FA80h)
JUMP_CUTOFF         equ -0x0200         ; -2.0   (0FE00h)
MAX_FALL_SPEED      equ 0x0400          ;  4.0
STOMP_BOUNCE        equ -0x0300         ; -3.0   (0FD00h)
DEATH_HOP_SPEED     equ -0x0500         ; -5.0   (about 48 pixels up)
WALKER_SPEED        equ 0x0080          ;  0.5
SHELLBACK_SPEED     equ 0x00C0          ;  0.75
SHELL_SPEED         equ 0x0300          ;  3.0
MUSHROOM_SPEED      equ 0x0100          ;  1.0

;------------------------------- timer ---------------------------------------
PIT_DIVISOR         equ 39772           ; 1193182 / 39772 = 30 ticks per second
TICKS_PER_SECOND    equ 30

;------------------------------- game rules and limits -----------------------
START_LIVES         equ 3
MAX_LIVES           equ 99
LEVEL_TIME          equ 300             ; seconds on the clock
HURRY_TIME          equ 100             ; HUD time blinks below this
COINS_FOR_LIFE      equ 100
MAX_SCORE_HI        equ 0x000F          ; 999,999 = 000F423Fh
MAX_SCORE_LO        equ 0x423F
INVULN_FRAMES       equ 60              ; 2 seconds of blinking after a hit
FLAT_FRAMES         equ 30              ; squashed walker stays 1 second
KICK_GRACE_FRAMES   equ 8               ; a kicked shell ignores the hero this long
DEATH_PAUSE_FRAMES  equ 6               ; short freeze before the death hop
DEATH_FRAMES        equ 45              ; death animation lasts about 1.5 s
LIFE_LOST_FRAMES    equ 60              ; "lives left" screen for 2 s
TIME_BONUS_PER_SEC  equ 50

;------------------------------- game states (index into state_table) --------
STATE_TITLE         equ 0
STATE_PLAYING       equ 1
STATE_PAUSED        equ 2
STATE_DYING         equ 3
STATE_LIFE_LOST     equ 4
STATE_WIN           equ 5
STATE_LEVEL_DONE    equ 6
STATE_GAME_OVER     equ 7
STATE_EXIT          equ 8
STATE_COLOUR_TEST   equ 9

DEATH_BY_ENEMY      equ 0               ; hop up, then fall
DEATH_BY_PIT        equ 1               ; just keep falling

;------------------------------- keyboard scan codes -------------------------
KEY_ESC             equ 0x01
KEY_1               equ 0x02
KEY_2               equ 0x03
KEY_3               equ 0x04
KEY_T               equ 0x14
KEY_P               equ 0x19
KEY_ENTER           equ 0x1C
KEY_LSHIFT          equ 0x2A
KEY_SPACE           equ 0x39
KEY_UP              equ 0x48
KEY_LEFT            equ 0x4B
KEY_RIGHT           equ 0x4D
KEY_DOWN            equ 0x50

;------------------------------- enemy and item records ----------------------
; Every enemy (and every mushroom) is a 16 byte record. The names below are
; the offsets of the fields inside one record, used as [bx + EN_X] etc.
EN_TYPE             equ 0               ; byte  0 = free slot
EN_STATE            equ 1               ; byte  ES_... value
EN_X                equ 2               ; word  world x in pixels
EN_XFRAC            equ 4               ; byte  fraction of x
EN_DIR              equ 5               ; byte  DIR_LEFT or DIR_RIGHT
EN_Y                equ 6               ; word  top y in pixels
EN_YFRAC            equ 8               ; byte  fraction of y
EN_TIMER            equ 9               ; byte  flat timer / kick grace timer
EN_VY               equ 10              ; word  vertical speed (8.8)
EN_SPEED            equ 12              ; word  walking speed (8.8)
EN_ONGROUND         equ 14              ; byte  1 = standing on a solid tile
EN_SIZE             equ 16

ENEMY_NONE          equ 0
ENEMY_WALKER        equ 1               ; follows the manual's Goomba rules
ENEMY_SHELLBACK     equ 2               ; follows the manual's Koopa rules
ITEM_MUSHROOM       equ 1

ES_SLEEP            equ 0               ; waiting off screen, not moving yet
ES_WALK             equ 1
ES_FLAT             equ 2               ; squashed walker
ES_SHELL            equ 3               ; shell lying still
ES_SLIDE            equ 4               ; shell sliding fast

DIR_LEFT            equ 0
DIR_RIGHT           equ 1
MOVE_TURN_AT_LEDGES equ 1               ; flag for MoveEntity

MAX_ENEMIES         equ 8
MAX_ITEMS           equ 2

;------------------------------- visual effects ------------------------------
; Score pop-ups, coins jumping out of blocks and brick pieces (12 byte records)
FX_TYPE             equ 0               ; byte
FX_TIMER            equ 1               ; byte  frames left
FX_X                equ 2               ; word  world x
FX_Y                equ 4               ; word  y
FX_VX               equ 6               ; word  whole pixels per frame
FX_VY               equ 8               ; word  whole pixels per frame
FX_VALUE            equ 10              ; word  points shown by a pop-up
FX_SIZE             equ 12
MAX_EFFECTS         equ 10

FX_NONE             equ 0
FX_POPUP            equ 1
FX_COIN             equ 2
FX_PIECE            equ 3
POPUP_ONE_UP        equ 0xFFFF          ; pop-up value that shows "1UP"

;------------------------------- sprite drawing flags ------------------------
SPR_MIRROR          equ 1               ; draw facing left
SPR_TALL            equ 2               ; sprite is 16 x 32 instead of 16 x 16
SPR_BLINK           equ 4               ; draw only on every other pair of frames

;------------------------------- sounds (index into sound_table) -------------
SOUND_JUMP          equ 0
SOUND_COIN          equ 1
SOUND_STOMP         equ 2
SOUND_BUMP          equ 3
SOUND_BREAK         equ 4
SOUND_POWER         equ 5
SOUND_HURT          equ 6
SOUND_DIE           equ 7
SOUND_ONE_UP        equ 8
SOUND_FLAG          equ 9
SOUND_KICK          equ 10
SOUND_MENU          equ 11

;------------------------------- colours (our own palette) -------------------
COL_BLACK           equ 0               ; also "transparent" inside sprites
COL_SKY             equ 1
COL_WHITE           equ 2
COL_OUTLINE         equ 3
COL_RED             equ 4
COL_DARKRED         equ 5
COL_SKIN            equ 6
COL_BROWN           equ 7
COL_BLUE            equ 8
COL_YELLOW          equ 9
COL_ORANGE          equ 10
COL_DARKBROWN       equ 11
COL_GREEN           equ 12
COL_DARKGREEN       equ 13
COL_LIGHTGREEN      equ 14
COL_TAN             equ 15
COL_GREY            equ 16
COL_NAVY            equ 17
COL_GOLD            equ 18
COL_LIGHTGREY       equ 19
PALETTE_COLOURS     equ 20

; One letter names for the colours. They are only used inside the pixel art
; (PART D) so that every sprite can be read like a small picture.
_                   equ COL_BLACK       ; transparent
C                   equ COL_SKY
W                   equ COL_WHITE
K                   equ COL_OUTLINE
R                   equ COL_RED
M                   equ COL_DARKRED
S                   equ COL_SKIN
N                   equ COL_BROWN
B                   equ COL_BLUE
Y                   equ COL_YELLOW
O                   equ COL_ORANGE
D                   equ COL_DARKBROWN
G                   equ COL_GREEN
E                   equ COL_DARKGREEN
L                   equ COL_LIGHTGREEN
T                   equ COL_TAN
A                   equ COL_GREY
V                   equ COL_NAVY
U                   equ COL_GOLD
Z                   equ COL_LIGHTGREY
