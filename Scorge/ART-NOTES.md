Scorge • Art direction 0.2

Original sprite atlas generated with the built-in ImageGen tool. Saved as art/wardens.png with alpha, 1536 × 1024, organized in six 512 × 512 source frames for the prototype. The previous artwork remains in art/stonehaven.png. Each source frame renders at a much smaller size in the world.

Final atlas prompt

Use case: stylized-concept. Production asset for an original dark fantasy dungeon RPG. Transparent PNG sprite atlas, landscape 3:2. Strict grid of exactly SIX separate full-body pixel art sprites in 3 evenly spaced columns x 2 evenly spaced rows. Each sprite occupies its own square, centered at x=16.67%, 50%, 83.33% and y=25%,75%, consistent equal cell size, generous transparent gutters. NO grid lines or names, no lettering, no floor or cast shadow or background effects. All face diagonally toward viewer's RIGHT, three quarter front standing, camera slightly above. Stunning handcrafted clean 16-bit pixel art, big readable chibi proportions, sharp chunky dark ink contours, jewel-like highlights, controlled palette, clearly grouped pixels readable at 64px. Top row left: heroic human wanderer with billowing scarlet hooded cape, black face shadow with tiny luminous eyes, silver pauldrons, leather boots, teal crystal brooch and gleaming steel longsword held at side pointing diagonally up right. Top middle: hulking violet geode rock golem with glowing lavender quartz spines, two huge boulder fists. Top right: fierce golden ochre armored scorpion with 2 pincers and high curved red stinger. Bottom left: icy pale cyan frost wolf on four legs with crystalline mane and blue eyes. Bottom middle: mossy living tree brute with branching antlers, twisted roots and golden eyes. Bottom right: sinister skeleton knight with tattered indigo cloak, bone white skull, green eyes and old bronze sword. Keep all silhouettes contained within separate squares with clear gaps.

## 0.3 • Built-in ImageGen

art/heroes.png

Use case: stylized-concept. Original game sprite atlas on genuinely transparent alpha background. Square 3 by 3 grid of exactly nine sprites. Each row depicts a different playable hero, 3 views of identical hero in the row. Column 1 all face camera front view, column 2 all face RIGHT in side profile, column 3 all face AWAY back view, show backs of capes and back of head. First row crimson hooded warrior, shadow face glowing amber eyes, silver pauldrons, golden trim, billowing scarlet cape, small silver longsword. Second row forest green hooded elven ranger, leather, green cape, short bow and quiver, golden hair. Third row royal violet hooded wizard, shadow face glowing eyes, gold embroidery, violet mantle, staff with cyan orb. Same scale, clear gutters. Impeccable production quality detailed hand-drawn 16 bit pixel art, chibi proportions, chunky clusters of pixels, black contour, jewel like highlights, expressive but dark medieval fantasy. Center every sprite precisely in its separate equal square cell. Full body visible with 10 percent margin. NO cell borders, shadows, effects outside silhouettes, letters, ground, labels, decoration or backdrop.

art/guardians.png

Use case: stylized-concept. Original game sprite atlas on genuinely transparent alpha background. Landscape 3:2 aspect ratio, exactly SIX boss monster sprites in a grid of 3 columns, 2 rows. Each is a unique monstrous dark fantasy guardian with striking silhouette, facing right in standing 3/4 perspective. Top left: giant obsidian lava titan with purple crystal shoulders and molten orange core. Top middle: Egyptian desert jackal king in ornate turquoise and golden pharaoh armor with sickle. Top right: arctic bear giant in jagged ice armor with blue runes. Bottom left: massive ancient moss forest stag with golden antlers covered in pink blossoms. Bottom middle: death king with tattered purple cape, giant bone crown and spectral jade sword. Bottom right: terrifying horned infernal red armored demonic hunter with a smoking battle axe. Impeccable production quality detailed hand-drawn 16 bit pixel art, chibi proportions, chunky clusters of pixels, black contour, jewel like highlights, expressive but dark medieval fantasy. Center every sprite precisely in its separate equal square cell. Full body visible with 10 percent margin. NO cell borders, shadows, effects outside silhouettes, letters, ground, labels, decoration or backdrop.

## 0.4 • Stonehaven and the wilds

Generated with the built-in ImageGen tool. Original prompts are listed below.

art/props.png

Original production game assets for Scorge. A perfectly square transparent PNG sprite atlas, EXACTLY THREE ROWS AND THREE COLUMNS, nine separated assets. Strict equal square cells like a tic tac toe grid. Center each object in its own cell with 10% transparent margin at all sides. Never touch edges, no framing or text, no platforms, no ground shadow. Detailed hand-pixelled dark medieval fantasy RPG art, rich warm highlights, deep blue inked shadows, black contour, chunky crisp pixel clusters, painterly detail. 3/4 slightly overhead view. Environment props. First row: dense outcrop of jagged black basalt rocks covered in luminous purple amethyst crystals and cyan mushrooms; a ruined sandstone archway with turquoise hieroglyphs flanked by desert grasses; frosted fir trees among icy boulders and cyan icicles. Second row: huge ancient green leafy oak with red mushrooms and twisted mossy roots; gothic stone tomb with skull and broken arch and ivy and ghostly green candles; a tall weathered wooden mine scaffold braced with beams, hanging orange lantern, pickaxe, and ore cart. Third row: a messy pile of wooden barrels and crates and bottles; a red traveler's tent with bedroll and campfire; large mossy stone statue of hooded angel clutching a glowing turquoise crystal.

