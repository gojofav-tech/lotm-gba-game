2026-11-29 — Replaced the filtered local NPC artwork with four redrawn game sheets for Tingen residents, Daffodil Street, Blackthorn and the dockside alley. Each uses the existing foot anchors. The visual review sheet includes the previous factory worker beside the new one and the Golden Indus style reference.

2026-11-29 — Added a reversible pixel-grid and palette pass for backgrounds, sprite sheets and tiles. Restyled the local human cast and gave the Daffodil walker a separate sheet. Comparison sheets are in docs/pixel_review.

2026-11-28 — Restored single-street travel and disabled outdoor preloading. Windows Godot passed the standalone scene and resource-release check plus nine route tests using the project’s default settings.

2026-11-28 — Connected the 16 approved outdoor story locations and enabled proximity-based loading. Windows Godot passed 76 scripted walking segments with a peak of six mounted streets. The Iron Cross return test verified that its old scene and artwork were released and its tea vendor returned to the saved position. A second check found routes from the Moretti entrance to the inspection range of every atlas pin. Android frame time and memory still need a device measurement.

2026-11-21 — Rebalanced all four Blackthorn interiors by scaling the environment, encounter points, exits and collision locations to 91.5% and raising local sprite height to 105%. Replaced map numbers and boxed borough labels with simplified landmark symbols and condensed outlined text based on the owner's follow-up reference. Verified the Blackthorn round trip, landmark icons, Y map access and the wardrobe hold in Windows Godot.

2026-11-21 — Completed part 5 with four Blackthorn scenes, eight cast sprites, an initially locked lower stair and the sealed Chanis Gate. Updated the city atlas to a zenith-view gray survey and moved all 31 pins to match. Secondary pins now recognize nearby inspection objects. Verified the full street, workroom and stair round trip, the key requirement and map location in Godot.

2026-11-21 — Completed part 4 with a two-way alley route from the docks, two bar exteriors, a closed range door, animated red lantern light, new hooded sprites and dockworkers. Added the in-game Tingen atlas with five boroughs and 31 landmark pins. Checked the notice pages, red flicker, side passage, map browsing and paused player movement in Godot.

2026-11-21 — Built part 3 of the Tingen map pass. Added the Tussock River Docks, a two-way south route at East Riverfront, solid wharf and pier edges, and five landmark inspections. Added clipped water ripples, moving quay fog, and two swinging chain lanterns. Godot checks exercised both crossings, both piers, warehouse collision and lantern movement. The existing East Borough and Municipal Square routes passed.

2026-11-21 — Applied the approved Municipal Square character style to the remaining live Tingen NPCs, the prototype town passerby, and the three roaming animals. Formal Klein now has new frames in all eight directions for walking and sprinting. Existing sprite files are retained. Ran Godot checks for the wardrobe change, sprint, footpath detours, animal gait, carriage yielding, the mime's exit, and district routes. Captured the revised cast in Iron Cross, Circus Square and Red Moonlight Street.

2026-11-21 — Completed the exterior for part 2 of the Tingen map pass. Added a two-way route between Municipal Square and the new Library and Commercial Street, four landmark inspections and solid constable NPCs. Replaced the five Municipal Square sprite references with the higher-detail Golden Indus resident atlas. The previous atlas is retained alongside it. Windows Godot checks exercised both crossings, all four landmarks, reading the library notice, constable collision and the existing square routes.

2026-11-21 — Built Municipal Square, part 1 of the remaining Tingen map work. Added original plaza and resident art, fountain ripples, solid scenery, strolling pedestrians, newspaper callouts and inspection text. Added return routes to Daffodil Street, Red Moonlight Street and the East Riverfront. Godot route checks cover all six crossings, fountain collision and all three newspaper pages. The existing West, North and East routes and street weather checks passed.

2026-11-21 — Restored the original bedroom texture and lighting. Built the West Borough exteriors with distinct art and a two-way route from Iron Cross through Circus Square and Lower Street to the poorhouse. Daffodil Street branches off the square. Placed ambient residents, a stopping public carriage, two dead-end alleys, and a closed poorhouse gate.

