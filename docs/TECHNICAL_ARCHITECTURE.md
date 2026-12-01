2026-11-29 — PixelReview swaps texture data for the V/R2 comparison, including sprites that use an atlas. The backups in assets/art_originals mirror the game art folders. The pixel audit rebuilds cleaned textures from backup and reports their grid sizes in docs/pixel_review/audit.csv. It reads the four redrawn resident sheets directly as native-grid artwork. They share 96 palette entries and use foot-aligned 48 × 46 cells.

2026-11-28 — Street transfers use the enabled exits and travel interactions in each map’s JSON. SceneChanger fades out, loads the target scene, places Klein at the named spawn and fades back in. It waits for movement input to return to neutral before accepting another crossing. The continuous outdoor setting defaults to false and neighboring street preloading is disabled.

2026-11-21 — Blackthorn's room art and coordinates share an 8.5% reduction. Only local sprite heights increase, so character collision body size remains consistent. The map's existing landmark dataset now selects a frame from the illustrated icon sheet. Y opens the atlas unless a usable wardrobe is the current interaction.

2026-11-21 — Blackthorn builds on the shared inspection and scene transitions. An inspection can grant a named session key. A travel interaction may require that key and use its inspection text while locked. The map selects a nearby secondary landmark by matching the current scene and inspection ID, with the scene's main pin as a fallback.

2026-11-21 — TingenMap builds its borough buttons, legend and pin positions from `data/maps/tingen_city_map.json`. It pauses the current scene and restores touch controls when dismissed. M and L1 open it outside of dialogue and fades. The alley reuses the shared street renderer with an optional color on the flickering lamp entry.

2026-11-21 — The dock scene reuses directional transitions, foreground depth and street atmosphere. The dock water material draws only over water polygons, with stronger ripples close to wharf and pier edges. River fog drifts separately across the lower map. Each lantern is a small reusable scene whose pendant rotates from the chain pivot and shifts its amber light pool as it swings.

2026-11-21 — The Tingen resident and animal atlases are selected by the ambient actors' existing layout fields. Front and back pedestrian poses can match side-view scale through the optional vertical scale factor. Formal Klein's three textures use the existing 32 × 48 frame grid, foot baseline, and outfit switch. Collision shapes and animation speeds carry over.

2026-11-21 — Library and Commercial Street reuses the shared outdoor scene, directional transitions, and nearest-object dialogue. Polygons follow the edges of the lane back to the square. The Golden Indus resident atlas uses 48 × 46 frames for live walking and idle poses across both maps, with existing solid foot shapes and depth ordering.

2026-11-21 — Municipal Square uses the shared outdoor layout and directional scene transitions. Its fountain replaces the shared river effect with a local ripple material clipped to the basin. Foreground art follows the same depth ordering as the other streets. Ambient actors can optionally cycle through short nearby callouts from map data. Callouts disappear during dialogue and scene transitions.

2026-11-21 — West Borough uses the existing JSON map layouts for scenery collision, foreground art, scene exits, and inspectable landmarks. The poorhouse and Lower Street use an optional low drifting haze. Each exit uses a directional threshold and a return spawn clear of that threshold.

2026-11-21 — The RoomArt switch updates every foreground texture and its sample coordinates. Their world-space positions stay aligned with the collision map. StreetWeather samples clear ground across the camera view, fades particles at solid geometry, and waits two to six seconds before the next gust after the last mote settles.

2026-11-20 — RoomArt uses the shared comparison script with an optional second texture. It derives scale from the texture dimensions to retain the same world-space footprint. The whole-room texture uses nearest filtering. The room choice is saved to user://art_preferences.cfg.

2026-11-20 — East Riverfront adds collision at the visible trunk roots and follows the west retaining wall with a collision polygon. River trees and campus flowerbeds reuse the foreground depth layers. The campus layout supplies two approach centers. Its camera blends toward the nearest path and uses matching framing once Klein is on either approach. Street dust has a shared gust speed and each mote takes a slightly different path. The cathedral passage sets its drift along the alley.

2026-11-20 — StreetAtmosphere builds one StreetWeather layer per outdoor map. Map JSON places dust strips, litter and wet patches in world coordinates and locates wind masks in source-art pixels. The shared art material moves leaf pixels inside those masks and keeps the existing foreground cutouts aligned. Wet stone and water use small shader regions below the actors. The river current follows the existing water polygons.

