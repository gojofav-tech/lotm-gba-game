## Original background restored

Klein’s room opens with the v4 texture and its original lighting. The room loads that finish directly.

The [art prompt](klein_room_16bit_art_prompt.txt) and the [16-bit preview](klein_room_16bit_preview.png) record the archived variant. See the [room preview](klein_room_original_preview.png) for the restored finish.

Current finish (2026-11-18): Room v4 retained. Mild pixel sampling added to background except desk, desktop objects and chair. Moonlight, geometry, player scale and movement remain as before. Ground floor v3 updates stair continuation and corner storage with dimmer/desaturated distant lamp lighting; corridor unchanged.

# Klein's room — first playable design

## Room restoration and straight ground-floor stairs — 2026-11-18

Restored home to klein_room_v4.png (left-side meter, wooden mirror back, original bed), retaining current Klein and all interactions; reverted gas descriptions accordingly. Added interior_finish.gdshader only to RoomArt: gentle18% maximum horizontal-edge shading, central moonlight preserved, no pixelation in home. Ground floor now uses moretti_ground_floor_v2.png, a straight upward stair flight, no turn or diagonal underside. Storage sits beside stairs. Ground-floor background gets mild480x320 sampling and26% maximum edge shade protected near lamp center(.63,.36); player is unaffected. Upstairs trigger is now [44,110,15,5], arrow points up, safe arrival(80,116). Previous art retained. Built-in imagegen prompt saved in ground_straight_art_prompt.txt. Ground-floor passage, closed doors, arrow and stair roundtrip tests passed; restored room checks passed; rendered previews inspected. Android/owner review pending.


## Dark corridor and ground floor

2026-11-18 map update: current corridor art is moretti_corridor_v3.png, all five gas lamps off, crimson end-window light, restrained wear, numbers201–204 and simple stair rails. Faint ambient visibility is retained for navigation. Current room art is klein_room_v6.png: gas meter and connected gray-white piping moved to right lamp area, angled reflective mirror detail, second pillow within unchanged bed footprint. Original versions retained. Tiny mirror crack detail needs owner review at game scale; no hand-authored pixel guarantee.

New scenes/maps/moretti_ground_floor.tscn uses assets/maps/moretti_ground_floor.png and data/maps/moretti_ground_floor.json. Includes landlord door, under-stair crates/broom/coal, mailboxes, notice board, one lamp and frosted front door/mat. Both doors remain closed. Corridor stairs now connect both ways; arrival points are outside triggers. Enter downstairs by walking into center of corridor stairs; return by approaching right side of ground-floor stair base. The side approach accommodates the drawn under-stair recess. Stair graphics are static, with immediate map transition rather than climbing animation. Ground-floor exact geometry is an interpretation of owner notes.

Validation: Godot rendered ground-floor passage/closed doors/stair round-trip checks passed, as did corridor/room regression checks and music continuity. Phone and owner visual review remain. No commit.


## Klein and main-theme update — 2026-11-18

The room now uses scenes/player/klein_sleep.tscn: dark hair, plain cream sleep shirt and muted trousers. Home-only 8% enlargement remains. Zhou is separately preserved for the future modern-era opening; formal Klein is a separate reusable scene. The main theme starts automatically and continues into the corridor. See CHARACTERS.md for outfit sheets and MORETTI_CORRIDOR.md for the V/R2 artwork comparison.


## Corridor implementation — 2026-11-18

The left mat now enters moretti_corridor.tscn and returns through its burgundy mat. The right mat (Melissa’s room) remains inactive. Return spawn (40,98.05) is outside the left trigger. Room sprite remains 8% larger; corridor uses default size. The closed washroom door, tenant doors and stairs are inaccessible. See MORETTI_CORRIDOR.md. Earlier inactive-left-exit entries below are historical.


## Latest adjustment — 2026-11-18

Current adjustment: restored the more spacious v4 artwork at 228x152, positioned (6,4): only 5% smaller per dimension than the original room. Rejected packed v5 remains archived. Room instance overrides only Player/Sprite2D to 1.08 scale, with position (0,-6.48); shared player and collision body remain unchanged, so other scenes use normal size. Object panel opacity is now 70%. Collision and inspection data match the restored layout. A swept collision check verifies the chair-to-mirror passage.

Earlier entries below record previous iterations.

## Open and test

Open `scenes/maps/klein_home.tscn` and press F6. F5 still launches the test town. Walk with existing controls; A / keyboard J examines the nearest interesting object without a floating A prompt. Bed and chair have no descriptions; the mirror has one line. Gold outward arrows appear only near exit mats and hide during dialogue. There are no interior door panels or door descriptions. The owner chose to keep both mat exits inactive until adjoining areas exist. No story, inventory pickup, weapon action, music or new character art is introduced.

## Files and layout

**Current revision 5:** `assets/maps/klein_room_v5.png` replaces v4 in the scene, at 204x136 positioned (18,12) within the fixed 240x160 view. Room area is about 28% smaller, with less empty floor and furniture arranged closer together. Player size and camera zoom are unchanged. Collision rectangles, inspection points, spawn and inactive exit mat positions were updated. Earlier images are retained.

All dialogue panels are now 204x44, with a serif font requested through `assets/fonts/dialogue_serif.tres` (Georgia, Noto Serif, Droid Serif, DejaVu Serif fallbacks). No proprietary font files are copied. An open-font download was unavailable; exact Android typography needs review and an open font can be bundled later. Object descriptions have no heading and use a pale ivory background at 80% opacity with opaque dark text. Character panels retain dark backgrounds and speaker names. See `docs/klein_room_dialogue_preview.png` for an actual render. The earlier revision notes below are historical.