2026-11-21 — Restored the original Iron Cross Street and Red Moonlight Street finishes after the art review. The 44-color alternate images are saved as art references. The irregular gusts remain active on outdoor maps.

2026-11-21 — Exported Iron Cross Street and Red Moonlight Street in a shared 44-color palette for comparison. Replaced the continuous dust strips with short gusts that start at random points and disperse at different speeds. Windows Godot verified the artwork change, foreground alignment, dust movement, and the Iron Cross and North Borough routes.

2026-11-20 — Added the 37-color room variant and a saved original-art switch. Windows Godot verified both renders, the physical V binding, R2 input, reopening the saved selection, room interactions, and the Moretti route.

2026-11-20 — Fixed the reported East Riverfront wall and tree overlaps, centered both campus approaches, and made drifting dust visible across the outdoor maps. The rendered East Borough route walked around both trunks and approached both campus doors. The rendered weather test isolated the dust and compared its position across frames. The world atlas export uses a navy sea, sage and ochre terrain, and nearest-neighbor pixels from the reference image. The generated study informed the palette. Island, border and marker positions come from the reference. Android review remains pending.

2026-11-20 — Added low ground dust, corner litter and wet stone highlights to the eight playable exterior scenes. Swayed the tree crowns on Howes, the riverfront, Khoy and Vlad, and gave the river a downstream ripple pattern. The rendered Godot check compared frames of the willow, water and alley reflections with fog and dust frozen. Apartment, Iron Cross, North Borough and East Borough route checks passed. Android review remains pending.

2026-11-20 — Built and connected the cathedral back passage between the Blackthorn–Wilkell gap and the courtyard arch on Red Moonlight Street. The plaza mime leaves off camera after an encounter. Matched the Iron Cross alley boundaries to the crates, added depth to the north alley props, and opened the walkable garden recess on Vlad Street. Windows Godot runs walked the apartment, Iron Cross, North and East routes, the alleys and the returns. Android review remains pending.

2026-11-20 — Built the East Borough river crossing, Khoy University campus and Vlad Street. Added the east Howes exit, reverse spawns, river barriers, animated current, benches and foreground props, faculty and student sprites, and landmark inspections. The input-driven East Borough route passed from Howes through both campuses and back.

2026-11-19 — Tuned Iron Cross pedestrians and vendors individually against Klein’s sprite height. Added the North Borough exterior block with a carriage connection, public street routes, grate shortcut, landmark inspections and animated constable. Produced original art based on the supplied district brief.

2026-11-19 — Refreshed the straight idle/walk art for Klein’s two outfits. Added grounded idle breathing, real cat and dog gaits, and safer separated patrols. Added the 3.5-second carriage wait and collision-aware player sidestep. Godot checked the breathing, both animal gaits, and carriage movement after Klein clears the lane.

2026-11-19 — Added the standing wardrobe hold, three-second blackout, session outfit storage, and Shift/X sprint. Reused the original formal design for cardinal walking, generated complementary formal diagonals and new running cycles for both outfits, and packed the new sheets to the existing frame size.

2026-11-19 — Movement pass. Fixed missing foreground overlap on lamps, carts, the postbox, carriage sign, barrels, braziers and selected room furnishings. Gave three barrels solid bases. Removed early body-overlap exits, added narrow directional sills and cleared a recurring NPC snag at the apartment approach. Added diagonal Klein poses and turned pedestrian detours into separate, faced steps. Added street size and lighting refinements. Input-driven route covers the bedroom, corridor, washroom, stairs and street return.

2026-11-19 — Added street v3, bakery, carriage stop, postbox, window and puddle lighting, edge mist, windblown papers and the alley cat. Replaced pedestrian and carriage animations and added contact shadows. Verified the apartment transition with held move_up for 1.2 seconds after arrival and successful re-entry on fresh input. Corridor, stairs and washroom round trips passed. Washroom height increased 8% from its previous sprite height.

2026-11-18 — washroom scale and solid pixelated street actors: enlarged only washroom sprite by 10%; converted ambient actors to collision bodies, physics patrol movement, stop for player and resume when clear. Added frame-local pixel sampling matching Klein detail density. Washroom scale/revert and transitions passed; street tests passed for all seven actor collisions, worker stop/resume, traffic movement, carts, camera and apartment round trip. Captures inspected. Initial stop/resume test failure was caused by placing test worker outside its patrol range; corrected test route and synchronized physics before assertions. No commit.

