# CHARACTERS

## Player — Zhou Mingrui / Klein (placeholder design)

**Role:** the playable protagonist. File names are generic (`player_sheet.png`) so the character can be swapped later.

**Silhouette:** chibi proportions (big head, small body), 16x24 px, slightly taller than a 16x16 tile. Messy dark hair with one upright tuft (ahoge) at the top.

**Identifying details (from the reference art):**
1. Dark brown messy hair with a swept fringe and an upright tuft.
2. Thin silver round glasses, drawn as a 3x3 lens with an amber eye in the middle.
3. Orange plaid flannel jacket over a white shirt.
4. ID badge on a blue lanyard.
5. Grey backpack (visible straps in front, full pack from behind and the side).
6. Dark trousers and black shoes.

**Palette:** hair #34261c / #584434, skin #f4d4b6 / #d6a480, glasses #c6cbd4, eyes #a66224, jacket #ce7026 / #84421a / #f0aa54, shirt #f0f0f4, badge #deeaf6, lanyard #3e70b2, pack #8c8c86 / #605f5c, trousers #2e2e40, shoes #181818, outline #1b1410.

**Sheet layout (`assets/sprites/player_sheet.png`, 48x96):** 3 columns by 4 rows of 16x24 frames. Rows: down, left, right, up. Columns: idle, walk 1, walk 2. Right-facing frames are mirrored left-facing frames.

**Godot setup:** Sprite2D with H Frames = 3, V Frames = 4, scale 1, position (0, -6) so the feet line up with the bottom of the 12x12 collision shape. Frame index = row * 3 + column.

**Status:** programmatic placeholder pixel art, to be redrawn by hand in Phase 7. The reference image is not shipped in the game.
