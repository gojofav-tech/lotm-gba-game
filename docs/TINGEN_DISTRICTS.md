# Tingen district plan

This is the game's route through the landmarks in the owner's brief. The district names refer to parts of Tingen. Walking east through North Borough can take the player into East Borough.

Travel uses one street or interior at a time. From Iron Cross, the west exit leads to Circus Square. At the stop near Smyrin Bakery, press A on touch or J on the keyboard to take the carriage to Red Moonlight Street. The return stop takes Klein back to Iron Cross.

## Verify street transitions in Godot

Leave through the Moretti front door and walk west along Iron Cross. Cross the threshold into Circus Square while holding the joystick left. Klein should arrive once and stay at the arrival point until the joystick is released. Release it, then walk right through the return threshold. Both trips use the existing fade.

The automatic check also verifies that approaching Circus Square leaves its scene unloaded and that leaving Iron Cross releases its old scene and background. Run it from the project folder.

```powershell
& 'C:\Godot\Godot.exe.exe' --headless --path . --fixed-fps 60 --script res://tools/play_tingen_world.gd
```

## In-game Tingen map

Press M, Q or Y on the keyboard, or tap L1 or Y, to open the city map. Y still handles the outfit hold when Klein can use the wardrobe. The game pauses while the map is open. Select a borough label or use the left and right keys to browse the illustrated landmarks. Tap an icon to see its name on the survey. The map opens to Klein's current district and highlights the nearby landmark when it can match the scene or an inspection point.

The atlas covers West, North, Golden Indus, East and South, with the Khoy and Tussock marked. The layout reflects this game's Tingen. Keep `data/maps/tingen_city_map.json` current in the same change as any new Tingen area. Add or update that area's borough, local entrance or inspection coordinates in `anchor.block` and `anchor.point`, icon name and matching scene name. For a secondary landmark sharing the same exterior, add its inspection ID as `examine_id`. Blackthorn's interiors share the No. 36 pin, including the hidden stair.

## West Borough

- **Circus Square** is the first crossroads west of Iron Cross. The striped big top and its wagons face an open plaza. The fortune-teller waits by her card table, a silent clown offers a flyer, and an omnibus pauses beside the bench and carriage sign.
- **Daffodil Street** branches north from Circus Square. No. 2 has a green door with a brass plaque, lit curtains, and a balcony. The lane has tended gardens, a milk cart and a resident on an evening walk.
- **Lower Street** lies west of Circus Square. Two dead-end alleys branch off the muddy road. A pawnshop, a patched second-hand stall and a rusty pump sit along the north side. A stray noses along the verge.
- **West District Poorhouse** is the end of the west road. The front gate is chained. Residents gather beside smoking fire barrels, and low haze drifts across a yard with one working gas lamp.

## North Borough — playable exterior block

Reach Red Moonlight Street by carriage from Iron Cross or through the north passage from Municipal Square.

- Red Moonlight Street. Saint Selena Cathedral faces a stone plaza with iron flower beds. A quiet bishop stands by the courtyard arch. A silent mime has a playbill for Klein. After the encounter, the mime slips away when completely out of view.
- Zouteland Street. No. 36 Blackthorn Security Company takes the middle frontage, with Old Verne's Restaurant west and Wilkell Hat & Cloak Shop east. The east exit leads to Howes Street, and the west exit leads to Red Moonlight Street. Walk north into the gap beside Wilkell to reach the cathedral's back passage.
- Cathedral back passage. A narrow lane links the gap by Blackthorn to the courtyard arch east of Saint Selena. Look for stained-glass reflections, a single flickering gas lamp, a carved crescent and stars, Wilkell's hatboxes and Blackthorn's barred service door.
- Howes Street. Trees, railings and quieter villas. No. 13 has a wooden exterior staircase, a star chart and a crystal-ball sign. A constable patrols the cordon outside Welch's residence, and Hanass Vincent's residence anchors the far end. The notice board is readable. Return west to Zouteland.

## Blackthorn Security Company interior

At No. 36 Zouteland Street, press A on touch or J on keyboard at the front door. Rozanne works behind the reception counter. The passage below the wooden partition leads to the staff office, with Leonard, Frye and Royale beside the desks.

The three back-wall doors lead to Dunn Smith's private office, Old Neil's alchemy and armory room, and the lower stone stair. Examine the ledger on the left side of Dunn's desk to take the spare stair key. The iron-banded door then opens onto the cold landing. Two silent Nighthawks flank the sealed Chanis Gate.

