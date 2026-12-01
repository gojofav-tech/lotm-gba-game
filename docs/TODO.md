Review the redrawn Iron Cross worker, market woman's walking cycle and Daffodil resident on an Android screen at normal zoom. Compare against Municipal Square.

2026-11-29 — Review the pixel-art comparison on Android with R2, particularly the moonlight in Klein’s room, the Daffodil walker and the Blackthorn cast.

2026-11-28 — On Android, verify the faded street transfers with the touch joystick, including a held exit and a deliberate return trip. Add future areas when the owner identifies their story beat.

2026-11-21 — The revised Tingen cast and formal Klein are ready for Android visual review. Use the approved Golden Indus sprite style for new characters during the remaining map pass.

2026-11-21 — Tingen map pass. Parts 1–5 are playable. Part 6 is the Moretti family home at No. 2 Daffodil Street, pending the owner's brief. Update the city-map landmarks as new Tingen scenes are added. Review the illustrated atlas, Y shortcut, Blackthorn proportions and dock lighting on Android.

2026-11-21 — West Borough exterior maps are available. Story hooks include the circus fortune-teller, No. 2 Daffodil Street, the doll in the pawnshop window, and the poorhouse gate.

2026-11-20 — Begin the story pass with the owner's opening sequence and exact trigger conditions. Use the owner's forthcoming Tingen reference for the local map. Add interiors, Golden Indus and the docks when the story reaches them. Android traversal and visual checks remain pending.

2026-11-19 — Review North Borough exterior scale and connections on Android. Next district plans cover Golden Indus Borough, the East Borough campuses and riverfront, and the industrial docks. Named interiors, story-edition newspaper triggers and Spirit Vision effects follow their own gameplay work.

2026-11-19 — Review the idle animation and carriage behavior on Android. Larger Tingen remains next.

2026-11-19 — Test the wardrobe Y hold and simultaneous joystick/X sprint on an Android device. Larger Tingen remains the next map task.

2026-11-19 — Desktop movement and street review updated. Check touch controls and visual performance on Android during the next device pass. Larger Tingen still comes next.

2026-11-19 — Review Iron Cross Street v3 on Android. The bakery and carriage stop can be examined. Connect boarding and destinations during the larger Tingen map work. Then return to the planned sound, animation, dialogue and story triggers.

Next work order (2026-11-18): [x] Washroom-only +10% Klein scale, solid street actors and pixel finish. [ ] Owner review/Android check. [ ] A few more map sections from owner briefs. [ ] Then sound effects, movement/story animation, main dialogue and events with owner-specified triggering conditions. Do not invent event timing.

Washroom v3 review (2026-11-18): [ ] Review simpler working-class washroom, box toilet and local gas-lamp/crimson lighting on desktop and Android. v2 is superseded. Street unchanged.

Current review (2026-11-18): [x] Antique washroom v2 and playable Iron Cross Street first block. [x] Apartment/street and washroom/corridor connections, collision and camera checks. [ ] Owner review of art/proportions and Android performance. [ ] Later: tap splash/echo, footsteps/carriage audio, horse gait and richer NPC animation, vendor conversations/trading, time-of-day and opening-story sequencing. [ ] Expand street only after current block approval. Commit after design approval.

Washroom review (2026-11-18): [x] First playable washroom and corridor connection. [ ] Owner/Android review of proportions, moonlight, mirror and partition. [ ] Later: tap animation, loud splashing/echo audio and scripted right-temple wound reveal. [ ] Next map: Iron Cross Street from owner notes.

Current review (2026-11-18): [ ] Review mild object pixelation, protected desk/chair, ground-floor lamp falloff and upstairs fade in game/on Android. [ ] Next: washroom interior and Iron Cross Street, using owner notes. Preserve approved corridor. Commit only after owner approves completed design.

# TODO

## Current character/audio/art review — 2026-11-18

- [x] Preserve Zhou for later opening; install sleepwear Klein in home/corridor and prepare formal outfit without cane/pendant.
- [x] Add looping main theme across map transitions.
- [x] Add reversible mild corridor pixelation (V / touch R2).
- [ ] Owner/Android review of both Klein outfits, walking consistency, music loudness and corridor comparison.
- [ ] Owner to describe full modern-Zhou opening before choreography or scene construction.
- [ ] Gray fog visuals/music and sound effects remain later work.


## Corridor implementation — 2026-11-18

- [x] Build the communal corridor and closed washroom door; connect home left mat and safe return.
- [ ] Review corridor proportions, walking feel and scrolling on Android.
- [ ] Later: ground floor/stair destination. Washroom and tenant interiors remain unavailable; Melissa’s room is deferred.


## Latest adjustment — 2026-11-18

- [ ] Review restored spacious room (228x152), room-only 8% player enlargement, and 70% object-panel opacity on Android. Earlier packed v5 layout is rejected.

