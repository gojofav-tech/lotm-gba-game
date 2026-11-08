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
