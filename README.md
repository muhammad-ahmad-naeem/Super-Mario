<h1 align="center">🍄 PIXEL PLUMBER 🍄</h1>

<p align="center">
  <b>A 16-bit side-scrolling platformer written entirely in x86 Assembly</b><br>
  No engine. No libraries. Just NASM, DOSBox and a lot of <code>MOV</code>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/language-x86%20Assembly-blue">
  <img src="https://img.shields.io/badge/assembler-NASM-orange">
  <img src="https://img.shields.io/badge/runs%20on-DOSBox-green">
  <img src="https://img.shields.io/badge/video-VGA%20Mode%2013h-purple">
  <img src="https://img.shields.io/badge/course-EL2003%20COAL-red">
</p>

---

## 🎮 About

Pixel Plumber is our semester project for **EL2003 Computer Organization and Assembly Language** (NUCES Chiniot-Faisalabad, Fall 2026). You run, jump and stomp across a scrolling level, collect coins and mushrooms, dodge enemies and touch the flag before your lives or the clock run out.

Everything on screen is drawn by us, pixel by pixel, straight into video memory. All sprites, tiles and screens are original artwork.

## ✨ What's inside

- 🏃 Run, jump with momentum, variable jump height, no double jump
- 🎥 Scrolling camera that follows Mario, never scrolls back, stops at the end of the level
- 🍄 Small and Super Mario with a health system and hearts on the HUD
- 👾 Two enemy types: **Walker** (Goomba-style) and **Shellback** (Koopa-style) with kickable, sliding shells
- 🧱 Bricks, `?` blocks, coins, mushroom power-ups, pits, pipes, stairs and a flag pole
- 🔢 32-bit score, stomp chains, 1-UPs, flag-height bonus and time bonus
- 🖥️ Flicker-free graphics through an off-screen frame buffer
- ⌨️ Our own keyboard and timer interrupt handlers (several keys at once, steady 30 FPS)
- 🧭 Full state machine: Title, Playing, Paused, Dying, Life-lost, Win, Level-complete, Game-over

### 🎁 Bonus features

| Feature | Where |
|---|---|
| 🔊 Sound effects on the PC speaker | jump, coin, stomp, bump, break, power-up, hurt, death, 1-UP, flag, kick, menu |
| 🚶 Walking animation | stand and run pictures alternate while moving |
| 💥 Score pop-ups | points rise above the action, plus flying brick pieces |
| ⏰ "Hurry" blink | the TIME on the HUD flashes red under 100 |

## 🕹️ Controls

| Key | Action |
|---|---|
| ← / → | Move left / right |
| Left Shift (hold) | Run |
| Space | Jump (hold for a higher jump) |
| P | Pause / resume |
| ↑ / ↓ | Move the menu highlight |
| Enter | Choose / continue |
| Esc | Back to title (from the title: exit to DOS) |
| T (on title) | Colour and sprite test screen |

### 🐞 Debug keys (for the demo, while playing)

| Key | Effect |
|---|---|
| 1 | Set the clock to 5 seconds |
| 2 | Set coins to 99 |
| 3 | Become Super Mario |

## 🚀 Build and run

You need **NASM** and **DOSBox 0.74-3 or later**.

1. Build from the project root:

```
build.bat
```

which runs:

```
nasm -f bin src\mario.asm -i src\ -o MARIO.COM
```

2. Start DOSBox and run it (replace the path with your repo folder):

```
mount c C:\path\to\COAL_Project
c:
MARIO
```

## 📁 Project structure