2026-11-18 — modest washroom revision: built-in imagegen edited v2 into v3 following owner correction, removing heavy decay and ornate fixtures. Added wooden box toilet and small local gas lamp; round porcelain basin, rectangular mirror and plain surfaces. Updated descriptions and removed obsolete bucket collision. Godot import and washroom movement/inspection/round-trip checks passed; runtime capture inspected. Previous artwork retained; no commit.

2026-11-18 — antique washroom redesign and Iron Cross Street: Generated versioned washroom v2, street v1 and transparent residents atlas using built-in imagegen. Refit washroom collisions and proportions. Built connected street with breakfast-cart descriptions, building/cart collision, bounded scrolling, ambient pedestrian walk poses, dog and recurring carriage. Full apartment/street and corridor/washroom round trips passed; existing room/dialogue, corridor/home and ground-floor/stairs checks passed. Inspected runtime washroom, street entry, vendors, alley and overview captures. No commit per ongoing design-review preference. Audio effects, scripted wound event, trading, conversations and outdoor clothing/story sequencing remain later work.

2026-11-18 — communal washroom draft: Generated v1 background using built-in imagegen from owner notes, added scene and data, connected existing corridor washroom doorway. Added basin/mirror and toilet descriptions, collision around fixtures and partition, bottom exit mat. Godot import and washroom test passed (walkable passage, basin collision, reachable inspections, door round trip). Corridor/home regression round trip passed. Inspected rendered preview. Tap sound/animation and story wound reveal deferred; no commit pending design approval.

2026-11-18 — resumed finish pass: Built-in imagegen edited only ground-floor stair continuation and corner storage, saved as v3. Added mild background pixel sampling with desk/chair exemptions in home; localized ground-floor lamp illumination and reduced distant saturation. Reduced storage collision to match moved items. Godot import, room checks/capture and ground-floor checks/capture passed, including stair round trip, closed doors, safe arrivals and dialogue. Inspected both captures. No character or corridor edits; no commit, per owner's instruction to finish design first. Android visual review pending.

# DEVELOPMENT LOG

## Room restoration and straight ground-floor stairs — 2026-11-18

Restored home to klein_room_v4.png (left-side meter, wooden mirror back, original bed), retaining current Klein and all interactions; reverted gas descriptions accordingly. Added interior_finish.gdshader only to RoomArt: gentle18% maximum horizontal-edge shading, central moonlight preserved, no pixelation in home. Ground floor now uses moretti_ground_floor_v2.png, a straight upward stair flight, no turn or diagonal underside. Storage sits beside stairs. Ground-floor background gets mild480x320 sampling and26% maximum edge shade protected near lamp center(.63,.36); player is unaffected. Upstairs trigger is now [44,110,15,5], arrow points up, safe arrival(80,116). Previous art retained. Built-in imagegen prompt saved in ground_straight_art_prompt.txt. Ground-floor passage, closed doors, arrow and stair roundtrip tests passed; restored room checks passed; rendered previews inspected. Android/owner review pending.


## Dark corridor and ground floor

2026-11-18 map update: current corridor art is moretti_corridor_v3.png, all five gas lamps off, crimson end-window light, restrained wear, numbers201–204 and simple stair rails. Faint ambient visibility is retained for navigation. Current room art is klein_room_v6.png: gas meter and connected gray-white piping moved to right lamp area, angled reflective mirror detail, second pillow within unchanged bed footprint. Original versions retained. Tiny mirror crack detail needs owner review at game scale; no hand-authored pixel guarantee.

New scenes/maps/moretti_ground_floor.tscn uses assets/maps/moretti_ground_floor.png and data/maps/moretti_ground_floor.json. Includes landlord door, under-stair crates/broom/coal, mailboxes, notice board, one lamp and frosted front door/mat. Both doors remain closed. Corridor stairs now connect both ways; arrival points are outside triggers. Enter downstairs by walking into center of corridor stairs; return by approaching right side of ground-floor stair base. The side approach accommodates the drawn under-stair recess. Stair graphics are static, with immediate map transition rather than climbing animation. Ground-floor exact geometry is an interpretation of owner notes.

