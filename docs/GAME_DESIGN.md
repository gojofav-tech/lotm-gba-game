# GAME DESIGN — Merlin Hermes RPG

*Living document. Last updated 2026-11-11.*

## 1. Pitch
A GBA-style, top-down pixel-art RPG for Android, inspired by the mystery and supernatural atmosphere of *Lord of the Mysteries* (LOTM), with real-time combat.

## 2. Pillars
1. Atmosphere first: mystery, dread, wonder, in small detailed places.
2. Explore and talk: towns, interiors, NPCs, secrets.
3. Real-time supernatural abilities with cooldowns, not menu battles.
4. Finish small things: one playable section beats one giant plan.

## 3. Platform and screen
- Character art direction (2026-11-17): compact top-down handheld-style overworld sprites, using 16x24 frames for the current player draft. Favor readable silhouettes and simple pixel clusters over tall illustrated characters. Zhou Mingrui's modern outfit remains a temporary appearance.
- Android phones, landscape. Developed on a laptop.
- 240x160 base resolution (3:2), scaled with crisp pixels. Black bars on wide phones are intentional; on-screen controls can sit there (Phase 8).
- 16x16 tiles. Smooth four-directional movement.

## 4. Story scope
- Destination: the main story of Volume 1 (Clown), chapters 1 to 213. Main beats only, not everything the protagonist does.
- Near term: prototype, then a vertical slice (one complete mini-chapter at full quality), then the rest by repeating proven systems with new content.
- Story beats are data entries of a few reusable types: conversation, investigation, divination puzzle, fight, Tarot gathering.
- The owner is re-reading or summarising Volume 1 and will write notes per scene: where, who, what the player does, items, danger/corruption, the iconic moment, the mood. Those become data files.

## 5. Signature features (backlog unless noted)
- **Corruption:** hidden locations and easter eggs where the protagonist is slowly corrupted, because he is weak in Volume 1. A visible meter with effects (colour shift, flickering NPCs, unreliable controls) and a way to recover.
- **Digestion meter** for the current potion sequence and an **acting counter**. Acting fills through story and in-character choices, not grinding. A full meter triggers a ritual or advancement scene.
- **Sealed artifacts and Beyonder items** from Volume 1, each with a lore card, a distinctive effect and a cost. Grades 0 to 3 follow the novel's convention. Stored as data entries (code, name, grade, effect, cost, where it appears).
- **Tarot Club (gray fog) hub:** conversation with members, **trade** of items, **commissions** (give a member a mission; results arrive after in-game time), and buying or selling information. Needs dialogue (Phase 3), quests (Phase 4) and inventory (Phase 5) first.
- Optional original side content, if it makes the game more fun.

## 6. Combat (undecided, decision pending)
1. Cooldown action-lite: simple, phone-friendly, but plain.
2. **Prepare and outwit (leading option):** short tense fights; read the enemy with divination and spirit vision, set tricks and tools, dodge or escape. Weak protagonist power fantasy; fits touch controls (one joystick, two or three buttons).
3. Hybrid: mostly option 2, with occasional artifact-powered set pieces.

## 7. Prototype scope
One small area, a controllable player with collision and camera, an NPC with dialogue, a small objective, one real-time ability, one basic encounter, save/load if practical.

## 8. Release and IP
- Currently a private fan-game learning project.
- The owner intends to try a Google Play release and, if rejected, publish it as a free fan game elsewhere. Their decision. They will not use the official title; a game name will be chosen when the game is finished.
- Practical notes: character names and in-world terms are protected as well as the title; repeated rejections can affect a developer account.
- Design rule that stays: LOTM-specific content (names, text, art) lives in `data/` and `assets/`, separate from systems in `scripts/`, so it can be swapped.
