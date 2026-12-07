; MODULE 5 : FRAME BUFFER AND BLOCK OPERATIONS
;#############################################################################
; Memory plan: a .COM program owns all free memory when it starts. We shrink
; our block to 64 KB (INT 21h, AH = 4Ah) and then ask DOS for 64000 more
; bytes (INT 21h, AH = 48h). That second segment is the frame buffer: every
; frame is drawn there first and then copied to video memory in one go, so
; the player never sees a half drawn picture (no flicker).

;-----------------------------------------------------------------------------
; SetupMemory
; Purpose : reserves the frame buffer segment. If DOS cannot give the memory
;           we print a message and stop (nothing has been hooked yet).
; Inputs  : none
; Outputs : frame_buffer_seg is filled in
; Changes : nothing
;-----------------------------------------------------------------------------
SetupMemory:
        push    ax
        push    bx
        push    dx
        push    es
        mov     ax, cs
        mov     es, ax                  ; ES = our own memory block
        mov     bx, PROGRAM_PARAS       ; keep 64 KB (code, data and stack)
        mov     ah, 0x4A                ; DOS: resize memory block
        int     0x21
        jc      .failed
        mov     bx, FRAME_BUFFER_PARAS
        mov     ah, 0x48                ; DOS: allocate memory
        int     0x21
        jc      .failed
        mov     [frame_buffer_seg], ax
        pop     es
        pop     dx
        pop     bx
        pop     ax
        ret
.failed:
        mov     dx, msg_no_memory
        mov     ah, 0x09
        int     0x21
        mov     ax, 0x4C01              ; end the program with code 1
        int     0x21


;-----------------------------------------------------------------------------
; FreeFrameBuffer
; Purpose : gives the frame buffer memory back to DOS (INT 21h, AH = 49h).
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
FreeFrameBuffer:
        push    ax
        push    es
        mov     es, [frame_buffer_seg]
        mov     ah, 0x49
        int     0x21
        pop     es
        pop     ax
        ret


;-----------------------------------------------------------------------------
; ClearFrameBuffer
; Purpose : starts a new picture: fills the 192 playing lines with one colour
;           and the last 8 lines with black, using REP STOSW (two pixels per
;           store) instead of a pixel loop.
; Inputs  : push colour                 ([bp+4] colour)
; Outputs : none
; Changes : nothing
;-----------------------------------------------------------------------------
ClearFrameBuffer:
        push    bp
        mov     bp, sp
        push    ax
        push    cx
        push    di
        push    es
        mov     es, [frame_buffer_seg]
        xor     di, di
        mov     al, [bp+4]
        mov     ah, al                  ; the same colour in both bytes
        mov     cx, (SCREEN_WIDTH*PLAY_BOTTOM)/2
        cld
        rep     stosw
        xor     ax, ax                  ; bottom strip is always black
        mov     cx, (SCREEN_WIDTH*(SCREEN_HEIGHT-PLAY_BOTTOM))/2
        rep     stosw
        pop     es
        pop     di
        pop     cx
        pop     ax
        pop     bp
        ret     2


;-----------------------------------------------------------------------------
; PresentFrame
; Purpose : copies the finished frame buffer to video memory (A000h) with one
;           block move, REP MOVSW (32000 words). Called once per timer tick.
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
PresentFrame:
        push    ax
        push    cx
        push    si
        push    di
        push    ds
        push    es
        mov     ax, VIDEO_SEGMENT
        mov     es, ax
        mov     ax, [frame_buffer_seg]  ; read it while DS is still ours
        mov     ds, ax                  ; from here DS = frame buffer
        xor     si, si
        xor     di, di
        mov     cx, (SCREEN_WIDTH*SCREEN_HEIGHT)/2
        cld
        rep     movsw
        pop     es
        pop     ds                      ; DS is ours again
        pop     di
        pop     si
        pop     cx
        pop     ax
        ret

;#############################################################################