# DEVELOPMENT LOG

A diary of what we did, what broke, and what we learned. Newest entries at the bottom. Add one entry per work session.

---

## 2026-11-08 — Phase 0: project foundation

**Done**
- Chose the stack: Godot 4.7.x, GDScript, 2D top-down. Android is the target platform, developed on a laptop.
- Decided: landscape, 240×160 base resolution, 16×16 tiles, smooth four-directional movement.
- Installed and configured Git. Created the repository in `C:\Lotm Gba Game\lotm-gba`.
- Added `.gitignore` (ignores `.godot/`, `/android/`, `*.keystore`, `export_presets.cfg`).
- First commit `a54d299`: "Initial project setup".
- Created the folder structure: `scenes/` (`player`, `maps`, `ui`), `scripts/`, `assets/` (`sprites`, `audio`, `tilesets`), `data/`, `docs/`.
- Wrote the four planning documents.

**Pending**
- Apply the display and pixel-art Project Settings (see TECHNICAL_ARCHITECTURE.md).

**Learned**
- `res://` is the project's root folder.
- Git does not save empty folders, so a folder needs at least one file to appear in a commit.
- A CRLF/LF warning on Windows is harmless.

**Next**
- Apply display settings, commit, then build the player scene (Phase 1).

---

## 2026-11-08 to 2026-11-09 — Phase 1: player controller

**Done**
- Display settings applied (240x160 viewport, stretch mode viewport, aspect keep, landscape, Nearest filter, Compatibility renderer including the mobile override).
- Input actions: move_left, move_right, move_up, move_down (WASD and arrows).
- Player scene: CharacterBody2D with Sprite2D (icon.svg at scale 0.125) and a 12x12 CollisionShape2D. Script: scripts/player.gd, speed 60.
- Camera2D added to the player. Test map with four StaticBody2D walls.

**Problems and fixes**
- Window showed 9x640: Window Width Override was saved as 9, not 960. Retyped it.
- Root-node warning: root Player had a position. Reset to 0,0; position is set in the map instead.
- Sprite was offset far from the body: reset its position to 0,0.
- player.tscn saved in res:// root by mistake: moved into scenes/player using the FileSystem panel.
- Wall scaled to 8x8 by mistake: scale stretches the whole node. Fixed by resetting scale and resizing the shape and ColorRect instead.

**Learned**
- Scale stretches a node and all its children; resize shapes and pictures instead.
- Move files inside Godot's FileSystem panel, not Windows Explorer.
- Right-click the parent node to add children, so the new node attaches to the right place.
- An empty Inspector filter box avoids hidden properties.

**Next**
- Phase 2: tilemaps, town, buildings, map transitions.

---

## 2026-11-13 to 2026-11-16 — Phase 2 and the first Android build

**Done**
- Town map: TileMapLayer with a placeholder tileset (physics layer: water, stone wall, roof, tree solid). CanvasModulate gives a night tint.
- House interior scene (15x10 tiles), SpawnPoint marker and ExitDoor Area2D. TileSet saved as a shared .tres file.
- Door system: `SceneChanger` autoload (`scene_changer.gd`), `door.gd` (Area2D with exported target scene and spawn name, armed after 0.4 s), `map.gd` (places the player at the named spawn marker).
- Android: export templates installed, Android SDK and JDK 17 configured, export preset made, game installed and run on a real phone over USB.
- Touch UI: VirtualJoystick node plus TouchScreenButtons (A, B, X, Y, L1, L2, R1, R2) in a CanvasLayer autoload (`touch_controls.tscn`, `touch_ui.gd`). Stretch changed to `canvas_items` with aspect `expand`; black panels cover the side bars, controls sit on them and render at full resolution.

**Problems and fixes**
- Collision painted on the wrong tiles: a tile shape must be created first (Reset to Default Tile Shape), then stamped; right-click clears.
- Position typed into the wrong node (Ground instead of SpawnPoint): check which node is selected before typing values.
- Duplicate marker (HouseDoorSpawn2) and spawn inside the door zone caused a bounce loop: delete extras, place spawn one tile away, and arm doors after a delay.
- Android install blocked (INSTALL_FAILED_USER_RESTRICTED): phone setting; allow install via USB.
- Phone launched the test map: main scene was set to test_map; changed to the town.
- Controls looked blurry: they were drawn on the 240x160 canvas and scaled up; fixed by rendering UI at full resolution.

**Learned**
- Export templates must match the exact Godot version and include the Android files.
- UI drawn in a pixel viewport gets scaled with it; use canvas_items stretch for crisp controls.
- TouchScreenButton supports multi-touch; ordinary Buttons do not.

**Next**
- Camera limits, then Phase 3 (dialogue) and Klein's awakening scene.

---

## 2026-11-17 — compact player sprite draft

- User committed existing work before edits. Replaced the previous player artwork with a compact generated overworld draft based on the supplied Zhou Mingrui design and handheld-game reference.
- Prepared a transparent 48x96 sheet containing twelve 16x24 frames; updated idle and enlarged inspection previews. Added a reproducible PowerShell preparation utility.
- Player Sprite2D now has scale (1,1) and position (0,-6). Movement, animation code and the collision shape were preserved.
- Updated character brief, design direction, architecture and review TODO. Original artwork is recoverable from the user's preceding commit.
- Validation: Godot 4.7.2 editor import and a 120-frame headless startup both exited successfully without errors; git diff whitespace check passed. Initial sandbox run could not access Godot user settings; approved rerun passed. Actual executable is C:/Godot/Godot.exe.exe.
- Still required: visual walking test and Android check. Generated draft may need hand cleanup for facial readability and animation consistency; no claim of final art quality.
