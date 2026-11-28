2026-11-20 — The two narrow alleys are walkable up to the stacked crates. Crates by the north alley sort by their base and block sideways movement. The west edge ends at the current block. The movement check walks from the apartment to both alleys and back.

2026-11-19 — Press A on touch or J at the carriage sign near the bakery to travel to Red Moonlight Street. The west-side plaza stop returns here. Pedestrians and the two vendors have individual proportions closer to Klein.

2026-11-19 — The cat walks in front of the alley. The dog patrols the south pavement clear of the workers. Both pause at turns and breathe when still. The carriage waits up to 3.5 seconds on Klein before he steps toward a clear curb and lets it pass.

2026-11-19 — Use the apartment sill when entering. Crossing the mat sideways stays outside. Street props sort by their bases and barrels are solid. NPCs turn along their detours. Klein and the human residents are 2% smaller than the prior street build. Red highlights are confined to selected surfaces, with a cooler grey base.

2026-11-19 — Street v3. Smyrin Bakery and the carriage stop are at the east end. The carriage pauses there and continues, and boarding awaits a destination map. Approach signs and press A/J to examine them. StreetAtmosphere controls the soft lamp lights, drifting edge fog and night_blend. Set night_blend to 1 in its Inspector for the dark blue-purple preset. Bright spots are local to lamps, windows and damp surfaces. Six-frame pedestrians, a three-frame omnibus gait, an animated cat and gusting newspapers add movement.

Current behavior (2026-11-18): Residents, dog and carriage are solid. Actors use physics movement and stop for Klein; moving pedestrians reverse at other obstacles. Sprite pixel density matches Klein. Earlier non-blocking design notes below are superseded.

# Iron Cross Street — first block

Open scenes/maps/iron_cross_street.tscn and run F6, or use the ground-floor front door. Burgundy mat marks the apartment return door. Walk the road in both directions; examine tea and bread carts with A/J. Other doors remain background art.

The current map is a 480x240 world with cool morning fog and local amber gas lights. Generated art includes buildings, fixed props and lighting; residents and the carriage are separate moving sprites. Gas glow and fog are currently baked art, not dynamic weather or flicker.

Residents are ambient and non-blocking. Worker and basket carrier have two walk poses; dog and horse/carriage have movement but no gait frames yet. No trade, quests or NPC conversations. Current Klein sleepwear is retained for map review; story-driven outfit and morning transitions are deferred.

Source images are versioned. Exact built-in imagegen prompts are in washroom_street_art_prompts.json. Runtime screenshots: street_entry_preview.png, street_vendors_preview.png, street_alley_preview.png, street_overview_preview.png.

Validation: tools/check_street.gd checks road clearance, cart inspection/collision, camera bounds, carriage movement and apartment round trip. Tested on Windows; Android review pending.