2026-11-20 — The cathedral back passage uses the shared layout loader. Wall polygons enclose the narrow path, directional exit thresholds sit inside the openings, and return spawns clear the thresholds. Foreground arch cutouts sort by ground height. The Zouteland art shader samples only the alley region at a slightly coarser resolution. Encountered cameos persist in PlayerState for the current session and despawn once their whole sprite passes outside the visible play area or the scene fades out.

2026-11-20 — Three connected East Borough scenes reuse the standard walking controller, outfit persistence and directional fade exits. The map loader accepts optional solid polygons for curved barriers. The riverfront keeps its bridge open between two solid bank and parapet shapes, with a subtle shader drawn only over water polygons. A brighter preset gives East Borough clear early-morning light.

2026-11-19 — The three North Borough scenes use their own JSON layouts with the existing player, obstacle physics, prop depth layers and lighting. A travel object invokes SceneChanger through the interaction action. Street boundaries still require outward movement. Camera bounds respect each scene zoom. The smaller Iron Cross human scales are map-local and keep the original solid footprints.

2026-11-19 — Cardinal walk uses four poses per row with left mirrored from right. Idle breathing changes only the drawn sprite around its foot anchor. Walk, run, and collision keep their own base sizes. The cat/dog have separate patrols and animated steps. PublicCarriage counts continuous time blocked by Klein, then asks the player to select a collision-checked curb lane. The player walks there under normal collision and waits for held input to return to neutral.

2026-11-19 — The cabinet entry in the bedroom JSON declares the formal outfit. inspectable_room.gd handles the continuous hold and progress bar, SceneChanger handles the locked fade, and PlayerState carries the choice through map changes. Player.gd keeps the current body, changes the visual sheets, and selects stride frames by actual distance covered. Sprint uses 90 world units per second at full input, compared with 60 for walking. Both Klein outfits use 32×48 game cells, with four running poses per facing and mirroring for left-facing views.

2026-11-19 — Inspectable room exits compare the player center and directional input with a slim threshold in the map JSON. Foreground polygons reuse the original art and shader at prop-base depth, so the same collision shapes work from either side. Klein reads actual motion to pick his diagonal or cardinal frames. Pedestrian detours follow one axis per step and select front or rear frames as the route turns.

2026-11-19 — SceneChanger fades with an autoload CanvasLayer and gates movement during the change and until held input returns to neutral. StreetAtmosphere adds soft PointLight2D textures, a CanvasModulate night_blend setting, scrolling edge mist, foot shadows and wind-driven paper sprites. Moving residents use six walk frames. The carriage uses three gait frames and pauses at the stop. Animation advances with distance walked. Washroom Sprite2D scale is (0.55, 0.594) and the player collision body keeps its original size.

2026-11-18: Washroom Sprite2D override scale (0.55,0.55), offset (0,-6.6); body scale remains 1. Street ambient_actor now CharacterBody2D, physics movement via move_and_collide, per-content footprint rectangles (people10x8, dog14x7, carriage56x12). Actors layer2; street player layer5/mask3, walking actors mask7, carriage mask6 so offscreen wrapping ignores scenery but detects player/residents. Actor shader quantizes within current atlas frame to two pixels per world unit, preventing frame bleed. Tests verify each actor collision and walking NPC stop/resume.

Washroom v3 (2026-11-18): scene now uses moretti_washroom_v3.png at the same 160x160 size and offset. Removed obsolete bucket collision; updated descriptions for box toilet, gas lamp and round basin. Existing entry/exit and mild sampling retained. Lamp/moon illumination is baked in the artwork.

Current exterior/washroom implementation (2026-11-18): Washroom v2 displays at 160x160 at (40,0), updated JSON solids/inspection points/entry spawn. New iron_cross_street.tscn and JSON use 480x240 background, camera follows both axes clamped to visible 240x160 area. inspectable_room.gd optionally creates ambient_actor.gd nodes from JSON; textures, atlas rectangles, patrol endpoints and speeds are content data. Ambient sprites are non-blocking, two-pose walking residents, static vendors and single-pose moving dog/carriage; paused during dialogue. Street actors/player sort by feet Y. New ground-floor street_exit and FromStreet spawn connect to street apartment_exit/FromApartment. Corridor art and lighting untouched. Main theme persists. Original washroom v1 retained.

Washroom (2026-11-18): scenes/maps/moretti_washroom.tscn reuses inspectable_room.gd, normal-size Klein sleepwear and fixed camera. Background moretti_washroom_v1.png displays at 192x128, position (24,16), mild 576x384 sampling. data/maps/moretti_washroom.json defines furniture collisions, inspections and bottom exit. Corridor JSON adds washroom_exit and FromWashroom spawn (110,116); corridor artwork and shaders unchanged. Washroom FromCorridor spawn (129,119) avoids exit bounce.

