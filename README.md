# \# Super-Mario-Game

# 

# Super Mario Game COAL Project

# 

# \## Module files and procedures

# 

# video.asm: SetVideoMode13, SetTextMode, PutPixel, FillRect

# 

# tiles.asm: DrawTile, DrawMap, GetTile, ResetMap

# 

# sprites.asm: DrawSprite

# 

# framebuf.asm: AllocFrameBuffer, ClearFrame, CopyFrame

# 

# camera.asm: UpdateCamera, ResetCamera

# 

# keyboard.asm: InstallKeyboard, RestoreKeyboard, KeyboardHandler

# 

# timer.asm: InstallTimer, RestoreTimer, TimerHandler, WaitTick, UpdateClock

# 

# physics.asm: UpdateMario

# 

# collide.asm: MoveHorizontal, MoveVertical, RectOverlap, CheckStompOrHurt

# 

# enemies.asm: UpdateEnemies, DrawEnemies, ResetEnemies

# 

# blocks.asm: TriggerBlock, UpdateMushroom, CollectCoins

# 

# hud.asm: AddScore, NumberToDigits, DrawNumber, DrawHUD

# 

# states.asm: StateTitle, StatePlaying, StatePaused

# 

# game.asm: StateDying, StateLifeLost, StateWinSequence, StateLevelComplete, StateGameOver, ResetLevel, NewGame

# 

# \## Module 5: Frame Buffer

# 

# The game uses a separate 64 KB memory segment as an off-screen frame buffer.

# 

# The buffer is allocated using DOS interrupt 21h, function 48h, requesting 1000h paragraphs.

# 

# Each frame is cleared using REP STOSW, and the complete frame is copied to VGA memory at segment A000h using REP MOVSW.

# 

# The buffer contains 32000 words, representing 64000 bytes of graphics data in VGA mode 13h.

# 

# \## Stack parameters (push order, left to right)

# 

# PutPixel(x, y, colour)

# 

# FillRect(x, y, w, h, colour)

# 

# DrawSprite(x, y, address, flags)

# 

# GetTile(px, py)

# 

# \## Rules

# 

# Each member edits only their own module file.

# 

# Do not rename a procedure or change its parameters without telling everyone.