art/houses.png

Original production game assets for Scorge. A perfectly square transparent PNG sprite atlas, EXACTLY THREE ROWS AND THREE COLUMNS, nine separated assets. Strict equal square cells like a tic tac toe grid. Center each object in its own cell with 10% transparent margin at all sides. Never touch edges, no framing or text, no platforms, no ground shadow. Detailed hand-pixelled dark medieval fantasy RPG art, rich warm highlights, deep blue inked shadows, black contour, chunky crisp pixel clusters, painterly detail. 3/4 slightly overhead view. A medieval town building set. Each building is a separate complete small cottage with visible orange lit windows, peaked roofs and detailed doorways facing viewer, wood framing and stone. First row: a blacksmith workshop with hot forge and chimney, an ornate town hall with a central clocktower and blue flags, a small thatched barn with hay. Second row: a green striped bustling merchant market stall with fruit; a bank with gold dome and blue roof; tall ancient purple roof magical library. Third row: cozy tavern with red roof and hanging beer mug sign; small warehouse stacked high with crates; huge stand-alone stone portal archway swirling with luminous purple magic and floating crystals.

art/creatures.png

Original production game assets for Scorge. A perfectly square transparent PNG sprite atlas, EXACTLY THREE ROWS AND THREE COLUMNS, nine separated assets. Strict equal square cells like a tic tac toe grid. Center each object in its own cell with 10% transparent margin at all sides. Never touch edges, no framing or text, no platforms, no ground shadow. Detailed hand-pixelled dark medieval fantasy RPG art, rich warm highlights, deep blue inked shadows, black contour, chunky crisp pixel clusters, painterly detail. 3/4 slightly overhead view. Monster designs. Each sprite a single cute but fierce creature, facing RIGHT in 3/4 view, ready to fight. First row: a purple winged cave bat with wide wings and ruby eyes; sandstone hooded serpent spitting poison; white arctic owl with blue crystal feather wings. Second row: an angry red mushroom creature with arms and glowing green spores; a floating hooded dark purple ghost with green spectral fire and skull face; a squat bronze spiked beetle monster. Third row: green goblin archer with bow, purple robed faceless floating warlock with fireball, scarlet horned armoured boar charging.

## 0.5 • Articulated figures

scripts/figure.gd constructs the base bodies, faces, hair, cloth, joint animation and occupational details. scripts/gear.gd builds 13 equippable models from vertex-colored geometry. scripts/wardrobe.gd renders the same models into the UI. The original hero sheet remains for legacy sprite uses. No external 3D model import or add-on is required.

## 0.6

Original procedural voxel meshes in scripts/beast.gd and scripts/house.gd use the shared SurfaceTool builder. The model seed controls local geometry and colors independently of the floor RNG. Positive Z is forward. Each limb is built in local model coordinates. Add mutation meshes at the torso and keep the base seed stable. The three paths use stage 0 for the base and 1 through 4 for visible development. Run tests/specimens.gd with a graphical display for two field guide sheets in user://.

## 0.9

The Form builder adds faceted lofts, ovals and tapered links. Portrait owns the face and hair modules. Figure assembles clothing, hands, armor, proportions and a two-link leg solve. BodyPlan builds the six new species. It calculates foot targets from distance traveled and poses the joints independently from the upper body. Beast keeps persistent seed, mutation and injury layers. Aftermath owns temporary visual effects only.

## Ashgate • 0.20

Use Ashgate as the baseline for new assets. Keep readable, faceted silhouettes, worn steel edges, deep cloth colors and pale bone plates. Use the shared gear material for moving pieces and its masonry variant for static architecture. Grain stays in local coordinates. Keep warning colors and interaction markers separate from surface wear. Menus use the same models as the world. Historical sprite sheets remain in the source archive.

The base humanoid proportions, sword pose and plated spider come from the approved playable study. Face, headwear and helmet meshes inherit the head joint transform. Fit the boots to the contact plane and check weapons in motion. Use the rig's appearance seed for creature variation. Keep visual changes independent of combat radii and world generation.

Check the model in Stonehaven and at zooms 5, 13 and 22 in a dungeon. F4 cycles automatic, daylight and candlelight. Check the Pack, save selection and conversation portraits before publishing.

0.21 • The gate at dusk

Original AI-assisted title illustration in art/ashgate.webp. Moonlit fortress, fire and a lone knight. The logo and crest are separate layers in opening.gd. The title illustration is also used behind the character menus. Gameplay models remain unchanged.

0.22 • Worn armor, accessory meshes and monster anatomy are built in GDScript. New creature details use existing head and torso surfaces and keep the saved appearance seed.

0.23 • Speaker portraits

AI-assisted original dark fantasy pixel artwork. The voices, travelers and bestiary texture sheets are separate from the modular 3D models. Cell order and speaker assignments live in scripts/speaker.gd. Keep nearest-neighbor sampling on dialogue portraits.
