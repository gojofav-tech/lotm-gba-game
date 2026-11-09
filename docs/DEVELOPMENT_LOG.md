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