Current finish (2026-11-18): interior_finish.gdshader supports optional protected desk/chair UV rectangles and per-material ambient dimming/desaturation. Home uses 480x320 sampling with desk/chair exclusions. Ground uses moretti_ground_floor_v3.png, lamp center (0.63,0.31), dimming 0.27 and desaturation 0.48 outside the light. Storage collision is [7,107,26,21]. Corridor uses its separate unchanged shader. Previous ground v2 and room v4 source art remain available.

# TECHNICAL ARCHITECTURE

## Room restoration and straight ground-floor stairs — 2026-11-18

Restored home to klein_room_v4.png (left-side meter, wooden mirror back, original bed), retaining current Klein and all interactions; reverted gas descriptions accordingly. Added interior_finish.gdshader only to RoomArt: gentle18% maximum horizontal-edge shading, central moonlight preserved, no pixelation in home. Ground floor now uses moretti_ground_floor_v2.png, a straight upward stair flight, no turn or diagonal underside. Storage sits beside stairs. Ground-floor background gets mild480x320 sampling and26% maximum edge shade protected near lamp center(.63,.36); player is unaffected. Upstairs trigger is now [44,110,15,5], arrow points up, safe arrival(80,116). Previous art retained. Built-in imagegen prompt saved in ground_straight_art_prompt.txt. Ground-floor passage, closed doors, arrow and stair roundtrip tests passed; restored room checks passed; rendered previews inspected. Android/owner review pending.


## Dark corridor and ground floor

2026-11-18 map update: current corridor art is moretti_corridor_v3.png, all five gas lamps off, crimson end-window light, restrained wear, numbers201–204 and simple stair rails. Faint ambient visibility is retained for navigation. Current room art is klein_room_v6.png: gas meter and connected gray-white piping moved to right lamp area, angled reflective mirror detail, second pillow within unchanged bed footprint. Original versions retained. Tiny mirror crack detail needs owner review at game scale; no hand-authored pixel guarantee.

New scenes/maps/moretti_ground_floor.tscn uses assets/maps/moretti_ground_floor.png and data/maps/moretti_ground_floor.json. Includes landlord door, under-stair crates/broom/coal, mailboxes, notice board, one lamp and frosted front door/mat. Both doors remain closed. Corridor stairs now connect both ways; arrival points are outside triggers. Enter downstairs by walking into center of corridor stairs; return by approaching right side of ground-floor stair base. The side approach accommodates the drawn under-stair recess. Stair graphics are static, with immediate map transition rather than climbing animation. Ground-floor exact geometry is an interpretation of owner notes.

Validation: Godot rendered ground-floor passage/closed doors/stair round-trip checks passed, as did corridor/room regression checks and music continuity. Phone and owner visual review remain. No commit.


## Latest sleepwear clarity correction

Sleepwear clarity fix (2026-11-18): re-exported the original generated sleepwear art at 32x48 pixels per frame (96x192 sheet: assets/sprites/klein_sleep_detail_sheet.png), rather than enlarging the old 16x24 raster. klein_sleep.tscn uses scale 0.5; home overrides 0.54, preserving the same world size and 8% home enlargement. Sprite filtering is explicitly Nearest. Formal Klein and Zhou retain their existing sheets. Corridor shader remains background-only, with original/pixelated comparison unchanged. Rendered checks verified 16x24 world footprint, no player shader, nearest filtering, room/corridor transitions and dialogue. Previous sleepwear sheet retained. New enlarged review sheet: docs/klein_sleep_detail_design_sheet.png.


## Character variants, audio and art comparison — 2026-11-18

player.tscn defaults to klein_sleep_sheet.png. Inherited klein_sleep/klein_formal/zhou_mingrui scenes explicitly select character textures; home/corridor instantiate klein_sleep. Zhou's old sheet is copied byte-for-byte to zhou_mingrui_sheet.png. All retain 3x4 frames and 16x24 frame dimensions.

Music autoload uses scenes/ui/music.tscn + scripts/music.gd. Audio content stays in the scene; player loops the MP3, plays at -12 dB and survives map transitions. assets/audio/main_theme.mp3 is a byte-for-byte copy of the user's .mpeg file, identified by ID3 plus MPEG audio frame headers; no transcoding. No gray-fog audio added. Automated tests stop audio and briefly allow mixer cleanup before quitting.