- `assets/maps/klein_room_v4.png`: current 1536x1024 background with smaller furniture and two floor exit mats, displayed in a 240x160 world with canvas_items rendering. Player size is unchanged. Forced 240x160 shader sampling was removed to preserve detail. Previous versions remain for comparison.
- `scenes/maps/klein_home.tscn`: background, existing player and fixed camera. The player camera is disabled only in this scene instance; a mild tint helps the temporary sprite fit the room.
- `data/maps/klein_home.json`: collision rectangles, spawn, examine positions and original short descriptions based on the owner's supplied passage.
- `scripts/inspectable_room.gd`: generic JSON-driven collision and nearest-object inspection using the existing Dialogue autoload. No story names in system code.
- `docs/klein_room_preview.png`: actual Godot render with touch controls.
- `tools/check_room.gd`: verifies spawn, fixed camera, six examine targets plus two exit cues, clearance, dialogue opening, both outward arrows, inactive mat triggers and no interactions at bed/chair. Run with Godot `--headless --path . --script tools/check_room.gd --quit-after 300`; omit headless and add `-- --capture` to refresh previews. Point clearance does not replace a walking playtest.

North: pipe device, cabinet, window above study desk, lit lamp and cooking corner with empty pot. West/east: closed brown doors. Southwest: low bed. Lower center-right: mirror facing north toward the desk, so the camera sees its wooden back. Center: chair facing the desk, with walking paths on both sides and crimson light.

## Description versus interpretation

The owner's passage supplies the heavy desk, notebook, approximately eight books, ink bottle with angel embossing, round pen and cap, brass revolver, crimson window light, two side doors, low bed, cabinet with open upper doors and five drawers, pipe mechanism, cooking utensils, cracked mirror and bloody handprint.

Exact coordinates, north-facing window, bedding color and door destinations are design choices, not asserted novel facts. The owner requested the lit amber lamp, empty pot, chair, closed doors, moved bed/mirror, reduced wall damage, smaller handprint, sparse notebook lines and restrained exterior red specks/moon glow. The artwork simplifies tiny details: exact book count and angel embossing are not guaranteed legible. Examine text supplies detail without inventing the notebook's inscription or identifying the unknown mechanism.

## Art approach and limits

Revision 4 (2026-11-18): built-in imagegen reduced desk, cabinet, chair, stove, bed and mirror dimensions while preserving room size and atmosphere. Prompt requested roughly 25-30% smaller furniture, unchanged camera/player scale, restoration of floor in vacated areas, removal of all side-door artwork and two flat woven burgundy mats at doorless openings. Collision rectangles were resized to match; player scene and sprite were untouched.

Exit setup lives separately in JSON `exits`: `rect`, `point`, `exit_direction`, `enabled`, `target_scene`, `target_spawn`. Runtime creates an Area2D per mat. Both are disabled with empty destinations and produce no transition/warning. When adjoining scenes exist, set destinations and enable triggers, then test arrival positions outside destination triggers to avoid bounce loops. Room-edge collision remains intact while exits are inactive. Opening-door animation is no longer planned for this interior; sitting animation is still later work.

Revision 3 (2026-11-18): built-in imagegen edited only the side doors into thin straight top edges within wall thickness, removing the front-facing panels. Prompt preserved the approved room composition and lighting, with no baked arrows; the runtime draws arrows from per-door `exit_direction` data. The existing NPC A prompt in the separate test town is unchanged.

Built-in imagegen created a single furnished background. Prompt: compact orthographic 3:2 Victorian rented room, worn wood/plaster, desk beneath crimson-moon window, books/notebook/ink/pen/brass revolver/bloody handprint, open cabinet and gear mechanism to left, coal stove to right, opposite low bed, two side doors, cracked mirror, clear center passage, crisp handheld pixel styling and no characters or text.

Lighting is baked into the background, not dynamic. This is a reviewable room design rather than a finished reusable TileSet. Furniture cannot yet move independently or sort in front of the player. Collision prevents entry into the furniture footprints. Future editable tiles/furniture should follow the approved layout; do not treat this composition as the final whole-home plan.

Revision prompt (built-in imagegen, 2026-11-18): preserve first design's atmosphere and moderate pixel detail; close side-wall doors; move bed bottom-left and mirror in front of desk facing north; add aligned desk chair; reduce handprint; straighten books and stove; empty pot; reduce wall damage; add faint red exterior specks and localized brighter moon; slightly darken room sides; use sparse notebook lines and warm amber lamp. Original art remains available; the rejected coarse cartoon variant was not installed. Door-opening and sitting animations remain for the later story phase, requiring separate sprites rather than rotating a painted image.

## Validation and next review

Godot 4.7.2 import and revised rendered checks passed; actual preview inspected. Corrected a four-pixel background offset so image and collision coordinates align. Visual walking feel and Android still require the owner's review. Review furniture scale, mirror orientation and overall lighting before expanding the home. User instructed that committing should wait until the whole room design is accepted.

## Adjoining areas — owner notes, 2026-11-18

- Right exit: Melissa’s small room. Defer its interior; Klein does not enter it in the planned section.
- Left exit: the Morettis’ front wooden door opens immediately into a narrow, straight communal corridor. Closed wooden doors of other working-class tenants line the corridor.
- The communal washroom lies farther along the same corridor, near the far end and its single exterior window.
- A wooden staircase along the corridor descends to the ground floor, where landlord Mr Franky lives (name as supplied by owner).
- Next design scope: corridor and washroom approach. Exact lengths, door count, stair position and orientation are not yet specified. Both current exit triggers remain inactive until destinations are built.
