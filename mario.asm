[org 0x0100]
jmp start

%include "src/constants.asm"
%include "src/data.asm"
%include "src/tables.asm"
%include "src/art.asm"
%include "src/level.asm"

%include "src/main.asm"
%include "src/video.asm"
%include "src/map.asm"
%include "src/sprites.asm"
%include "src/framebuf.asm"
%include "src/camera.asm"
%include "src/keyboard.asm"
%include "src/timer.asm"
%include "src/hero.asm"
%include "src/collision.asm"
%include "src/enemies.asm"
%include "src/blocks.asm"
%include "src/hud.asm"
%include "src/states.asm"
%include "src/lifecycle.asm"