```
src/
├── mario.asm        entry point, includes everything in order
├── constants.asm    every EQU (screen, physics, rules, scan codes)
├── data.asm         variables (hero, camera, score, tables)
├── tables.asm       state table, text, sounds
├── art.asm          palette, sprites and tiles
├── level.asm        the 60 x 12 level map
├── main.asm         start-up, main loop, clean exit      (Module 1)
├── video.asm        mode 13h, palette, PutPixel, FillRect (Module 2)
├── map.asm          GetTile, DrawMap, ResetMap           (Module 3)
├── sprites.asm      DrawSprite with mirror and clipping  (Module 4)
├── framebuf.asm     off-screen frame buffer              (Module 5)
├── camera.asm       scrolling camera                     (Module 6)
├── keyboard.asm     keyboard interrupt handler           (Module 7)
├── timer.asm        timer interrupt and game clock       (Module 8)
├── hero.asm         movement and physics                 (Module 9)
├── collision.asm    tile and entity collision            (Module 10)
├── enemies.asm      enemies and shells                   (Module 11)
├── blocks.asm       blocks, coins, mushroom, effects     (Module 12)
├── hud.asm          score, text, HUD                     (Module 13)
├── states.asm       game states and screens              (Module 14)
└── lifecycle.asm    death, win, restart, sound           (Module 15)
assets/              artwork notes
docs/                screenshots and viva notes
build.bat            build script
```

## 🧠 How it works

**Memory.** A .COM program lives in one 64 KB segment, but a full frame needs 64,000 bytes. At start-up we shrink our own block with DOS (`INT 21h`, `AH=4Ah`) and allocate a second segment (`AH=48h`, 4000 paragraphs) for the **frame buffer**. It is freed again on exit.

**Every frame**, in this order:

1. Wait for the next timer tick
2. Read the key table
3. Update Mario (speed, gravity, jump, tile collision)
4. Update enemies, shells, mushrooms
5. Resolve stomps, damage, kicks, coins
6. Count the clock and the invulnerability timer
7. Check death and the flag pole
8. Update the camera
9. Clear the frame buffer and draw everything
10. Copy the frame buffer to video memory (`REP MOVSW`)

**Interrupts.** We replace `INT 09h` (keyboard) to keep a table of held keys, and `INT 08h` (timer) after speeding the PIT up to 30 Hz so the game runs at the same speed on every machine. Both are restored on every exit path.

**Fixed point.** Positions and speeds use 8.8 fixed point (high byte = pixels, low byte = fraction). The score is 32 bits (`ADD`/`ADC`) and printed by repeated division by 10.

### 🔄 Game states in words

- **Title:** Up/Down moves the highlight; Enter on START begins a new game, Enter on EXIT or Esc leaves.
- **Playing:** the game runs. P pauses, Esc goes back to the title, dying starts the death sequence, touching the flag starts the win sequence.
- **Paused:** everything and the clock are frozen with a PAUSED box over the picture.
- **Dying:** short freeze, hop (not for pits), then Mario falls off the screen; lives drop by one.
- **Life lost:** shows the lives left for about 2 seconds, then the level resets (score and coins kept).
- **Win sequence:** Mario slides down the pole, walks to the castle and disappears.
- **Level complete:** time left x 50 is added to the score; Enter returns to the title.
- **Game over:** final score is shown; Enter returns to the title.

## 👥 Team

**Group Project** · Section BAI 3A , 3B

| Member | Roll number | Modules |
|---|---|---|
| Muhammad Ahmad Naeem | 25F-0064 | 1, 2, 3, 4, 5 |
| Muhammad Hamza | 25F-0054 | 6, 7, 8, 9, 10 |
| Mujasim Amir | 25F-0111 | 11, 12, 13, 14, 15 |

The game was written and debugged together in group sessions. Later we split the single source file into one file per module, and each member moved, tested and documented their modules.

## 📝 Deviations from the manual

- The game is called **Pixel Plumber**; the manual's Goomba and Koopa are our **Walker** and **Shellback**, with original artwork.
- Added a colour and sprite test screen (T on the title) used for Modules 2 and 4.
- Debug keys 1, 2 and 3 (listed above) are for the demo.
- We use our own 20-colour palette instead of the default VGA one.

## ⚠️ Known limitations

- To be filled in after final testing (3 to 5 honest points and how we would fix them).

## 📚 References

- NASM manual (nasm.us)
- Ralf Brown's Interrupt List
- Intel 8086/8088 family user's manual
- DOSBox documentation
- Course textbook and lecture slides

---

<p align="center">Made with ☕ and way too many registers · EL2003 · Fall 2026</p>