Validation: Godot rendered ground-floor passage/closed doors/stair round-trip checks passed, as did corridor/room regression checks and music continuity. Phone and owner visual review remain. No commit.


## Latest sleepwear clarity correction

Sleepwear clarity fix (2026-11-18): re-exported the original generated sleepwear art at 32x48 pixels per frame (96x192 sheet: assets/sprites/klein_sleep_detail_sheet.png), rather than enlarging the old 16x24 raster. klein_sleep.tscn uses scale 0.5; home overrides 0.54, preserving the same world size and 8% home enlargement. Sprite filtering is explicitly Nearest. Formal Klein and Zhou retain their existing sheets. Corridor shader remains background-only, with original/pixelated comparison unchanged. Rendered checks verified 16x24 world footprint, no player shader, nearest filtering, room/corridor transitions and dialogue. Previous sleepwear sheet retained. New enlarged review sheet: docs/klein_sleep_detail_design_sheet.png.


## 2026-11-18 — Klein variants, main theme and reversible corridor treatment

Preserved Zhou's texture and created a reusable Zhou scene for the owner's planned modern opening. Generated two Klein variants with the built-in image tool and prepared compact twelve-frame sheets. Home/corridor now use sleepwear Klein; formal coat/hat is available separately, without cane/pendant. Added a persistent looping Music autoload using the supplied main theme, detected as MP3 despite its .mpeg extension. Added mild pixelation as a reversible corridor-only shader, toggled by V/R2, preserving all geometry and the original texture.

Validation: clean final import; room checks passed; rendered corridor comparison and both controls passed; actual room round trip confirmed sleepwear texture, normal corridor size versus home 1.08 scale, continuous looping audio without restarting. Initial import referenced audio before its first import completed; subsequent import passed. Comparison test exposed synthetic just-pressed timing sensitivity; rising-edge held input resolved it. Automated shutdown now stops audio and drains mixer before quit to avoid cleanup warnings. No commit per owner request; phone/visual and listening review remain.


## Corridor proportions revision — 2026-11-18

Corridor visual revision 2: smaller plain straight-topped plank doors, approximately 28 world units tall beside the 24-unit sprite; dull fittings and small lamps; decorative gear box removed; restrained wear and floor repairs. Narrow stairs are now a straight-sided overhead descent. Stair collision is [277,113,48,47], with the walking lane and closed washroom retained. Current art: assets/maps/moretti_corridor_v2.png; original retained. Built-in imagegen used two edit passes; exact prompts are saved in docs/moretti_corridor_revision_prompts.txt. Godot import, rendered passage/stair checks and actual room round trip passed. Preview capture was corrected to stand outside the active home trigger. Android and owner visual review remain.


## Corridor implementation — 2026-11-18

Generated and installed matching corridor art, added scene/collision/layout, and verified the straight lane and blocked washroom. Automatic review initially blocked enabling a nonexistent destination; created and validated the scene first, then connected both mats. Added named spawn handling, camera following and arrow rotation to the existing generic room script. Godot rendered checks and actual round trip passed, including player-size restoration; existing room checks passed. Updated docs/previews; no commit.


## Latest adjustment — 2026-11-18

Restored v4 arrangement at 95% dimensions after owner found v5 too packed. Added room-instance-only 1.125 sprite scale and reduced object panel opacity from 80% to 70%. Updated geometry and screenshots. Godot rendered checks passed, including a swept movement across the chair/mirror passage, unchanged shared player scale, all inspection points, and dialogue wrapping/themes. No commit pending owner acceptance.

Earlier entries below record previous iterations.

## 2026-11-18 - compact room and dialogue refinement

- Installed room art revision 5 in the standalone scene. Physical footprint is 204x136 rather than 240x160; furniture placement is tighter, player size and fixed camera zoom unchanged. Updated collision, spawn, examine points and inactive exit mat coordinates. Previous art remains available.
- Shared dialogue panels reduced from 224x54 to 204x44 with serif typography. Object descriptions omit names and use a pale ivory panel at 80% opacity; character themes retain dark panels and names.
- Open-font download could not resolve from this environment. SystemFont requests Georgia/Noto Serif/Droid Serif/DejaVu Serif; Android appearance still requires review. No proprietary font binary was copied.
- Godot import passed. Rendered checks passed for all six inspection points, exit cues/inactivity, clearance, object description wrapping and distinct object/character themes. Reviewed actual room and object-panel captures. Android and walking feel still need owner review. No commit per the owner's instruction to finish room review first.