The four interiors use a more compact environment and a 5% local increase in character height. This brings desks, cabinets and doors closer to the cast's proportions.

Use the bottom mats to leave the workrooms or the building. Walk back down the steps on screen to return from Chanis Gate to the office.

## Golden Indus Borough — Municipal Square

Municipal Square connects west to Daffodil Street, north to Red Moonlight Street, east to East Riverfront and south to the library and commercial block.

The civic clocktower faces the tiered fountain and bronze statue of Sir Deweyville. Ornamental gaslamps, trimmed hedges and arched shopfronts frame the square. Merchants and well-dressed residents stroll on either side of the fountain. A private carriage waits near the northern curb.

The newspaper boy stands southwest of the fountain and calls out headlines as Klein passes. Press A on touch or J on the keyboard to read the current edition, covering Backlund smog, the East Balam War and the reopening of Tingen’s civic fountain.

## Golden Indus Borough — Library and Commercial Street

The commercial block lies south of Municipal Square. The lane between Deweyville Library and Harrods joins the avenues back to the square.

- **Deweyville Library** has a limestone colonnade, a green dome, oak double doors and broad steps. The entrance notice lists street plans, council records and the newspaper archive among the Tingen Collection holdings.
- **Harrods** displays coats, hats and jewelry in glass windows below a striped awning.
- **Backlund Bank, Tingen Branch** anchors the west end with wrought-iron doors and barred lower windows.
- **Tingen Police Headquarters** anchors the east end. Blue lamps flank the public entrance and two uniformed constables keep watch.

All four entrances support inspection. Library research and shop services inside the buildings belong to a later interior or story pass. Residents in both Golden Indus maps share the revised walking and idle artwork based on Klein's proportions.

## East Borough — playable university and riverfront block

Walk east from Howes Street to the East Riverfront. The university is east along the bridge road.

- East Riverfront. The stone bridge crosses the Khoy/Tussock meeting point. Walk the embankment, inspect the letter beside the west bench, and look out over the animated water current. The bridge and stone walls keep the path separate from the river.
- Khoy University. The gravel avenue leads east from the bridge to campus. The clock tower path and east History Department steps branch off the main walk. Azik stands quietly near the east arch, and a student reads by the far lawn.
- Vlad Street. The two entrances give Tingen University and Lawson Darkwade's Folk Herb Store distinct frontages. The apothecary's No. 18 sign, amber jars and dried herbs mark the endpoint.

The district is an exterior route for the first story draft. Building interiors and events can be added when their scenes enter the story. The riverfront, campus and Vlad Street connect through marked street exits.

## South Borough — Tussock River Docks and Warehouse District

Cross the bridge at East Riverfront and turn south onto the embankment on the east side. The downstream path reaches the docks through a warehouse lane. Follow that lane north for the return trip.

The cobbled quay runs past soot-dark warehouses, loading doors, crates and an iron crane. Two wooden piers extend over the water. A small coal steamer is tied to the west pier, and low cargo barges sit beside the east pier. The lane between the warehouse fronts reaches an overlook of the opposite bank. The crane, warehouse, vessels, and overlook each have inspection text.

Moving river fog crosses the wharf while dark water ripples along the stones and pier edges. Two chain lanterns swing over the working area and cast warm moving pools of light.

## South Borough — Dockside Underworld Alley

Follow the quay east to reach the alley. Its west exit leads back to the docks.

- Evil Dragon Bar has an iron-studded door, a faded painted dragon and a red lantern that flickers on the wet stone.
- Bravehearts Bar has frosted amber windows, stacked ale barrels and a notice board outside. The notices cover a boxing bout and a private bounty.
- The reinforced service door at the far end is marked for Kaspars Kalinin. Both pubs and the range door are exterior inspection points until their interiors are built.
- Hooded loiterers stand under the eaves and dockhands share the road. The narrow rear passage between the pubs ends in a locked gate.

## Story-dependent details

The Howes board starts with general notices. The Welch, Lanevus and Hood Eugen headlines belong to editions unlocked after the corresponding story triggers are specified. Use a small amount of period-style original text and leave space for it in the existing dialogue panel. Keep the mime as readable visual foreshadowing. Once Spirit Vision exists, use muted gray-blue ordinary auras and reserve distinctive stronger visual signatures for Dunn, Leonard, Daly and Azik. Apply those cues only when the player invokes Spirit Vision.
