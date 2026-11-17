# Character art

## Zhou Mingrui — compact overworld draft, 2026-11-17

The owner supplied a character reference and a classic handheld RPG screenshot. The target is a small top-down overworld character, not a tall portrait. This is generated draft art prepared for testing, not final hand-authored pixel art.

- Messy dark hair, gray glasses, orange-brown overshirt, white T-shirt, dark trousers and white shoe tips.
- No backpack or badge. Reference-sheet biographical text is not treated as canon.
- `assets/sprites/player_sheet.png`: transparent 48×96 PNG, 3 columns × 4 rows, each frame 16×24.
- Rows: down, left, right, up. Columns: idle, step 1, step 2.
- `docs/player_idle_down.png`: 16×24 front idle.
- `docs/zhou_mingrui_design_sheet.png`: 8× nearest-neighbor preview; not an in-game texture.

## Godot setup

Player Sprite2D uses H Frames 3, V Frames 4, scale (1,1), position (0,-6). The existing 12×12 collision shape and movement script are unchanged. Feet share a baseline. The animation uses columns 0,1,0,2 at 0.15 seconds per step.

## Source and preparation

Artwork used the built-in image generation tool. Prompt: use the character reference for appearance and the handheld screenshot for compact top-down proportions; produce twelve transparent sprites in down/left/right/up rows with idle and alternate steps, hard pixels, simplified glasses and plaid, and no text or scenery.

`tools/prepare_player_sheet.ps1 -SourcePath <generated PNG>` crops source cells to their opaque character, samples without smoothing into 16×24 frames and exports the sheet and previews. It mirrors the second vertical walking step to ensure alternate feet. It does not generate artwork. The original generated PNG remains outside the project; the usable sheet lives with the game.

## Review still needed

Inspect facing directions, frame wobble, glasses readability and night tint in the town. Confirm on Android. Tiny facial features are deliberately simplified; pixel cleanup may be needed after playtesting. The modern Zhou outfit is a temporary appearance, not a decision about Klein's story costume.