CorridorArt uses art_comparison.gd and corridor_pixelation.gdshader, sampling a 960x320 grid over the 480x160 map. Default mildly pixelated. compare_art input action is V; btn_r2 also toggles. Rising-edge held-input detection works with keyboard and touch. Static chosen_mode remembers the selection across scene visits within one run. Original PNG and geometry are unchanged; uncheck Lightly Pixelated in the CorridorArt inspector for original as the launch default. User's main-scene change to KleinHome was preserved.


## Corridor proportions revision — 2026-11-18

Corridor visual revision 2: smaller plain straight-topped plank doors, approximately 28 world units tall beside the 24-unit sprite; dull fittings and small lamps; decorative gear box removed; restrained wear and floor repairs. Narrow stairs are now a straight-sided overhead descent. Stair collision is [277,113,48,47], with the walking lane and closed washroom retained. Current art: assets/maps/moretti_corridor_v2.png; original retained. Built-in imagegen used two edit passes; exact prompts are saved in docs/moretti_corridor_revision_prompts.txt. Godot import, rendered passage/stair checks and actual room round trip passed. Preview capture was corrected to stand outside the active home trigger. Android and owner visual review remain.


## Corridor implementation — 2026-11-18

Added moretti_corridor.tscn and JSON layout: 480x160 background with horizontal camera clamped to x120–360. inspectable_room.gd supports named arrival points, optional following camera, rotated exit arrows and a departure guard. Home/corridor triggers are enabled only after both scenes were created and validated; safe arrival points prevent bounce loops. Shared player size is normal in corridor, 1.08 only in home.


## Latest adjustment — 2026-11-18

Current room: v4 texture at scale 0.1484375 and position (6,4), world footprint 228x152. Scene-local Sprite2D override is scale 1.08; shared player resource and 12x12 collision remain unchanged. Scene changes instantiate normal player size elsewhere. Object-theme opacity is 0.70. Geometry and interaction coordinates are mapped from original v4 using (6,4)+0.95*point.

Earlier entries below record previous iterations.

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
- **Current room/dialogue revision 5:** `klein_room_v5.png` displayed at 204x136, offset (18,12), fixed camera unchanged. Collision/examine/exit coordinates updated in JSON. Shared dialogue panels are 204x44; `assets/fonts/dialogue_serif.tres` requests installed serif fonts. Room inspection explicitly uses the `object` theme (pale 80% opacity, no names); tingen/fog character styles retain dark backgrounds. Exact font can differ by device until an open font is bundled. Room revision notes below describe earlier steps.
- **Exit mats (room revision 4):** six examine objects and two separate JSON exit entries. Each exit creates an Area2D, monitored only with `enabled=true` and a non-empty destination. Both currently remain disabled. Nearby exit arrows are independent of interaction text. Room uses `klein_room_v4.png`, with smaller collision footprints; player size is unchanged.
- **Room discovery cues:** `inspectable_room.gd` draws a Polygon2D arrow only when the nearest target has `exit_direction` (-1 left, +1 right). It hides during dialogue and away from doors. Object A labels are removed from this room system; existing test NPC behavior is unchanged. Room uses `klein_room_v3.png`.
- **Standalone room design:** `klein_home.tscn` uses `inspectable_room.gd` and `data/maps/klein_home.json` for solid furniture, boundaries and nearest-object A interaction. A fixed camera frames a 240x160 world. Existing player, dialogue and touch autoloads are reused; test town remains main scene. Lighting is baked. Revision 2 renders detailed art directly with canvas_items; the coarse pixel-sampling shader was removed. See KLEIN_HOME.md.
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
## Optional street layout studies

`scenes/maps/studies/iron_cross_street_graybox.tscn` uses the shared room script, Klein scene and worker movement. The study has its own texture under `assets/maps/studies/` and its own collision, foreground and exit data under `data/maps/studies/`. Its two exits lead to existing destinations. The normal city routes still point to the original street. Open the study and press F6 to run it directly.
## Atlas editions

The city map uses `assets/maps/tingen_night_atlas.png` for the engraved colour plate and `tingen_city_map_survey.png` for the original survey with its landmark index. Each opening samples Klein’s outdoor position or the parent building for an interior. In `data/maps/tingen_city_map.json`, `engraving_point` pairs a surveyed landmark with its measured location on the illustration, expressed as fractions of the image width and height. The atlas triangulates those points once and interpolates both icons and player positions within each triangle. The original directly uses survey coordinates. `atlas_label` positions a borough or river name, and `atlas_icon` enables a citywide landmark icon. The edition choice lasts for the game session.
