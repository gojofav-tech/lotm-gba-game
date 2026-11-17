# TECHNICAL ARCHITECTURE

## Stack
Godot 4.7.2 stable, GDScript, 2D top-down. Android first (landscape), developed on a Windows laptop. Git for version control. Godot path: `C:\Godot\Godot.exe`.

## Display (Project Settings, Advanced on)
| Setting | Value | Why |
|---|---|---|
| Viewport Width / Height | 240 / 160 | GBA-style base resolution |
| Window override | 1280 / 576 | Laptop test window, shaped like the phone |
| Stretch Mode | `canvas_items` | UI renders at full resolution (crisp) |
| Stretch Aspect | `expand` | Fills the phone screen; side bars are covered by UI panels |
| Handheld Orientation | Landscape | Android |
| Default Texture Filter | `Nearest` | Pixel art stays sharp |
| Renderer (+ mobile override) | `gl_compatibility` | Safest on Android |
| Snap 2D transforms/vertices to pixel | on | Reduces tile seams at fractional scale |

## Folders
`assets/` (`audio`, `sprites` incl. `ui`, `tilesets`), `data/`, `docs/`, `scenes/` (`maps`, `player`, `ui`), `scripts/`.

## Systems built
- **Player art (2026-11-17):** transparent 48x96 sheet, 3x4 frames of 16x24; rows down/left/right/up. Sprite2D scale 1, position (0,-6). Existing animation and collision remain unchanged. See CHARACTERS.md for preparation and preview files.
- **Verified executable:** this machine currently has `C:\Godot\Godot.exe.exe` (double extension); use it for command-line checks rather than the older path above.
- **Player:** `scenes/player/player.tscn` + `scripts/player.gd` (CharacterBody2D, speed 60, reads move actions, Camera2D child).
- **Maps:** TileMapLayer `Ground` with a shared TileSet (`assets/tilesets/*.tres`, physics layer for solid tiles). `town.tscn`, `house_interior.tscn`, `test_map.tscn`. Main scene: the town.
- **Transitions:** autoload `SceneChanger.go_to(scene, spawn)`; `door.gd` on Area2D doors; `map.gd` places the player at the named Marker2D.
- **Touch UI:** autoload scene `touch_controls.tscn` (CanvasLayer) with a VirtualJoystick and TouchScreenButtons, built by `touch_ui.gd`; black side panels sized from the viewport.
- **Input actions:** `move_left/right/up/down`; `btn_a/b/x/y`; `btn_l1/l2/r1/r2`.

## Conventions
- Lowercase_with_underscores file names; scene and script names match.
- Code uses input actions, never raw keys.
- LOTM-specific content lives in `data/` and `assets/`, systems in `scripts/`.
- Commit after each working step with a clear message.
- Do not scale collision bodies to resize them; resize shapes. Move files inside Godot's FileSystem panel. Add children by right-clicking the parent.
