Current washroom (2026-11-18): Door now reaches antique washroom v2, narrower 160x160 design with timber stall and enamel basin. Return position remains (110,116); corridor appearance is unchanged.

Washroom connection (2026-11-18): Previously blocked washroom door at (110,97) now enters moretti_washroom.tscn. Return spawn (110,116). Corridor art, proportions, lighting and comparison toggle preserved.

# Moretti communal corridor — first playable design

## Room restoration and straight ground-floor stairs — 2026-11-18

Restored home to klein_room_v4.png (left-side meter, wooden mirror back, original bed), retaining current Klein and all interactions; reverted gas descriptions accordingly. Added interior_finish.gdshader only to RoomArt: gentle18% maximum horizontal-edge shading, central moonlight preserved, no pixelation in home. Ground floor now uses moretti_ground_floor_v2.png, a straight upward stair flight, no turn or diagonal underside. Storage sits beside stairs. Ground-floor background gets mild480x320 sampling and26% maximum edge shade protected near lamp center(.63,.36); player is unaffected. Upstairs trigger is now [44,110,15,5], arrow points up, safe arrival(80,116). Previous art retained. Built-in imagegen prompt saved in ground_straight_art_prompt.txt. Ground-floor passage, closed doors, arrow and stair roundtrip tests passed; restored room checks passed; rendered previews inspected. Android/owner review pending.


## Dark corridor and ground floor

2026-11-18 map update: current corridor art is moretti_corridor_v3.png, all five gas lamps off, crimson end-window light, restrained wear, numbers201–204 and simple stair rails. Faint ambient visibility is retained for navigation. Current room art is klein_room_v6.png: gas meter and connected gray-white piping moved to right lamp area, angled reflective mirror detail, second pillow within unchanged bed footprint. Original versions retained. Tiny mirror crack detail needs owner review at game scale; no hand-authored pixel guarantee.

New scenes/maps/moretti_ground_floor.tscn uses assets/maps/moretti_ground_floor.png and data/maps/moretti_ground_floor.json. Includes landlord door, under-stair crates/broom/coal, mailboxes, notice board, one lamp and frosted front door/mat. Both doors remain closed. Corridor stairs now connect both ways; arrival points are outside triggers. Enter downstairs by walking into center of corridor stairs; return by approaching right side of ground-floor stair base. The side approach accommodates the drawn under-stair recess. Stair graphics are static, with immediate map transition rather than climbing animation. Ground-floor exact geometry is an interpretation of owner notes.

Validation: Godot rendered ground-floor passage/closed doors/stair round-trip checks passed, as did corridor/room regression checks and music continuity. Phone and owner visual review remain. No commit.


## Comparing corridor treatments — 2026-11-18

Press V or touch R2 while in the corridor to switch between original detailed art and mild pixelation. The effect defaults on, remembers the choice during the run, and never changes proportions, doors, stairs, collision or lighting placement. To make original the default for new runs, select CorridorArt and uncheck Lightly Pixelated in the inspector. The same original moretti_corridor_v2.png is used in both modes. Comparison captures: docs/corridor_compare_original.png and docs/corridor_compare_pixelated.png.

Klein now wears sleepwear in the corridor at default size. The main theme continues across home/corridor transitions. Washroom/stairs remain unavailable.


## Corridor proportions revision — 2026-11-18

Corridor visual revision 2: smaller plain straight-topped plank doors, approximately 28 world units tall beside the 24-unit sprite; dull fittings and small lamps; decorative gear box removed; restrained wear and floor repairs. Narrow stairs are now a straight-sided overhead descent. Stair collision is [277,113,48,47], with the walking lane and closed washroom retained. Current art: assets/maps/moretti_corridor_v2.png; original retained. Built-in imagegen used two edit passes; exact prompts are saved in docs/moretti_corridor_revision_prompts.txt. Godot import, rendered passage/stair checks and actual room round trip passed. Preview capture was corrected to stand outside the active home trigger. Android and owner visual review remain.


## Test

Open scenes/maps/klein_home.tscn and press F6. Step onto the left mat to enter the corridor. Walk left toward the washroom; use the burgundy mat under the rightmost door to return home. You can also run scenes/maps/moretti_corridor.tscn directly with F6. F5 still runs the test town.

## Layout

480x160 world, straight horizontal walking lane with scrolling camera. From right to left: Moretti entrance, three closed tenant doors, closed washroom door and one exterior window near the far end. Wooden stairs descend from a recess along the lower edge. Worn planks/plaster, amber gas lamps and crimson window light match the bedroom.

The washroom is a door only: no interior, entry trigger or interaction. Tenant doors and stairs are also blocked for now. Melissa’s room is deferred. Horizontal orientation, three tenant doors, stair position and dimensions are design choices, not novel facts. The user supplied the straight corridor, tenant apartments, washroom/window and staircase leading to landlord Mr Franky’s ground floor.

## Files

- assets/maps/moretti_corridor.png: 2172x724 background displayed at 480x160. Built-in imagegen used klein_room_v4.png as a style reference. Exact prompt: docs/moretti_corridor_art_prompt.txt.
- scenes/maps/moretti_corridor.tscn: normal-size player, background and horizontal camera.
- data/maps/moretti_corridor.json: solid walls/stairs, safe arrivals and home return trigger. Upper wall including washroom door is solid.
- scripts/inspectable_room.gd: added named arrival points, optional camera following, arrow rotation and a departure guard. SceneChanger.next_spawn is consumed on arrival.
- Home left mat leads to corridor FromHome at (430,116); corridor mat returns to home FromCorridor at (40,98.05). Arrival positions are outside triggers. The bedroom-only sprite scale stays 1.08; corridor uses 1.0.
- tools/check_corridor.gd: verifies continuous walking lane, blocked washroom, normal player scale, camera limits and safe spawn. -- --round-trip checks actual trigger-driven transitions both ways; -- --capture saves entry/stair/washroom previews.

## Validation and limitations

Godot 4.7.2 import, rendered corridor checks, actual round trip, and existing room checks passed. Reviewed screenshots. Android feel and owner visual approval remain. Doors, lighting and stairs are baked into one background: door animation, stair traversal, sounds and NPCs are later work. No commit pending owner acceptance.
