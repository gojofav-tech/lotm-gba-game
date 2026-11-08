# TECHNICAL ARCHITECTURE

*Keep this simple. Only record decisions we have actually made.*

## Stack

| Item | Choice |
|---|---|
| Engine | Godot 4.7.x |
| Language | GDScript |
| Game type | 2D, top-down |
| Primary platform | Android (landscape) |
| Dev machine | Windows laptop |
| Version control | Git (optional GitHub backup later) |

## Display settings (Project → Project Settings, Advanced on)

| Setting | Value | Why |
|---|---|---|
| Display → Window → Viewport Width / Height | 240 / 160 | GBA-style base resolution |
| Display → Window → Window Width / Height Override | 960 / 640 | 4× window for laptop testing only |
| Display → Window → Stretch → Mode | `viewport` | Renders at 240×160, then enlarges, so pixels stay crisp |
| Display → Window → Stretch → Aspect | `keep` | Preserves 3:2, uses black bars on wide phones |
| Display → Window → Handheld → Orientation | Landscape | Android holds the game sideways |
| Rendering → Textures → Default Texture Filter | `Nearest` | Prevents blurry pixel art |
| Rendering → Renderer | Compatibility | Safest and most widely supported on Android |

*Menu names may differ slightly in 4.7. Fix this table if they do.*

## Folder structure

```
res://
├── assets/
│   ├── audio/
│   ├── sprites/
│   └── tilesets/
├── data/        (dialogue, quests, items: swappable content)
├── docs/        (these planning documents)
├── scenes/
│   ├── maps/
│   ├── player/
│   └── ui/
└── scripts/
```

## Conventions

- Folder and file names: lowercase with underscores, no spaces (`player_controller.gd`).
- Scene and script names match (`player.tscn` and `player.gd`).
- GDScript: `snake_case` for variables and functions, `PascalCase` for node names.
- **Content vs. systems:** LOTM-specific names, text and art live in `data/` and `assets/`. Systems live in `scripts/` and never hard-code story content. This keeps an IP swap easy.
- Input: define actions (`move_left`, `move_right`, `move_up`, `move_down`, `interact`) in Input Map, never raw keys in code. Keyboard and touch controls then both feed the same actions.
- Commit after each stable milestone, with a clear message.

## Systems built so far

None yet. Next up: the player controller (Phase 1).
