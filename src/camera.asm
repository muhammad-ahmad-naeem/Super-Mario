; MODULE 6 : CAMERA AND SCROLLING
;#############################################################################
; The hero always moves in WORLD coordinates (0 .. 959). The screen is a
; 320 pixel window on the world that starts at camera_x:
;       screen_x = world_x - camera_x

;-----------------------------------------------------------------------------
; UpdateCamera
; Purpose : the camera rule of section 5.3, once per frame after the hero
;           has moved:
;           1. screen_x = hero_x - camera_x
;           2. if screen_x > 160 then new_camera = hero_x - 160
;           3. never more than 640 (level width - 320)
;           4. never move the camera back to the left
;           5. the left edge of the screen is a wall for the hero
; Inputs  : none        Outputs : none        Changes : nothing
;-----------------------------------------------------------------------------
UpdateCamera:
        push    ax
        mov     ax, [hero_x]
        sub     ax, [camera_x]          ; hero's screen x
        cmp     ax, CAMERA_FOLLOW_X
        jle     .left_wall              ; not past the middle: no scrolling
        mov     ax, [hero_x]
        sub     ax, CAMERA_FOLLOW_X     ; camera that keeps him at x = 160
        cmp     ax, CAMERA_MAX
        jle     .limit_ok
        mov     ax, CAMERA_MAX          ; end of the level: stop scrolling
.limit_ok:
        cmp     ax, [camera_x]
        jle     .left_wall              ; would go back: keep the old camera
        mov     [camera_x], ax
.left_wall:
        mov     ax, [camera_x]
        cmp     [hero_x], ax
        jge     .done
        mov     [hero_x], ax            ; invisible wall at the screen's edge
        mov     byte [hero_x_frac], 0
        mov     word [hero_vx], 0
.done:
        pop     ax
        ret


;#############################################################################
