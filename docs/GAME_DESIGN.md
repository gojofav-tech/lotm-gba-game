# GAME DESIGN — Merlin Hermes RPG

*Last updated: 8 Nov 2026. This is a living document. Update it whenever a design decision changes.*

## 1. One-line pitch

A GBA-style, top-down pixel-art RPG for Android, inspired by the mystery and supernatural atmosphere of *Lord of the Mysteries* (LOTM), with real-time combat instead of turn-based battles.

## 2. Core pillars

1. **Atmosphere first:** mystery, dread and wonder, in a small detailed world.
2. **Explore and talk:** towns, enterable buildings, NPCs, secrets.
3. **Real-time supernatural abilities:** abilities with cooldowns, not menu-based battles.
4. **Finish small things:** one playable section beats one giant plan.

## 3. Target platform and screen

- **Primary platform:** Android phones. Development happens on a laptop.
- **Orientation:** landscape.
- **Base resolution:** 240×160 (3:2, the GBA's own size), scaled up with crisp pixels.
- **Black bars** on wide phones are intentional. On-screen controls can sit in them (Phase 8).
- **Tile size:** 16×16.
- **Movement:** smooth four-directional (not tile-by-tile grid), because it suits real-time combat.

## 4. Story scope

- **Long-term destination:** a full game covering Volume 1 (Clown) of LOTM, plus original side-story content where it makes the game more fun.
- **Near-term target:** a small prototype, then a **vertical slice**: one complete mini-chapter of Volume 1 at full quality.
- Volume 1 is built by repeating proven systems with new content, not by building everything at once.

## 5. Prototype scope (what we are building first)

- One small top-down area.
- A controllable player with collision and a following camera.
- At least one NPC with interaction and a dialogue box.
- One small objective or quest.
- One simple real-time ability.
- One basic encounter.
- Save/load, if practical.

## 6. Systems overview (long-term, not all in the prototype)

Movement, exploration, NPCs and dialogue with choices, quests, inventory and items, character attributes, supernatural abilities, real-time enemies, cooldowns, progression, save/load.

## 7. Open design discussions (backlog, not yet decided)

These are ideas to discuss **after** the player controller works.

- **Combat style:** how real-time fights feel (dodging, aiming, range, melee).
- **Powers and progression:** how Beyonder-style abilities and advancement work in game terms.
- **Sealed artifacts:** how they appear in play (risk and reward, special effects).
- **Beyonder items:** what they do and how they are found.
- **Side-story content:** original additions to the Volume 1 storyline.

## 8. Intellectual property and release

- The current build is a **private fan-game learning project**.
- LOTM's characters, names, story, setting and artwork are protected. A disclaimer does not make an unlicensed public release safe.
- **Before any public or Google Play release:** obtain permission, or replace everything protected with original characters, names, locations, lore and art.
- **Design rule:** keep LOTM-specific content (names, dialogue text, art) in `data/` and `assets/`, separate from the game's systems in `scripts/`. That keeps replacement easy.
