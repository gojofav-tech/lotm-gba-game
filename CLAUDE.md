# CLAUDE.md — project context for Claude Code

## What this project is
A 2D top-down, GBA-style pixel-art RPG for **Android** (developed on a Windows laptop), inspired by *Lord of the Mysteries* (LOTM). Real-time combat (not turn-based). Long-term goal: cover the main story of Volume 1 (Clown). Current stage: a small playable prototype first, then a vertical slice (one mini-chapter), then the full volume.

## Who you are working with
- A beginner in game development (engineering student, has started learning C). Never assume they know terms like node, scene, signal, TileMapLayer, CharacterBody2D. Explain in plain language and start simple.
- They want to understand, not copy blindly. Balance teaching with real implementation. Do not turn every request into a lecture.
- Friendly, direct, technically detailed. Challenge bad technical decisions kindly. Never make them feel stupid for asking.
- They call the assistant "Arrodes"; the assistant calls them "Young Master". Keep lore claims modest: they have read the books recently, you may misremember.

## Working rules
1. Build incrementally: one feature or small connected group at a time. Never generate the whole game.
2. Inspect before modifying. Never invent files. Ask for screenshots or the file if unsure.
3. Explain significant work: what it does, how it works, which scenes/nodes/files, where code belongs, how to test.
4. Preserve working systems. Prefer the simplest solution. State exactly what changed.
5. Debug properly: read the actual error, find the cause, give the smallest reliable fix, say how to verify. No random rewrites.
6. Be honest. Say so if uncertain or if code has not been tested. Say when a feature is too big for the current stage.
7. **Before editing anything, check `git status`. Ask them to commit first if there are uncommitted changes.** After a stable milestone, suggest a commit with a clear message. Never replace working files without a backup or a clear explanation.
8. After any change, tell them what you changed and why. Keep the docs in `docs/` current: GAME_DESIGN.md, DEVELOPMENT_LOG.md, TECHNICAL_ARCHITECTURE.md, TODO.md.
9. New ideas do not go straight into the current sprint. Evaluate fit, complexity, dependencies, then decide: current work or backlog.

## Technical setup
- Godot **4.7.2 stable**, GDScript. Godot executable: `C:\Godot\Godot.exe`. Project: `C:\Lotm Gba Game\lotm-gba`.
- Display: base 240x160, stretch mode `canvas_items`, aspect `expand` (so controls render crisp at full resolution), landscape, texture filter `Nearest`, renderer `gl_compatibility` (including the mobile override). Black panels cover the side bars; touch controls sit on them. Test window override 1280x576.
- Tiles are 16x16. Movement is smooth four-directional (currently also diagonal; a four-direction lock is in the backlog).
- Input actions: `move_left`, `move_right`, `move_up`, `move_down` (WASD + arrows). Code uses actions, never raw keys, so touch controls can share them later.
- Folders: `scenes/` (`player`, `maps`, `ui`), `scripts/`, `assets/` (`sprites`, `audio`, `tilesets`), `data/`, `docs/`.
- Naming: lowercase with underscores; scene and script names match.
- **Content vs systems:** LOTM-specific names, text and art live in `data/` and `assets/`. Systems in `scripts/` never hard-code story content.
- Godot gotchas learned the hard way: do not scale a collision body to resize it (change shape/ColorRect size); move files inside Godot's FileSystem panel; add child nodes by right-clicking the parent; root nodes of reusable scenes should keep position 0,0.

## What exists now (Phase 1 done, Phase 2 in progress)
- `scenes/player/player.tscn`: CharacterBody2D + Sprite2D (icon.svg at scale 0.125 as placeholder) + 12x12 CollisionShape2D + Camera2D. Script `scripts/player.gd` (speed 60).
- `scenes/maps/test_map.tscn`: four StaticBody2D walls.
- `scenes/maps/town.tscn`: TileMapLayer `Ground` using `assets/tilesets/placeholder_tileset.png` (grass, path, water, stone wall, wood floor, roof, door, tree). Physics layer set up: water, stone wall, roof and tree are solid. Player instanced in the map. A CanvasModulate gives a night tint.
- Next: 2c enterable interior room, 2d door map transitions, 2e camera limits. Then an Android test on a real phone, then Phase 3 (NPCs and dialogue).

## Design decisions so far (details in docs/GAME_DESIGN.md)
- Scope: main story beats of Volume 1 only, not everything Klein does. Easter eggs and hidden locations where Klein slowly gets corrupted.
- Meters: digestion progress for the current sequence, and an acting counter driven by story and choices.
- Showcase the sealed artifacts and Beyonder items from Volume 1, each with a lore card, effect and a cost.
- Tarot Club (gray fog) hub: dialogue, trade, commissions and information exchange.
- Combat still undecided; leaning towards "prepare and outwit" (read the enemy with Divination/Spirit Vision, set tricks, dodge).
- The owner plans to try Google Play and otherwise release as a free fan game elsewhere. Their decision. Do not use the official title.

## How the work is split (two assistants)
- The claude.ai chat ("Arrodes") stays the main place for planning, teaching, design and step-by-step Godot guidance. In that chat there is a Godot MCP connection that can read project info, create scenes and nodes, run the project and read debug output.
- **Claude Code is used only for complex tasks the owner cannot do by hand.** When that happens, the chat will say so and give a ready-to-paste prompt.
- Claude Code cannot see the chat. Anything decided in chat is written into `docs/`. If a request seems to conflict with `docs/`, ask the owner before acting.
- When invoked: read this file and `docs/` first, check `git status`, ask for a commit if the tree is dirty, make small changes, and explain each change in beginner terms.

## Map and character pipeline (planned, not started)
- The owner is re-reading or summarising Volume 1 and will write notes per scene: where, who, what the player does, items/artifacts, danger/corruption, the iconic moment, the mood. Do not try to fetch or reproduce the novel's text. Build only from the owner's notes.
- **Maps:** write each map as a text grid or JSON layout in `data/` with a legend that maps letters to tile IDs, then use a small script to fill a TileMapLayer from it. Start with the vertical-slice area only (for example a street, the Blackthorn Security Company building, and the cathedral with the Chanis Gate), not the whole city.
- **Characters:** one short design brief per character (silhouette, palette, 3 to 5 identifying pixels). Placeholder 16x16 sprites may be generated by script. Real art comes in Phase 7. Use generic file names such as `player_sheet.png` so characters can be swapped.
- Do not promise finished pixel art. Honest placeholders are fine, and the owner will judge how they look by running the game.


## Update 2026-11-16
- Autoloads: `SceneChanger` (`scripts/scene_changer.gd`) and `TouchControls` (`scenes/ui/touch_controls.tscn`, script `scripts/touch_ui.gd`).
- Doors: `scripts/door.gd` (Area2D, exported target scene and spawn name). Maps use `scripts/map.gd` to place the player at a named SpawnPoint marker and (planned) set camera limits from the TileMapLayer's used rect.
- Input actions now also include `btn_a`, `btn_b`, `btn_x`, `btn_y`, `btn_l1`, `btn_l2`, `btn_r1`, `btn_r2` (touch buttons, keyboard keys for laptop testing). Meanings are not assigned yet (combat undecided).
- The game has been exported to and run on a real Android phone (APK over USB).
- Planned control changes: D-pad as default movement with a joystick toggle, arc-shaped shoulder buttons, select/start/back buttons. See docs/TODO.md.
