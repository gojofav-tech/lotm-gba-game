2026-11-29 — The residents outside Golden Indus now have 34 original character designs. The flat-cap worker has a broad cap, a scarf, short boots and visible hands. The market woman carries a basket, the Daffodil resident wears a green dress and burgundy bonnet, and Blackthorn staff and dockside loiterers have individual silhouettes. The five walking roles have separate standing and stepping poses. Compare the previous sprites, redraws and Golden Indus references in `docs/pixel_review/npc_redesign.png`.

2026-11-21 — Blackthorn's cast sheet adds Rozanne, Leonard Mitchell, Frye, Royale, Captain Dunn Smith, Old Neil and two silent sentries in the approved Golden Indus sprite style.

2026-11-21 — The approved Golden Indus sprite style is now the reference for Tingen's cast. Compact heads and limbs, warm charcoal outlines, and lighter edge shading tie together the vendors, workers, constables, circus cast, university characters, and residents. Children stay shorter, and the dog and cat have their own walking frames. Formal Klein has updated idle, walking, diagonal, and running artwork with a half-top hat, dark tailcoat, and bronze-brown waistcoat. Zhou and Klein's nightwear retain their original textures.

2026-11-20 — Professor Azik and a reading student appear as ambient East Borough campus sprites. Azik’s story encounters can be defined during the opening-story work.

2026-11-19 — Iron Cross human residents and vendors have slightly varied street heights close to Klein. North Borough adds a bishop, a silent mime, a shop visitor and a patrolling constable with comparable sprite proportions.

2026-11-19 — Nightwear and formal straight walking now use the v2 sprite sheets, with a grounded breathing motion when idle. Diagonal and running art carry over.

2026-11-19 — Klein starts in nightwear. His bedroom cupboard changes him into the original formal outfit. Both kits support walking and sprinting in eight directions. Sprint sprites use separate running strides with movement in the arms and coat. The wardrobe uses the original formal look with a top hat and empty hands.

Current street finish (2026-11-18): Street sprites receive frame-local nearest pixel sampling at 2 pixels/world unit, matching Klein detail-sheet density. All people, dog and carriage now have solid feet/ground footprints. NPCs stop for Klein. Washroom has a 10% visual-only player enlargement; other scenes retain their own scale.

Street residents draft (2026-11-18): street_residents_v1.png provides two worker walk poses, two basket-carrier poses, tea/bread vendors, sniffing dog and horse/public-carriage group. Atlas regions and scale live in iron_cross_street.json. Movement is ambient/non-blocking; horse/dog use one pose pending proper gait animation. Existing Klein and Zhou sheets unchanged.

# Character art

## Latest sleepwear clarity correction

Sleepwear clarity fix (2026-11-18): re-exported the original generated sleepwear art at 32x48 pixels per frame (96x192 sheet: assets/sprites/klein_sleep_detail_sheet.png), rather than enlarging the old 16x24 raster. klein_sleep.tscn uses scale 0.5; home overrides 0.54, preserving the same world size and 8% home enlargement. Sprite filtering is explicitly Nearest. Formal Klein and Zhou retain their existing sheets. Corridor shader remains background-only, with original/pixelated comparison unchanged. Rendered checks verified 16x24 world footprint, no player shader, nearest filtering, room/corridor transitions and dialogue. Previous sleepwear sheet retained. New enlarged review sheet: docs/klein_sleep_detail_design_sheet.png.


## Klein and preserved Zhou — 2026-11-18

- Sleepwear Klein is now the default player and the explicit character used by home/corridor. Dark brown hair, no glasses, cream button-neck shirt, loose muted gray-brown trousers, bare feet. Sleepwear is an original design choice for owner review, not an asserted novel costume.
- Formal Klein follows the owner's two references: charcoal/navy coat with shoulder layer, brown waistcoat, white collar, dark tie, trousers/shoes and brown-banded top hat. No cane, pendant, chain or weapon.
- Both use transparent 48x96 sheets with twelve 16x24 frames: rows down/left/right/up, columns idle/step/alternate step. Existing movement and collision are preserved; home-only scale remains 1.08.
- Game textures: assets/sprites/klein_sleep_sheet.png and klein_formal_sheet.png. Ready scenes: scenes/player/klein_sleep.tscn and klein_formal.tscn. Enlarged review sheets: docs/klein_sleep_design_sheet.png and klein_formal_design_sheet.png.
- Zhou is preserved exactly as assets/sprites/zhou_mingrui_sheet.png and scenes/player/zhou_mingrui.tscn. Original player_sheet.png is retained. Generic player now defaults to Klein; Zhou's scene explicitly overrides its texture.
- Built-in imagegen produced both variants; the existing PowerShell preparation script now accepts output names and prepares each sheet using nearest sampling. Exact prompts: docs/klein_character_art_prompts.txt. Generated draft sprites still need owner/Android walking review.
- Future opening: Zhou sleeps in a dark modern-era room, is struck in the head by something, then transmigrates into Klein. Owner will supply the full sequence later; no opening animation or modern room has been built.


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