Earlier entries below record previous iterations.

## Done
- [x] Phase 0: project, Git, folders, docs, display settings
- [x] Phase 1: player scene, movement, collision, following camera, test map
- [x] Phase 2 (mostly): tilemap town with collision, house interior, door transitions (SceneChanger autoload, door.gd, map.gd)
- [x] Android test pipeline: export templates, SDK, USB install, game runs on a real phone
- [x] Touch UI v1: joystick + A/B/X/Y + L1/L2/R1/R2 in black side bars, crisp at full resolution

## Now
- [x] Separate Klein home room with collision, fixed camera and six examine targets; bed/chair/door descriptions removed.
- [x] Interior door artwork replaced by exit mats and proximity-only outward arrows; no room object A labels.
- [x] Smaller furniture with unchanged player size; mat triggers ready but inactive until adjoining maps exist.
- [x] Room art revision: restore detailed rendering, move furniture, close doors and refine lighting (2026-11-18).
- [ ] Later story phase: seated Klein animation; current furniture is baked art. Interior exits use mats, not opening-door sprites.
- [ ] Owner review: room layout, furniture scale and crimson lighting; Android playtest.
- [ ] After approval: adjoining home spaces, initial street, then Benson and Melissa designs. Connect doors only when destinations exist.
- [x] Install compact 16x24 player sprite draft and update art setup (2026-11-17).
- [ ] Review new sprite walking in four directions, readability under town tint, and appearance on Android before accepting the art.
- [ ] 2e: camera limits so the view stops at the map edge (new map.gd)
- [ ] Commit: "Full-resolution touch UI and camera limits"
- [ ] Decide final screen look: black side bars (current) vs full widescreen

## Next (Phase 3: NPCs and dialogue)
- [ ] Review compact room revision 5 walking feel and smaller serif dialogue panels on Android; verify device font fallback or bundle an open serif font when downloading is available.
- [ ] Dialogue box (text, tap to continue, portraits later)
- [ ] Interaction with A button; NPC scene
- [ ] Cutscene lock (player cannot move during dialogue)
- [ ] Klein's awakening scene (first story scene) with placeholder art

## Controls backlog (decided by the owner, not scheduled)
- [ ] Default movement = 4-button D-pad; joystick as the alternative, with a toggle button at mid-bottom
- [ ] Shoulder buttons L1/L2/R1/R2 redesigned as transparent arcs instead of rectangles
- [ ] Select / Start / Back buttons at mid-bottom, like a classic controller layout
- [ ] Button meanings assigned after the combat decision (A interact, B dodge, X/Y abilities, L1/R1 guard and Spirit Vision are tentative)
- [ ] L2/R2 as modifiers (hold to change what A/B/X/Y do)

## Later (roadmap)
- [ ] Phase 4: quests
- [ ] Phase 5: inventory, abilities, enemies, combat and combos
- [ ] Phase 6: save/load
- [ ] Phase 7: art and audio (walking animations, real sprites, bedroom furniture tiles)
- [ ] Phase 8: Android polish (settings screen, export for release)
- [ ] Phase 9: testing, IP/release decisions, Google Play

## Idea backlog (not scheduled)
- [ ] Overhead layer (walk behind roofs and treetops); needs split tile art
- [ ] Lock movement to four directions (classic feel)
- [ ] Combat style decision (leaning: prepare and outwit)
- [ ] Corruption meter, digestion meter, acting counter
- [ ] Sealed artifacts and Beyonder items as data entries
- [ ] Tarot Club (gray fog) hub: trade, commissions, information
- [ ] Volume 1 beat list built from the owner's reading notes
- [ ] Vertical slice: choose the first mini-chapter

## Next area design

- [ ] Design the narrow straight communal corridor outside the left exit: closed tenant doors, washroom near the single far-end exterior window, wooden stairs down to Mr Franky’s ground floor.
- [ ] Build and test destination scenes before enabling exits. Melissa’s room at the right exit is deferred.

- [ ] Review corridor v2: smaller plain doors, overhead descending stairs and modest worn rental-house appearance.

- [ ] Review clearer 32x48 sleepwear frames at unchanged game size on Android.

- [x] Dark corridor, door numbers, stair rails, room piping and second pillow; connected ground floor.
- [ ] Review darkness, mirror cracks, ground-floor scale and stair approach on Android.
- [ ] Street scene and front-door transition remain deferred.

- [ ] Review restored room edge darkness and straight ground-floor stairs/mild pixelation on Android.
- [ ] Review the Iron Cross graybox at gameplay zoom. From the doorstep, try finding the bakery by its loaf sign and following the same pavement into Circus Square. Decide on the bend and pavement width before painting the block.
- [ ] On Android, press Y near Smyrin Bakery, tap the landmark icons and switch between Original and City atlas. Check the teal marker against the engraved roads and the borough names at phone size.