A diary of what we did, what broke, and what we learned. Newest entries at the bottom. Add one entry per work session.

## 2026-11-18 — furniture proportions and exit mats

- Owner preferred shrinking furnishings rather than enlarging the character. Generated and installed v4 artwork with a narrower desk and smaller cabinet, chair, stove, bed and mirror; player scene untouched.
- Removed interior door edges and added floor mats at side openings. Added JSON-configured Area2D exits, disabled with empty destinations per owner's answer. Removed door descriptions; six object descriptions remain.
- Adjusted furniture collision and mirror examine point. Godot import and rendered checks passed for object clearance, dialogue, exit cues and inactive triggers. Actual in-game preview inspected. No commit; room still under review.

## 2026-11-18 — doors and quiet object discovery

- Revised only side-door art to narrow edges aligned with walls; kept earlier image versions and installed v3.
- Removed floating A labels from room interactions, added proximity-only outward arrows, removed bed/chair descriptions and mirror's second line. Door destinations remain unfinished.
- Godot import and rendered checks passed: eight targets, collision clearance, dialogue, both arrow directions, arrow hiding and no bed/chair interaction. Refreshed normal and left-door screenshots. No commit per owner's instruction.

## 2026-11-18 — room visual revision

- Owner authorized continuing without commits until room design is approved. Preserved original room art, installed `klein_room_v2.png`, and never installed the rejected coarse variant.
- Removed forced 240x160 shader sampling, which caused excessive blockiness. Corrected background offset to align with world geometry.
- Revised closed doors, chair, bed/mirror positions and orientation, desk details, empty pot, wall damage, moon/exterior accents and amber lamp lighting. Updated furniture collision, ten examine points, spawn and descriptions.
- Godot import and rendered camera/interaction checks passed; updated actual screenshot inspected. Opening doors and seating Klein are still future animation work. Android and owner visual approval pending.

## 2026-11-17 — Klein room design session

- Began from a clean Git tree and the owner's supplied room description. Added a separate Klein home scene without changing existing maps, main scene or player systems.
- Generated a furnished crimson-lit room background, added data-driven collision and nine short examine interactions, and used a fixed camera. Doors are unconnected design placeholders.
- Saved actual Godot render in `docs/klein_room_preview.png`; documented assumptions and baked-art limitations in KLEIN_HOME.md.
- Validation: editor import, headless checks and rendered checks passed. Tests cover spawn, camera, examine target selection, collision clearance at targets and opening dialogue. Fixed type inference and test synchronization issues in the check script during validation. Android and owner visual review remain pending.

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

## 2026-11-18 — player scale refinement and adjoining-area brief

Reduced the room-instance-only player sprite enlargement from 12.5% to 8% (scale 1.08, offset -6.48). Shared player size remains unchanged. Recorded owner notes for Melissa’s deferred room and the left-side communal corridor, tenant doors, washroom/window and staircase to Mr Franky’s floor. No adjoining scene created or exit enabled.
## 30 November 2026 · Playable Iron Cross Street graybox

Added the optional street study under `scenes/maps/studies/`. The desktop route check walked Klein to the bakery, entered Circus Square, and returned to the original street. It also checked the Moretti front door, the return through the apartment, and collision with the terrace and a curb lamp.
## 30 November 2026 · Y atlas

Added the coloured five-borough atlas with a switch back to the original survey. Verified Y, the marker on all 16 outdoor maps, the Moretti apartment anchor, eastward movement and the Smyrin Bakery location on Windows. The Blackthorn, dockside and wardrobe checks passed.

Replaced the polygon draft with an original overhead street engraving inspired by the Tingen survey shared by Windvally. Registered the illustration to scene landmarks so the circus, cathedral, fountain, library and piers line up with their symbols. Street geometry and entrances belong to the playable scenes.
