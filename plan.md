# SCORGE — Master Game Design & Development Plan

**Revision 0.25 · December 21, 2026 · Creative director Aydin**

Scorge is a playable single-player Godot project. The build notes below describe the current implementation. Sections A–L preserve the broader design, including future goals. Open decisions remain open. When an older design description conflicts with the current build, this revision takes precedence.

## Current build • 0.25

Import `Scorge/project.godot` in Godot 4.8 and press F5. Check the version on the character screen. The browser build is an earlier prototype. The GitHub repository is named `pokeninja2828/scourge`. The in-game name remains **Scorge**.

### Rival memories and binding • 0.25

Press T to lock a target. With a lock, 5 always checks that creature, even when another is closer. Release the lock with T to return to nearest-target binding. Review the odds, ring supply and party space before committing. Cancel for free.

Field dialogue waits for the previous speaker and floor alerts. Open a rival’s details to see their latest words and where they spoke. Former rivals carry the memory into your party. Existing saves gain this detail on the next encounter.

### Voices of Stonehaven • 0.24

Town workers, camp staff, Corin and rescued travelers rotate their greetings. Some lines reflect your bank balance, farm, quarry or region. Dialogue order saves with each character at normal checkpoints. Rivals recall how you parted and can comment on stolen gear. Portraits remain as in 0.23.

### Faces of Stonehaven • 0.23

- Speakers now have grim 2D pixel portraits in dark brass frames. Humans have rounder cheeks, elves have softly tapered jaws and orcs keep their heavy brows and broad chins. Corin keeps his orange feather throughout the opening conversation, practice floor and board. Nine Stonehaven workers, five camp staff and the voice in the violet ledger have their own art.
- Rescued travelers draw from nine portraits based on species and hair color. The face shown during a rescue stays with the resident in Stonehaven.
- Hunter taunts and victory lines use the speaker’s creature family. Each of the 25 families has its own portrait. Binding and reunion prompts use the same art. Individual mutations, injuries and stolen equipment remain visible on the live 3D model in Rivals.
- The 3D gameplay, character creation, Pack and combat stats are unchanged. This update keeps the same character files as 0.20 through 0.22.

### Relics of the Scorge • 0.22

- Open the Pack with I. Five accessory slots hold rings, rare accessories or up to two active companions. The three cosmetic slots on the right stay independent. Existing 0.20 and 0.21 saves use the same slots and files.
- Ordinary monster kills have a combined 1.5% chance of dropping a rare accessory. Each of the six has a 0.25% chance. These fixed effects work on the player, one copy per type. Store or sell spare copies. Ordinary rings still work with companions and the smith.
- Hermes Boots multiply walking and sprint speed by 1.5 in town and on expeditions. Golden sparks trail behind moving feet. Roll speed stays unchanged.
- Skeleton Head prevents and clears silence and cuts incoming spell damage by 30% after armor. Star Cloak increases passive mana recovery by 50%. Potion values stay unchanged.
- Briar Heart doubles natural health recovery. Gale Feather increases stamina recovery by 50%. Delver’s Seal halves mechanical trap damage after armor.
- All 25 creature families gain details on their moving heads and bodies. The helm has swept temple guards, the cuirass adds overlapping plates and forearm guards, and greaves include articulated thigh and foot protection. Hide armor still leaves the bonuses intact.

### The gate at dusk • 0.21

- Launch the project or run Stonehaven directly to see the knight at the ruined gate. The intro waits for the first rendered frame, plays the opening chord and fades into character selection. After the opening beat, click or press Space, Enter or Escape to skip.
- Click an occupied slot for Load or Delete. Dead hardcore characters offer their memorial instead of Load. Confirm permanent deletion on a second screen or cancel to keep the character. Versions 0.20 through 0.25 share saves. Deleting removes the selected world and its local backup in these builds. Older imports stay separate.
- Newly generated ordinary floors roll independently for a shrine (42%), abandoned camp (28%) and pact ledger (34%). Supply piles vary by room. Raised crystal platforms appear only at active camps and guardian arenas.
- Plates favor traveled passages. Fire jets and lances fire across routes from straight walls with two clear tiles ahead. Trap mounts stay at least seven tiles apart. Previously saved floors retain their original generation rules.

### Ashgate visual standard

- The approved Ashgate study now sets the proportions, materials and lighting for new models. Longer legs, a smaller head, articulated armor, a closed helm and a longer shortsword carry through character creation, town, the courier tour and expeditions. NPCs retain their individual clothing, hats and tools.
- All 25 creature families use the same lighting and surface treatment. The vault spider has layered shell plates, a forked horn and asymmetric damage. Its appearance seed determines whether it has a brass foreleg. Taming preserves its appearance.
- All five regions use 3D scenery along their borders, chipped stone surfaces and pools of light below braziers. The region menu, save selection and Pack render models directly. Stonehaven uses weathered masonry and warmer daylight.
- Automatic lighting uses daylight in town and candlelight on expeditions. F4 selects automatic lighting, daylight or candlelight. The preference persists locally. Scroll closer for an inspection view, down to camera size 5.
- On first launch, 0.25 copies 0.15–0.19 characters into separate empty slots. Existing 0.20 through 0.25 saves take priority. The old files are left in place. The [0.19 rollback branch](https://github.com/pokeninja2828/scourge/tree/rollback/0.19) opens the earlier saves. Progress made in either version stays with that version after migration.

### Corin’s delivery and the old practice hall

- New characters meet Corin, the feathered courier, in the square. Advance with E, Enter, Space or the dialogue buttons. Back revisits a stop. Esc postpones the lesson. On existing saves and after the introduction, press E by Corin or the announcement board south of the fountain.
- The tour visits every service, including buildings that still need repairs. The farm has a working windmill and a fenced pen for stored companions. Look for the open furnace and anvil, clock hall, striped produce counter, bank colonnade, archive book, tavern casks and depot hoist.
- Corin escorts you through a fixed practice floor. Heal with 1, throw smoke with 4, inspect equipment with I, then follow him east with D. Click to weaken Pip, press 5 to bind the creature and use E twice at the mint crystal to return. The practice kit, creature and floor stay separate from the expedition, including on hardcore.
- The first completion awards five domination rings per character. If the Pack is full, make space and speak with Corin to claim the parcel. Replaying the tutorial is free and gives no extra rings. Leaving early allows a fresh attempt.

### Expedition feedback and navigation

- A single 0.45-second pulse outlines a depleted bar or the resource that an action needs. Health warns on crossing 25% because zero triggers death. The fill always represents the current amount.
- Sprint pauses at exhaustion and resumes with 10 stamina. Space uses the current movement keys or aim when stationary. A buffered roll remembers its direction. Opening menus clears pending attacks and rolls.
- Press T to lock onto a visible enemy. Brackets scale with the camera. The target panel shows health and current binding odds when in reach. Status labels, charge bars and supply cooldown timers give combat feedback.
- Press M to pause and inspect the floor, exploration percentage and perk progress. A gold route to the stairs appears once no enemies remain. Stair prompts distinguish full clears, partial clears and unfinished floors. A fleeing hunter still costs perk credit even when the route is shown.
- The Pack filters gear, supplies, crystals and locked items. Hover or select a piece to compare attack, armor and resource caps with the equipped loadout. Comparisons include class and trait effects without changing the character.
- The 0.17 art direction, save directory and progression rules are retained.

### Dark fantasy art direction

The first dark fantasy build keeps the 0.16 rigs and layout. Weathered metal, worn leather and cool edge lighting carry through the character screen, pack and world. Warriors wear a riveted mantle, rangers carry a decorative quiver and mages wear a crystal clasp. The quiver adds no ammunition requirement.

Hunters carry bone trophies. Overlords bear a broken halo in their own colors. Narrower eyes, new fangs and darker coats keep creature markings, mutation paths and hit feedback visible. Stonehaven has slate paving, peaked windows, iron roof ornaments, house pennants and lanterns. The five regions have mineral fissures and new border details including rib bones, snow-laden branches, hanging moss and votive candles.

The changes are visual. The save directory, controls, combat rules and progression are unchanged.

### 3D models

The same character rigs now wear fitted helmets, moving shoulder plates, contoured greaves and layered clothing. The six weapons have individual profiles, including tapered blades, a curved bow, a forked staff and a sunburst totem. Stonehaven workers have shaped hats and the smith wears goggles.

Creature families use improved eyes, muzzles, wings, horns, claws, legs and tails. Shrine bases, abandoned camps, supply crates and traps have new details. Shared meshes use directional highlights, beveled edges and indexed geometry. The original 0.16 palette is preserved in the previous source snapshot.

### Opening sequence

Launch the game with F5. A gold Scorge wordmark and hovering crystal emerge from a dark background with an original five-note chime. The logo fades away, then the character slots and Stonehaven music fade in. The entire opening lasts 4.12 seconds. Click, tap, or press Space, Enter or Esc to skip. Returning to Characters within the same session goes straight to the slots. This build shares the 0.20 save directory and slot names.

### Stonehaven market square

- Eight timber and stone shopfronts surround a crystal fountain. Look for the clock above Town Hall, the mill at the farm and the swinging tavern sign. Restoring a building removes its boarded door and lights its windows.
- Six striped market counters use Mara’s existing merchant service. Approach from the front and press E. Before restoration they point to Town Hall. They share stock and prices. The nearest eligible interaction wins when a stall overlaps Vale’s reach.
- Orchard plots, hay bales, flower beds, a well, cobbled paths and a moat frame the avenue. The south bridge and castle are scenery. The existing world map and crystal rules still govern travel.
- A wider zoom range and F2 let players inspect town without the HUD. Shopkeepers remain at their posts. Only rescued people walk the streets. Storage is on the southeast street.
- The 0.15 build copies prior saves into empty slots, beginning with 0.14. No changes to combat, extraction or rivals.

### Blood Feuds

#### Rivals

- Hunters keep a personal account of meetings, retreats, escaped hunts, broken rings, kills and stolen weapons. The opponent who ends a run appears on the death screen. Former rivals retain their history if bound and later turned against you.
- Four fighting styles share a visual identity with their signature moves. Duelists circle, Sentinels brace, Reavers rush wounded targets and Stalkers flank. After four player hits the rival learns a response to the current class. Switch tactics, use a heavy strike against a sword guard, break pursuit behind cover or avoid the echo.
- Overlords alternate regional attacks with their old signature. Their colors appear on crowned standards. A nearby witness can seek vengeance later. Every fourth floor, two available hunters in that region can clash off screen. A hunter saved on a suspended floor cannot enter that duel.
- Unique equipment records its previous owner. A third encounter can raise the unique bonus to tier two. Overlords award tier three. Stolen gear remains separate from that reward.

#### Combat and movement

Weapon stances, breathing, cloth and banner motion, wounded postures, heavy knockback against ordinary enemies and brief critical hit pauses. The full-clear and partial-clear reward rules are unchanged.

#### Exploration

Read the scout’s orders with E near the entrance. Learn about the hunter and choose between tracking them or taking eight gold. Only one choice can be claimed per floor. Regional scenery includes crystal clusters, exposed ribs, snow-laden pines, broadleaf trees and grave markers. Small flocks scatter near landmarks. Rescued townspeople comment on the hunt.

#### Interface

Press R in Stonehaven for Rivals. Select View for a rotating portrait and encounter history. Track a hunter or guard to prioritize them on eligible new floors. The journal records sightings, kills, tames and highest level for 25 species. The last 32 settled hunts are available for review.

#### Performance and saves

The near scenery reuses meshes and skips visibility calculations while the camera is still. Esc offers reduced particles. New saves use scorge14- slots. Older worlds copy into empty slots only. Basic structural checks allow recovery from a backup when a saved slot is incomplete.

#### Remaining work

A full visual redesign, new room generation, additional quest chains, a full menu and skill tree rebuild, and performance measurements on the target laptop remain open. The rejected visual preview is excluded.

### Combat and visibility

| Input | Current behavior |
| --- | --- |
| Left mouse | Tap the Yew bow for 6 stamina. A full 0.60 s draw costs 16 stamina and 10 MP. Insufficient resources cancel the shot without a charge. |
| Space | Roll for 0.40 s through enemies with 0.31 s of immunity. Walls still block movement. A press during the first 50 ms of a standard attack queues the roll for the end of that window. |
| Shift | Sprint with a forward lean and higher knee lift. Windrunner adds 12% sprint speed per rank. |
| T | Lock a visible target near the aim direction. Press again or break line of sight to release. |
| Right mouse | Mercy Hit requires Binding and the Mercy Hit skill. The strike leaves at least 1 HP and clears burning. Other damage sources can still kill the target. |
| G | Wayfinder requires Pack and the Wayfinder skill. Warp to the stairs after a full clear. |
| H | Spend one Homeward Bone immediately to return to Stonehaven. The floor remains available to resume. |

- Base regeneration per second is 0.65 HP, 3.5 stamina and 0.55 MP while moving or 1.3 MP at rest. Spider body collision is narrower and weapon contact includes the leg span. Projectiles test the segment traveled each tick.
- Enemy bars, level numbers, blue companion diamonds, grip prompts and target rings use screen coordinates. Distant views add landmark symbols, trap warnings and projectile streaks. Fallen bodies fade locally and only draw within 4.5 units and line of sight.
- The default window is 1280 × 720 with 2× 3D multisampling. Validate readability, frame rate and input feel on the target laptop before choosing final graphics defaults.

### Encounters and floor progression

- Ordinary maps add seven outer chambers with seeded bends and cross-links. New ordinary floors have up to two pressure plates and four wall traps. Trap origins stay at least seven units apart. Monsters can trigger plates and take small periodic damage.
- New ordinary floors spawn 27 plus depth regular enemies, capped at 54. The starting room is empty at generation. Hunters start at least ten units from the stairs. One hunter or dispatched guard may appear per floor.
- Enemies wander until alerted, detect across longer sightlines, pursue while sight remains and can strike during retreat. Ordinary detection starts at 14 units. Rank varies by up to two levels around floor depth, with a 2.5% roll for another five to nine levels. Keep the existing health formula while testing the new damage and speed. Watch rare early-floor spikes.
- Casters can silence attacks for 1.6 seconds. Large enemies telegraph charges and flyers dive. Four Space taps break spider and serpent holds. Brave and Cunning hunters gain Last Stand below 30% HP and can still flee. Death Defiance rolls on 3.5% of ordinary creatures. A single fatal hit restores 25% HP once, including on an eligible tamed creature.
- In 0.13.1, the clear banner uses the same floor-wide rule as perk progress at the stairs. Every monster must be defeated or tamed. Emptying one room never triggers a banner on its own. If a hunter reaches the stairs, show PARTIAL CLEARED only once the last remaining monster is gone. Award one health potion and no perk progress for that floor.

### Party, loot, settlement and sound

- Five functional accessory slots support at most two active allies. Extra allies on imported saves move to the farm. Allies use grid routes around walls, adjust pace and show a blue diamond. Captured casters use elemental attacks at range and add a stun at training rank 3 or player level 8.
- Homeward Bones have a 0.6% independent kill roll and are lost on death. They are the sole live return exception to crystal extraction. Cursed weapons carry Razor edge (+3 attack) and Brittle (−5 maximum HP). Hover equipment to inspect its traits.
- Stonehaven has a fortified perimeter, northern keep, pennants, shop awnings, trade details and distinct resident appearances. Dialogue includes 2D pixel portraits. Monsters can enter camps. Staff flee toward the stairs while the camp is occupied, then return. Shrines, abandoned tents and breakable crates use 3D meshes.
- Each region alternates two arrangements on ordinary floors. Stonehaven and guardian encounters have separate themes. Each of 25 creature types has a second reaction sound. Rolling and taking damage use separate cues.
- All numerical settings above are current tuning choices. Revisit after playtesting. Outstanding checks include prolonged late-floor balance, crowded-camera overlap, pathfinding around narrow corners, hardware performance and accessibility.

## 0. Vision and scope

Scorge is an original, single-player-first, PC extraction action RPG roguelite set in a fractured medieval dark fantasy world. Explore endlessly generated dungeon floors, adapt a build to discovered equipment, develop persistent companions, survive evolving personal enemies, and rebuild Stonehaven. The main story is the history generated by each character's actions rather than a fixed campaign.

The game is intended to be a complete playable personal project, not a disposable demonstration. Publishing is optional and undecided. The creator retains creative authority while AI assists substantially with programming, design documentation, asset workflows, debugging and testing. Multiplayer is a future consideration, not an initial requirement.

### Core gameplay pillars

- Real-time tactical action combat, simple controls and equipment-dependent movesets.
- Exploration, dungeon crawling, extraction, high-risk/high-reward decisions and replayability.
- Build flexibility within class equipment compatibility; equipment and companion histories matter more than rarity colors.
- Meaningful death, permanent character and settlement investments, and life-based power accumulation.
- Five independent endless regions; persistent Hunting Bosses, Overlords, bodyguards, faction occupation and personal nemeses.
- Optional companion specialization through a real trade-off between personal buffs and active monsters.
- Original detailed pixel art in hybrid 2.5D environments; retro chiptune soundtrack.

Inspirations are references for broad design qualities only: classic handheld hybrid sprite/3D presentation, detailed customizable pixel sprites, extraction dungeon crawlers, creature management and persistent rival systems. Do not replicate another game's assets, characters, levels or proprietary interfaces.

### Core loop

1. Prepare in Stonehaven, choose a region, enter at its current floor.
2. Explore a generated floor, fight or avoid enemies, collect loot/resources/gold, manage companions and adapt equipment.
3. Find an exit to advance; fully clear enemies for temporary perk progress. Boss milestone every tenth floor.
4. Extract via a boss or active encampment crystal, or push further. Existing gear and perks follow a surviving character across regions; new loot and ordinary enemies follow regional depth.
5. Bank gold, stash equipment, upgrade skills, develop equipment and creatures, complete quests and restore the settlement.
6. On regular death, reset life-based progression and all regional depths, lose carried belongings, reclaim basic starter gear and restart while permanent investments and persistent enemies remain. Hardcore death ends the entire character world.

### Status and decision rules

- **Confirmed:** implement according to the requirements below.
- **Open / deferred:** not required until approved; do not silently add these features.
- **Balance / content:** exact numbers, curves, catalogs, art and dialogue to be designed and tested later. Example values in earlier chat mockups were not approved numerical rules.
- **Proposed technical work:** Section M and roadmap are recommendations awaiting approval.
- A–L have core design coverage; that is not equivalent to full content specification or development completion.

## A. Character creation and identity

### A.1 Character setup

- Three independent character save slots. Each has its own equipment, bank, farm, skills, settlement, regions, world history and persistent creatures. No cross-character sharing or account-wide gameplay progression.
- Player names the character and customizes a base sprite: skin tone/color, hair style/color, body presets, height and body shape. Gear and accessories layer onto this sprite later. Detailed 64×64 sprites and eight facing directions (Section L).
- Select humanoid species, starting class and Regular or Hardcore mode. Generated player voices are not needed initially.
- NPC professions (e.g. Merchant, Beast Tamer, Farmer) are NOT player classes. Randomly generated NPC appearances apply to wandering/rescued NPCs; core Stonehaven NPCs are consistent between saves.
- Starting equipment should be basic, appropriate to the selected class and flavored by species; a weapon and/or totem where appropriate. The Ranger receives a basic bow. Class progression may unlock alternative starting equipment of comparable power, not better starting gear.

### A.2 Species and class are separate

| Species | Starting tendency | Favored resource growth | Provisional passive idea |
|---|---|---|---|
| Human | Balanced HP, stamina and MP; potential stamina advantage | Stamina | Faster dodge |
| Orc | Higher HP, higher initial strength; lower dexterity suggested | Health | Faster attack speed |
| Elf | Higher MP and dexterity | Mana | Faster casting |

The later correction overrides any earlier Orc strength-growth rule: Orc Warrior combines enhanced health and class strength growth rather than doubling strength growth. Higher starting strength for Orcs remains an initial tendency, not a second growth bonus. XP requirements are identical between species. Exact starting stats, passive bonuses and body preset counts are balance/content decisions. Future species are possible.

| Initial class | Favored combat attribute growth | Equipment tendency |
|---|---|---|
| Warrior | Strength | Melee/heavy weapons; shield access |
| Ranger | Dexterity | Bows, other ranged types and light weapons |
| Mage | Intelligence | Magical implements and spellcasting |

Classes are freely selectable; the player can change class, with exact location/cost and effects on previously earned growth to be decided. Class equipment compatibility applies: every class can find all item types, but some items cannot be equipped by the wrong class. Species never restrict which class or skills may be chosen. Proficiency and class upgrades are in Section H. No Necromancer class in the initial roster.

Species-related loot weighting was approved as a bias toward suitable equipment, not an exclusive loot pool; its interaction with current class and floor-based loot is to be balanced.

## B. Combat and movement

### B.1 Controls

- Real-time action RPG with tactical positioning rather than complicated player-entered combos.
- WASD movement; aim independently with mouse. Assigned sprint and dodge keys; remappable keyboard/mouse controls.
- Continuous mouse-directed horizontal camera rotation, fixed overhead vertical angle, smooth player follow and adjustable zoom (Section L). Test the interaction of aiming, camera-relative movement and rotation for usability.
- Players can pass through friendly companions but cannot pass through enemies. Controller support is deferred.

### B.2 Attacks and defense

- Individual clicks perform basic attacks in a preset weapon-specific combo; holding the attack input performs a heavy attack. Mages use differentiated primary/secondary spells.
- Weapon types have distinct attack patterns and basic/heavy animations. Weapon changing occurs through inventory.
- Critical hits use a flat chance, improvable with rings and progression. Repeated hits or a heavy blow can interrupt and stagger the player or enemy; some attacks cannot be blocked and some enemies/attacks cannot be staggered.
- Blocking depends on equipment/class, with shields available to suitable classes. Parrying remains open. Class- and weapon-specific dual wielding is a possibility, not required.
- Armor grants flat damage reduction plus traits and specific resistances. Brief immunity frames after taking damage prevent overwhelming chained hits.
- Healing during combat is allowed using a six-slot hotbar and brief use animation; consumables have cooldowns. Friendly fire against companions is disabled.
- Powerful or unblockable enemy attacks telegraph with an orange glow. Enemies detect players through sightlines and pursue after detection. Walls occlude vision; enemies outside visibility are concealed.
- Destructible environmental objects are approved, but no longer provide ordinary gathering resources (J). Stealth is undecided.

### B.3 Resources and regeneration

| Resource | Rules |
|---|---|
| HP | Natural regeneration and healing items; zero means death. |
| Stamina | Regenerates over time; supports sprint/dodge. At zero, sprint and dodge unavailable and attacks slow until recovered to a sufficient level. |
| Mana (MP) | Regenerates more slowly; consumables restore it. At zero, wait for sufficient recovery; standing still for a while shows a meditation animation. |

Special abilities have individual cooldowns. Bows/crossbows do not require ammunition. Exact costs, regeneration rates, attack timings, immunity durations, resource thresholds, armor formula and keybindings remain balance/implementation work.

### B.4 Elements and effects

Initial direction: Fire (burning), Lightning, Frost (frozen), Darkness (cursed), Light (enlightened), Heavy and Lightweight combat properties. Heavy/Lightweight are crystal/weapon properties, not magical elements or inventory weight. Earth and Water were discussed earlier but not reaffirmed for the initial combat roster; leave them open rather than exclude them permanently. Poison exists as a hazard/status and mutation trigger; exact elemental source/catalog remains open.

- Factions have element-dependent weaknesses. Separate status effects from player and companions coexist/stack on a target. Same-effect stacking, duration/intensity and immunity specifics remain open.
- Hunting Bosses develop resistances through experiences; retain them as bodyguards or Overlords.
- Environmental elemental interactions are approved in principle; exact interactions are not yet specified.
- Ordinary enemy stats and enemy frequency scale with regional floor depth, not the player's level.

## C. Equipment, weapons and modifications

### C.1 Categories and slots

Weapons: Physical/melee, Ranged, Magic; heavy, regular and light subcategories where appropriate. Example physical types: greatsword (heavy), shortsword (regular), dagger (light). Bows/crossbows belong to ranged; staffs are magic. Detailed weapon roster and per-class compatibility are open.

- Three independent armor slots: head, chest, lower body. No armor set bonuses or matching-set requirements.
- Five shared functional accessory slots (personal buffs or occupied domination rings; see D).
- Three separate cosmetic slots. Armor visibility can be toggled independently of equipped benefits. Equipment and accessories appear as modular visual layers.
- Inventory slot capacity, no encumbrance/weight system. No equipment durability, rarity tiers or combining separate weapons. These exclusions remain in force.
- Ring effects can increase HP, stamina, attack speed and other stats. Ordinary rings can be upgraded.

### C.2 Item identity and modifiers

Equipment is procedurally generated, with an identifiable base type and randomized properties. Base weapon artwork can be reused, modified by dimensions, color, property and elemental attack trails. Names reflect title, crystal/property and weapon type (e.g. Shoddy Fire Greatsword).

| Property | Rule |
|---|---|
| Equipment title | One randomized title (e.g. Shoddy, Weak, Strong, Godly); not rarity tiers. |
| Crystal | One per weapon; elemental or a Heavy/Lightweight property, not multiple simultaneous crystals. |
| Acquired traits | Maximum two per weapon; random, positive or negative, increasingly likely the longer it is kept/used. Ordinary acquired traits cannot be removed or replaced. |
| Unique effect | Separate positive property outside ordinary trait slots, from Hunting Boss and Overlord rewards. |
| Upgrades | No fixed cap on weapon upgrade level or base-stat growth. |

Cursed equipment may occur naturally on any equipment: Cursed occupies its title and supplies one positive and one negative effect occupying both additional trait slots. Ordinary reforging cannot roll Cursed, protecting existing acquired traits. Earlier decision allowed reforging away an existing Cursed title to remove both curse effects; confirm this edge case if needed because the later wording about cursed titles could be read more broadly. Do not erase ordinary acquired traits via reforging.

Unique effects can occur on weapons and armor, not simply weapons. Higher-tier effects come from stronger/more experienced persistent bosses, with Overlord effects highest. Example effect names: Undying, Versatile (easier reforging), or increased health; full pool and actual effects remain to be defined. These tiers are NOT equipment rarity tiers. Early Hunting Boss unique drops are possible but may have inferior base stats to deeper ordinary loot.

### C.3 Scaling and investment

- Newly dropped equipment scales to the current regional floor, not to the player. Early floors provide early-floor gear even for level 50 characters.
- Existing compatible equipped/carried equipment scales with the character's life-based level and its persistent item investment. Entering a new easier region must never downscale existing equipment just because its floor is lower.
- Weapons can remain useful across many extractions and regions through survival and continued upgrade investment; no fixed upgrade cap.
- Stashed gear retains its stored state/investment; when reused after death within the same save, its effective level scales down to the revived character and grows again with them. No sharing between independent saves.
- Armor follows floor-based generation and individual properties. Exact scope of player-level scaling by item type, formulas, minimums/maximums for bounded stats and unique effect tiers remain to be balanced.
- Class weapon proficiency is character progression (H), not acquired weapon traits.
- Blacksmith strengthening, reforging, forging and dismantling are detailed in J.

## D. Companions, domination and farm

### D.1 Ring trade-off and recruitment

Five shared accessory slots: each occupied domination ring grants one active companion and displaces a personal accessory. At most two active companions are allowed. Farm storage is separate.

- Domination rings are single-use attempts. Obtain from enemy drops, dungeon loot or limited merchant stock, never crafted.
- Every monster may be attempted: ordinary creature, Hunting Boss, Regional Boss, bodyguard or Overlord, subject to the permanent betrayal exclusion below. Success depends on creature strength, title, HP/status, condition and tactical position; domination skill upgrades can improve chances. Exact formula and effects of positioning are open.
- Failed domination destroys the ring. Successful domination associates that ring/slot with the creature.
- Dominated creatures join the player's faction and get along with fellow companions while retaining original faction identity and associated preferences.
- Each companion has a weapon slot and one personal functional ring (not a player domination slot); compatible equipment is visible. No additional companion armor slots. Creature/weapon compatibility remains open.

### D.2 Intelligence, commands, traits and loyalty

- Commands are issued to individual companions: find, attack/push forward, defend, follow, retreat/flee and stay back/use ranged attacks where appropriate.
- Creature AI, strengths, weaknesses and preferred tactics depend on original faction/category and personality. Creatures can dislike undesirable orders (e.g. a large physical creature may dislike retreating).
- One personality title, changeable over time, plus one acquired trait through extended companionship. The acquired trait is always positive.
- Passive loyalty increases with time together and positive treatment. Food/potion preferences, favored/disliked tactics and other interactions influence loyalty. Player can feed for health and companion experience; basic hunger is self-managed, no starvation or hunger meter. Player remains responsible for health, including healing items.
- Excessive disliked treatment can trigger betrayal. Hunting Bosses can persuade companions to betray; an Overlord can recruit one directly as its bodyguard. Loyalty influences the chance.
- Betrayal immediately crushes its domination ring, frees slot, and permanently flags that creature as never again dominatable/reclaimable by the player. No ordinary re-taming of a betrayer.
- Companion level/stat scaling is relative to player level with a downward adjustment so long-term companions stay useful. Existing companions do not weaken solely because they enter an easier region. Individual companion progression also works like perks (exact system open). Skill tree and paid Farmer training can improve companions.
- Companion mutations follow a coherent pathway after an initial mutation like hostile creatures, but situational triggers can differ. Specific triggers and stages are content work.

### D.3 Death, separation and reunion

| Event | Result |
|---|---|
| Companion falls | Accessory slot is freed; normally permanent death, but chance to cheat death. |
| Player dies | Active domination rings deactivate; surviving creatures remain persistent as they were. Their future relationship can be randomized: hostile attack or friendly offer to rejoin. |
| Voluntary return | Creature supplies its own replacement ring; player can accept or refuse. |
| Cheat death | Former companion may return as Hunting Boss, may be dominated again if not a betrayer, or offer reunion. |
| Refuse return | Very high chance creature leaves and becomes a Hunting Boss out of anger/sadness. |
| Betrayal | Ring crushed; creature permanently unavailable to reclaim. |
| Deposit at farm | Frees active accessory slot; creature remains stored and safe. |

When a former companion survives and still possesses equipment it was given, the player may reclaim that equipment on reunion/encounter. Ordinary death does not generate recoverable corpses. Confirm exact recovery interaction, equipment fate on true companion death, and reunion when all accessory slots are full. Farm companions are unaffected by regular player death.

### D.4 Monster farm

- Unlock through Stonehaven Town Hall; Farmer NPC takes passive care of stored beasts. Starting capacity target ~10, expandable via Town Hall farm upgrades; earlier skill-tree capacity improvements also approved, exact interaction and total cap open.
- Deposit occupied domination rings at the farm, freeing active slots. Animals are organized by original faction and occasionally visibly roam across the farm-front screen.
- Farm productivity advances through dungeon floors completed, not real-world waiting. Creatures can find items, equipment, gold and experience; rewards accumulate until collected from Farmer.
- Farm companions passively heal and are content, with stable loyalty, automatic care and no negative events or betrayal while stored.
- Feed/interact with them, and pay gold at Farmer to directly enhance individual creatures. General skill upgrades also help. Farm productivity/stat items may be added later.
- Breeding and optional turn-based farm gameplay are deferred, not launch requirements.

## E. Persistent bosses and territorial hierarchy

### E.1 Roles and population

| Rank | Role and limit |
|---|---|
| Ordinary creature | Standard encounters; if it kills player, automatically becomes a Hunting Boss candidate. |
| Regional Boss | Independent progression encounter every ten floors; can become a Hunting Boss if it kills player. NOT an intermediate promotion rank. |
| Hunting Boss | Persistent personal rival; up to three active per region. |
| Bodyguard | Serves an Overlord; up to two per Overlord, separate from Hunting Boss cap. |
| Overlord | Highest rank; one ruler per region, can simultaneously rule multiple regions. |

Initialize a generally weak Hunting Boss only when no prior Hunting Boss exists for the run/region. Preserve existing bosses. Spawn frequency and exact scope of initialization are implementation/balance questions. If an ordinary creature kills the player when all three regional Hunting Boss positions are filled, it challenges an existing one. Animate the fight; winner takes the position, losing challenger dies. When a Hunting Boss is killed, a nearby creature may become enraged and emerge as a new rival (vengeance); show visible event or ominous notification.

### E.2 Titles, encounters, memory and adaptations

- One randomly assigned personality title at a time, overwritable with time/events. Examples: Coward (more inclined to flee), Brave (reduced flee chance), Mad (higher HP/attack, no retreat). Further title pool and other benefits later. Ordinary creatures need not have boss titles; tamed companions also have personality titles as in D.
- Base strengths/weaknesses stem from faction/creature category and title.
- Intelligent flee attempt: weighted random roll considering health, current situation and title. Retreat does not guarantee escape; player can chase and finish the boss. Player can also escape by reaching the floor exit.
- Hunting Bosses remember encounters and speak about their own previous events: deaths, escapes, combat tactics and equipment theft. Repeated build patterns can lead to tailored counters/resistances. Preserve full meaningful encounter histories as an intent; compact records are a proposed implementation (M).
- Only creatures promoted to boss status communicate with the player. Ordinary creature dialogue is excluded (K).
- Only Hunting Bosses can call reinforcements on ordinary floors. Persistent enemies, their identities, rank, equipment, mutations and memory survive regular deaths even when floor depth resets.

### E.3 Mutations

Situational events create chances to mutate: fleeing, killing player, exposure to fire/poison, fighting other monsters and other relevant experiences. Mutations are not guaranteed after every event.

Follow a coherent pathway: e.g. a winged creature develops flight-related mutations, not arbitrary unrelated tendrils. Roughly 3–5 stages per pathway, with increasingly visible changes, related abilities and resistances. Companion pathways can share visual assets but use different event triggers. Exact pathways, stage counts, trigger probabilities and counter effects are not finalized.

### E.4 Promotion, bodyguards and rivalry

- A Hunting Boss defeats the player: may steal gear, then pursue Overlord rank or submit as a bodyguard. With an incumbent Overlord, challenge or submit are its only promotion options. If no Overlord exists, it can become one. Over time an Overlord has increasing opportunities to recruit up to two bodyguards.
- Bodyguards may later challenge their Overlord. Display battle animations and outcomes. Victorious challenger can become ruler; a defeated bodyguard may die and its equipment passes to the Overlord.
- Hunting Boss challenges for limited slots, bodyguard rebellion and Overlord conquest provide creature-vs-creature rivalries without requiring direct player involvement. Exact selection/challenge logic and full-slot bodyguard behavior open.
- Overlord is the highest rank; no separate raid system (conquest replaces it).
- Hunting Bosses can ambush normal floors. Bodyguards only encounter the player when dispatched by their Overlord, never on the same floor as a Hunting Boss encounter.
- Overlords are exclusive high-rank encounters: only appear in place of a Regional Boss at the ten-floor milestone, not on ordinary floors. Defeating one grants normal boss progression choices (continue or extract/return) plus highest-tier unique reward eligibility.

### E.5 Conquest and liberation

- Overlord rules its region and can expand to multiple regions. Defeat at a ten-floor Regional Boss or Overlord encounter can trigger expansion. Repeated player losses make persistent rulers stronger and harder to stop.
- An unclaimed region is conquered automatically in an expansion attempt. If occupied, compare Overlord stats and stronger ruler wins; exact strength and tie calculation open.
- Occupation increases the occupying faction's presence without fully displacing the region's native faction. Graffiti, propaganda, lighting/colors, music and dialogue reflect the ruler.
- Defeating OR taming an Overlord causes all its former territories to revert to default state for a period. After a delay, new leadership may emerge: likely a local Hunting Boss in an explored region, random monster in an unexplored region. This later liberation-period decision supersedes immediate succession.
- World map displays ownership. No final Overlord or endgame cap; maintain the balance indefinitely.

### E.6 Equipment theft, reclaiming and rewards

Only a Hunting Boss can steal player gear when it kills the player; promoted Overlord/bodyguard retains the stolen gear. This is an explicit exception to ordinary permanent death loss. The player may reclaim gear only if a surviving enemy still physically possesses it, by defeating that enemy; no general corpse retrieval. If a bodyguard is killed by its Overlord in a challenge, the ruler inherits stolen gear. Personal dialogue reflects actual memories: an inheriting ruler has less knowledge than the original thief.

Unique gear comes from Hunting Bosses and Overlords. Effect quality grows with the boss's encounter history/development; Overlords award the highest-tier effects. No exact tier count, drop probability or effect pool yet. Gear's base stats remain distinct from its unique effect.

Open: exact boss encounter rates, challenge resolution, title pool, vengeance probability, adaptation strength, mutation caps, takeover schedules, liberation delay, special equipment reclaim interactions and history storage format.

## F. World, procedural generation and in-life perks

### F.1 Regions and factions

Five regions and five native factions at launch; names are working names delegated to the assistant for content development.

| Region | Working faction | Generation identity | Hazard direction |
|---|---|---|---|
| Caverns | Hollowborn | Underground rooms, concealed passages and secrets | Lava |
| Desert | Duneclaw | Rugged terrain, arid ruins | Traps |
| Frostlands | Frostbound | Ice/frozen environments | Possible slowing frost bombs/traps; no temperature survival meter |
| Forest | Wildkin | Winding, dense forest/jungle paths | Poison pools |
| Undead Settlement | Deathbound | More open, ruined settlement | TBD |

Each native faction remains largely exclusive to its biome; uncommon foreign encounters are possible, and creatures retain original faction identity. Native factions may fight or cooperate when encountering one another, even without player involvement. Player-dominated beasts cooperate as the player faction. No faction reputation. Region-specific loot/resource distribution, including crystal availability, encourages exploration and companion variety.

The latest regional selection rule supersedes the original mandatory Caverns start: all five regions available via starting map. A new character begins in Stonehaven for introduction/tutorial; after ten-floor boss milestones they can continue or choose another region. Region-specific starting and return behavior is in G.

### F.2 Floor generation and exploration

- Independent endless regional floor depths, difficulty and state. No final region, final boss or region mastery mechanic. The aim is ongoing survival/balance.
- Every ordinary floor is a newly generated mini-dungeon governed by its region's layout rules, with roughly consistent map size and increasing enemy strength/frequency at higher depths.
- Pre-generate enemies per floor; only Hunting Bosses call reinforcements. Boss arenas are handcrafted, repeatable and visually distinct by region; regional boss every tenth floor (may be replaced by Overlord).
- Randomized loot placement, abandoned camps with leftover gear, active NPC camps, shrines restoring HP, NPCs and special narrative events. Exact spawn rates/event pool open.
- Find exit to proceed, or eliminate every enemy before leaving to earn additional perk progress. Hidden passages only in designated region(s), so players know to search for remaining enemies. Some floors may include trap-disabling levers; puzzle systems undecided.
- Region-dependent hazards; destructible objects remain, but latest gathering restriction means no general resource harvesting from them. Ordinary floor geometry, opened passages and object destruction are not permanently carried across visits; save/resume within a session preserves floor state.
- Consistent visibility radius across regions (upgradeable via perks/skills), dim unexplored terrain, sharp boundary and obstructing walls. Minimap reveals explored areas with upgrades (L). World map from Stonehaven or ten-floor milestones displays territorial ownership.
- Occupation changes populations, propaganda/graffiti, appearance, lighting and music without completely overriding the native biome. See E for bodyguards and liberation.

### F.3 Perk progression (life-based)

Full floor clearance grants one unit toward the next perk level; partial floor exit progresses regional depth but not the full-clear perk count. The requirements below are additional clears since the previous perk award.

| Perk level | Additional full clears | Cumulative full clears |
|---:|---:|---:|
| 1 | 1 | 1 |
| 2 | 2 | 3 |
| 3 | 4 | 7 |
| 4 | 8 | 15 |
| 5 | 16 | 31 |
| 6 | 20 | 51 |
| 7 | 20 | 71 |
| 8 | 20 | 91 |
| 9 | 20 | 111 |
| 10 | 20 | 131 |
| Each subsequent | 20 | Previous + 20 |

Exactly five distinct perk slots; no rank cap, small incremental benefit per upgrade. Each awarded level presents three randomized new/upgrade choices during floor transition, with gold rerolls; when five are occupied, upgrade existing perks. Example creator-approved directions: companion health and vision-radius benefits. Final perk pool, numerical values and selection details remain open.

Perks, ranks and bar progress follow the surviving character through extraction, region switching and normal save/quit. All are reset on death. Gold-based resetting/replacement in the menu is allowed anytime; cost scales with floor progress and prior resets. Resetting a perk grants reroll opportunities corresponding to invested upgrades; exact accounting/replacement interface needs specification.

## G. Extraction, death and persistence

### G.1 Extraction and region checkpoints

A Homeward Bone can return a living player to the hub from any floor. Normal extraction follows the crystal rules below.

- Warp/extraction crystal on a pillar appears at the center of a defeated boss arena; active NPC encampments have a crystal as well. Abandoned camps do not offer extraction. Camps have a rising spawn chance when absent on successive floors.
- Interact via short dialogue to extract; e.g. observe crystal → it glows with otherworldly light → return to camp/Stonehaven or stay. A hostile attack can interrupt interaction but not permanently destroy the opportunity.
- Extract from an ordinary floor/camp: return at that same floor when revisiting the region. Extract following a boss: resume on the next floor. No voluntary replay of already passed earlier floors while alive. Regions retain independent floor states until death.
- All five regions accessible on world map; level/investment and perks follow character, regional depth and ordinary enemy/loot strength do not. Example: after reaching Caverns floor 30, the same life can explore a fresh Desert floor 1 with strong existing gear but low-floor loot.
- At a milestone, continue deeper or return/change region; exact menu transition and whether non-boss-camp extraction permits direct selection are to be implemented consistent with the hub map.

### G.2 Regular death

Respawn in Stonehaven as the same character at base level with basic class starter equipment. Reset every region to starting floor. Loss is meaningful but permanent progression helps recover.

| State | Regular death result |
|---|---|
| Character level, life XP and allocated life stats | Reset to base |
| All perk slots, ranks and progress | Reset |
| All five regional floor depths | Reset |
| Equipped gear, ordinary carried inventory, quest items | Lost unless specifically possessed by persistent thief/surviving creature |
| Unbanked gold | Lost |
| Active companions | Domination rings deactivate; surviving creatures persist and may return (D) |
| Active quests | Fail; reputation consequences (K) |
| Permanent skill XP, points, skill/class unlocks | Retained |
| Stonehaven improvements | Retained |
| Stashed gear/materials and banked gold | Safe |
| Farm companions and equipment | Retained as-is, unaffected |
| Persistent Hunting Bosses, bodyguards, Overlords, territories and history | Retained |
| Regional access | Remains available |

Reclaiming gear is restricted to the explicit theft/possession exception (D/E), never ordinary body/ground recovery. Quest items take inventory space until delivered.

Strong persistent foes may outscale a restarted player. Avoidance/escape items are approved: Ring of Warding substantially reduces Hunting Boss encounter chance at one accessory slot cost; Smoke Bomb is a common monster drop and stuns Hunting Bosses for ten seconds; further delaying items may be created. No automatic weakening of persistent bosses on death.

### G.3 Hardcore

Hardcore is a one-death mode chosen at creation. No resurrection lore crystal. On death, no further reload of the character/world; all equipment, stash, bank, farm, skill progression, settlements and persistent creatures are lost with that save. A viewable death record/memorial survives, but does not transfer gameplay benefits or world state. Independent new characters start their own worlds. Memorial fields and how deceased records coexist with three save slots remain open.

### G.4 Saving, reloading and crash recovery

- Autosave at the start of each floor. Intentional save/quit allowed anywhere. Reload starts the player at current floor entrance, retaining HP/MP/stamina, current conditions, floor and monster state, equipment, companions, perks and progress.
- Intentional combat quit deducts 5% health; deduction applies to actual HP and can kill a character near death. Working interpretation: 5% of max HP subtracted from current HP (not approved numerical rounding). Apply regular or Hardcore death rules if fatal.
- Hardcore only: count documented intentional combat quits, NOT normal out-of-combat session endings or crashes. After approximately five qualifying events, subsequent reloads have a chance of triggering a single Hunting Boss ambush on the current floor. Once triggered, repeated quits/reloads recreate the encounter indefinitely rather than allowing escape by reload. Exact probability, counter threshold/reset and scope across regions open.
- Mandatory crash detection restores latest floor autosave without intentional quit penalty or Hardcore counter. Design robust distinction between actual crashes and intentional exit; implementation is open, do not imply perfect crash forensics.
- Ordinary game menus pause the single-player simulation. Save format, atomic writes, death transaction order, crash recovery and anti-exploit behavior must be tested (M).

## H. Progression and permanent upgrades

### H.1 Progression systems

| System | Growth source | Survives regular death? |
|---|---|---|
| Character level | Passive XP from floors completed, ordinary enemy kills, boss kills | No |
| Skill tree | Permanent skill XP from kills, floor exploration, bosses, quests | Yes |
| Perks | Full floor clears | No |
| Settlement | Town Hall investment, restoration and rescue/reputation | Yes |

Character level has increasing XP requirements and no cap. Each level awards manually allocated stat points for HP, mana and stamina; automatic secondary stats grow according to species/class (A), with modest but cumulative changes. All character level growth is life-based. Exact XP curve, stat point awards and growth multipliers remain open.

### H.2 Skill trees

- One universal tree plus class-specific Warrior, Ranger and Mage trees. Connected prerequisites; repeatable upgrades with growing costs. Generally no fixed ranks, so the tree remains useful in endless play. Probability and other intrinsically bounded effects still require a coherent balancing curve.
- Each eligible activity earns a set amount of skill experience (exact reward/conversion to spendable points not decided). Skill XP/points survive ordinary deaths and are not shared between characters.
- Access and upgrade only at Stonehaven or active encampments.
- Gold-paid refund reverses one upgrade level (most recent upgrade for that skill, exact selection rules open), returns its invested points, never automatically refunds the whole tree. Cost increases with number of unlocked skills/allocated investment. Prerequisite implications to be specified.
- Universal upgrade areas: inventory and storage; economy/prices; exploration/vision and walking speed; luck; general consumable crafting success; health regeneration and resistances; domination chances; companion power, development and capacity. Skill-tree capacity may complement Town Hall farm expansions. Crystal forging success has its own special rule (J; better crystal quality only).
- Class trees unlock and strengthen active abilities, proficiency and alternative basic starting equipment (sidegrades). Class freely selectable; switching location/cost and accumulated growth implications open.
- Weapon proficiency by category and individual type: e.g. Ranger light/bows, Warrior melee/heavy, Mage magic. Invest through skill trees only, not weapon use. Improve damage, speed, critical chance, resource efficiency and related class stats as appropriate. No minimum proficiency needed to equip; class compatibility still matters. Concentrated specialization is encouraged, not mandatory.

### H.3 Other permanent development

- Companion personal progress similar to perks, positive acquired traits, mutations and player-relative scaling; paid Farmer training plus universal skill investment. Exact companion progress curve open.
- No permanent recipe unlock gates; chances determined by proficiency and recipe (J). Permanent facilities, class abilities, starter choices and skill unlocks remain valid.
- Milestone rewards at Stonehaven Achievement Board: gold and skill points. Exact milestones and values open.
- No account-wide progression. Endless viable permanent skill growth is essential.

## I. Stonehaven, facilities and economy

### I.1 Settlement

Physically explorable, universally shared hub town named Stonehaven. The first character begins here and receives a tutorial explaining each facility. All five regions connect to this same settlement. Entering automatically restores player health, mana and stamina. Completely safe from hostile monsters and Overlord occupation.

Town Hall controls restoration, facility unlocking, upgrades, cheaper services and greater capacity. Upgrades require gold and materials such as wood/ore where applicable. Stonehaven visibly improves with Tavern development and reputation. Exact restoration requirements, costs and facility level caps open; permanent town investment survives regular death.

| Facility/NPC | Initial availability | Function |
|---|---|---|
| Town Hall | Open | Restore and improve town, facility-specific upgrades |
| Blacksmith | Open | Strengthen, reforge, crystal modifications, dismantle |
| Storage Keeper | Open | Equipment stash and material storage |
| Knight Trainer | Open | Class training/skill-related services |
| Calligrapher | Open | World map and region selection |
| Quest Giver | Open | Accept/turn in quests |
| Crafting facility | Open | Specialized consumable crafting improvements; dedicated Crafter NPC's exact role open following J |
| Achievement Board | Open | Collect gold/skill milestone rewards |
| Training Dummy | Open | Test damage and abilities in center of hub |
| Merchant | Locked | Buy/sell practical goods |
| Bank | Locked | Auto-deposit gold, safe balance |
| Monster Farm / Farmer | Locked | Store, train, heal companions, collect discoveries |
| Library | Locked | World history and collected lore |
| Tavern | Locked | Social space for rescued NPCs; upgrades unlock Stylist |
| Stylist | Locked behind Tavern upgrades | Post-creation appearance customization |

Fixed core NPCs have same appearances and personalities across saves; generated wanderers/rescued NPCs vary. NPC dialogue recognizes achievements, deaths and Overlord events; services improve with run progress. Rescue generated NPCs by escorting them to floor exit and clearing the floor; failed rescue loses/kills the generated NPC permanently. Successful rescue brings them to town, where they roam and interact. Future construction assistance, mayor status and individualized NPC relationships are ideas, not launch obligations.

### I.2 Merchants

- Merchant sells basic supplies (potions, herbs, limited domination rings, occasional materials/crystals), not high-end/unique equipment. Basic gear sales and scaling are undecided (could be player-level modest gear).
- Random stock refreshes when returning. Sell unwanted items; buy back sold items, potentially marked up. Prices depend on item properties and player current life level, not long-term skill XP. No haggling.
- Specialized merchants/farm productivity items may be added later.
- Wandering merchants are randomly generated with persistent identity, accompanied by caravan/guards; up to approximately five (working world-wide interpretation, scope may be clarified), persist until killed. Similar stock. Attack a caravan to loot it: every NPC on that floor becomes hostile until leaving. Merchant remembers attack, refuses future trade and attacks if forced; may be killed permanently. This does not directly reduce Stonehaven reputation. Replacement schedule and forgiveness rules open.

### I.3 Gold and storage

Gold is the only confirmed currency; alternative gem currency not planned for now. Gain gold from kills/bosses, surviving floors, loot, selling, quests, milestones and farm productivity. Gold income rises with floor depth. Expenses include buying supplies, consumable crafting, blacksmith services, skill refunds, perk rerolls/reset, companion training and settlement upgrades.

Bank locked until restored. Once unlocked, carried gold automatically deposits on return to Stonehaven. Banked gold is safe on regular death and can be spent anywhere. Spend carried gold first, then banked balance. Bank capacity unlimited. Before unlocking it there is no protected gold deposit.

Inventory and equipment stash each start with 30 slots per character, independently expandable via universal tree. Separate material storage exists (capacity and death/stash access details open); stored items retain deposited state. No cross-save transfers. See J for stacking and stash checkbox.

### I.4 Active encampments

Active camps randomly generate on floors, with chance increasing after floors without one. Monsters may enter. Staff flee toward the exit during a breach and return once the room is clear. Available services: warp crystal, merchant, linked main equipment stash, healer, skill tree access and Blacksmith (added in J). Camp banking not separately approved; spending existing banked gold is allowed anywhere. Distinguish from abandoned camps (loot only). Exact camp generation probability, guard behavior and services scaling open. Farm, quests, settlement facilities detailed in D/K.

## J. Crafting, resources and equipment services

### J.1 Materials and acquisition

| Material | Use |
|---|---|
| Wood / ore | Restoration (including Tavern), along with gold |
| Herbs / monster parts | Consumable crafting |
| Crystals | Weapon element/property installation |
| Gold | Crafting, blacksmith and services |

No harvesting/mining/woodcutting/fishing/plant farming, dedicated gathering tools or multiple ordinary material rarity levels. Latest rule: ordinary resource gathering from monster kills, with fixed monster-specific drop rates independent of depth. Secondary acquisition from occasional merchants, dismantling and approved farm discoveries remains. Destructibles do not act as a resource-gathering source under latest rule. Region/faction influences material availability.

### J.2 Crafting boundaries

- All recipes available from beginning, no permanent recipe gating. Craft consumables directly from inventory, even on dungeon floors. Do not craft domination rings; buy/find them.
- No creation of weapons/armor/rings from scratch, because finding gear is the primary acquisition loop. All equipment services via Blacksmith in hub or camps. This overrides the earlier broad gear crafting proposal.
- Recipes require materials and gold; on failure all invested inputs lost. Display success/failure probability before confirmation. Immediate crafting, supports bulk quantities; exact per-item vs batch roll design open. General crafting skill and specialized building upgrades improve chance; sufficient progression can guarantee success on some recipes.
- No separate permanent subtrees for consumable categories; general crafting in universal tree, specialized upgrades at Town Hall facilities. Role of Crafter NPC after shift to inventory crafting is open.

### J.3 Strengthening, reforging, crystal work

| Service | Rule |
|---|---|
| Strengthen | Gold only; guaranteed success; choose which stat improves; cost rises with repeated upgrades; weapons, armor, rings and unique boss equipment eligible; no hard upgrade cap. |
| Reforge title | Gold, random new title guaranteed (may be worse); cost rises with repeated reforges; ordinary acquired traits retained; Cursed excluded from reforge result pool. |
| Install crystal | One slot per weapon; initial high success chance; attempted crystal and gold lost on failure. |
| Replace crystal | Costs more than removal; failed replacement loses attempted crystal and gold but preserves original installed crystal; on success replaces original. |
| Remove crystal | Costs gold; removed crystal destroyed, not reusable. |

Crystal source: rare drops or merchant purchases, not crafting. Quality visible to player and only alters probability of success, not power of resulting element/property. Each weapon tracks viewable history of attempts, removals and changes; repeated modifications including failures increase future failure chance. Better-quality crystal mitigates accumulated risk; no other risk-reduction system (including generic crafting proficiency). No fixed modification limit. Exact success curve, quality grading and pricing remain balance work. Earlier unique effect Versatile is an illustrative reforging benefit, not an approved exception to crystal failure risk.

### J.4 Dismantling

Unwanted equipment can be dismantled for gold plus ore/applicable monster materials. Unique boss gear additionally yields a crystal. Exact amounts, crystal element/quality and salvage of installed crystals remain open. Item lock prevents accidental disposal.

### J.5 Consumables and inventory

- Separate HP, mana, stamina and status-cleansing potions, with stronger versions. Use cooldowns (shared vs individual open). Food primarily heals without additional temporary player buffs; companion-specific food preferences/experience/loyalty effects remain.
- Ordinary resource stack cap ~100; other stackable goods cap ~6; individually generated weapons/armor/rings stored singly. Distinguish crystals by quality/type when stacking; exact stacking for unique items to specify.
- Starting general inventory 30 slots; stash 30 slots, expandable via skill tree. Dedicated material storage separate; capacity and whether carried materials occupy separate slots to clarify. Full inventory leaves overflow visible on ground, no automatic destruction.
- Click-based item interaction, filter/sort, item locking, stat comparisons, optional checkbox for using stored resources in applicable upgrades/crafting. Camp stash linked to main stash. No carry weight system.

## K. Quests, lore and world history

### K.1 World and narrative premise

**Scorge** is the name of the world (and working game title): a combined mess of fractured dimensions, medieval dark fantasy. An unknown sorcerer attempted to unite five other worlds with the original world using powerful crystals and wards. He failed to close five opened portals, fragments of those worlds collided with ours, monsters overran civilization, and the resulting dimensions remain trapped in an unstable loop. His name, whereabouts and ultimate fate are unknown; possible future story/ending hooks, not decided.

Stonehaven was attacked and largely deserted; survivors are rebuilding. The player is a novice adventurer raised there, trying to prevent the remnants of civilization from being wiped out. The narrative centers on emergent stories, not a mandatory linear campaign or final boss.

| Feature | Lore explanation |
|---|---|
| Infinite and generated floors | Instability from collided dimensional fragments |
| Elemental crystals | Fragments of the original gateway crystals |
| Warp crystals | Harnessed dimensional transportation |
| Domination rings | Forged by an unknown force outside the world |
| Regular revival | Player accidentally infused with a crystal fragment |
| Hardcore mortality | Character was never infused; cannot resurrect |
| Native factions | Creatures from the five collided dimensions |

The five working faction names are Hollowborn (Caverns), Duneclaw (Desert), Frostbound (Frostlands), Wildkin (Forest), Deathbound (Undead Settlement). Names were delegated and generated, not final branding. Most ordinary monsters have low intelligence; only promoted bosses communicate with the player. Factions may favor or dislike each other; no player faction reputation because exploration involves killing creatures. Overlords conquer largely to dominate, not through complex politics. Environmental details reveal modest regional stories without requiring extensive histories.

### K.2 Opening and ongoing story

Illustrated panels with short narration followed by Stonehaven tutorial. Draft narration (working copy, generated under delegated instruction):

> A sorcerer sought to unite worlds that were never meant to meet. Through powerful crystals and wards, five gateways were opened. None could be closed.
>
> Fragments of distant worlds tore through our own. Their lands became our lands. Their monsters became our burden. Civilizations fell, and settlements struggled to survive.
>
> Stonehaven. Once deserted, now rebuilding. You were raised among its survivors. Its future is not yet written.

Personalized boss stories and dialogue, additional narrative event opportunities, settlement inhabitant stories, environmental storytelling and collectible lore are approved. Handcrafted story quests, deeper-floor story triggers, definitive ending and sorcerer's fate remain open/deferred. Future content should not contradict the dimensional-collision premise.

### K.3 Procedural quests

- Quest Giver in Stonehaven and wandering merchants offer quests. Max three active quests; slots persist until completed, abandoned or failed.
- Randomized availability refreshes after completion, paid gold refresh, or clearing ten floors then returning. No deadlines. Voluntary abandonment little/no consequences. Death fails all active quests; failed quests cause settlement reputation loss.
- Difficulty considers current character level AND regional depth; more difficult quests grant more valuable rewards. Gold and skill XP confirmed; advanced item/resource/crystal/ring reward tables to balance.
- Quest items occupy inventory space until delivered to specified NPC. Objectives optionally visible beneath minimap with high-opacity dark box, automatically updating progress.
- Repeatable quests permitted.

| Approved quest types | Deferred quest types |
|---|---|
| Monster extermination | Overlord contracts |
| Hunting Boss contracts | Equipment retrieval |
| Resource collection | Exploration objectives |
| NPC rescue | Companion development |
| Caravan protection | Personal revenge contracts |
| Settlement requests | Handcrafted story quests |

### K.4 Reputation, titles and the Library

- Settlement reputation grows through rescue and settlement investment, with rising thresholds. Successful quests as a reputation source is a reasonable interpretation pending exact scoring; quest failure explicitly reduces reputation. Failed rescues and merchant attacks do not directly affect town reputation (merchant hostility remains individual).
- Higher reputation unlocks specialized rescued-NPC dialogue, recognition, cosmetic rewards and a nicer-looking town alongside Tavern levels. Potential mayor title and individualized NPC relationships not confirmed.
- Significant kills can earn cosmetic player titles, no mechanical stat bonuses. Actual titles and thresholds open; distinction between honorific and combat titles is provisional.
- Library, restored through Town Hall investment, preserves current character world's historical records and collected lore: major deaths, boss promotions, encounters, betrayals, conquest/liberation, rescues and settlement milestones as appropriate. History is character-specific and survives regular deaths, not new save worlds. Exact entries, presentation and unlock costs open. Hardcore memorial is separate from accessible world history.

## L. Visuals, audio, UI and accessibility

### L.5 Camera and rendering

Hybrid 2.5D: 2D detailed pixel sprites in genuine 3D environments. Fixed overhead vertical camera angle, continuous mouse-directed horizontal rotation rather than a held rotation button, smoothly follows character, zoom adjustable; walls obstruct visibility. Movement via WASD and aiming with mouse independently. Full 360-degree range is a proposed implementation detail to validate, as are sensitivity/smoothing and camera-relative movement. Prototype early to avoid aiming/rotation feedback loops or disorientation.

### L.6 Modular sprites and customization

- 64×64 base character sprites, eight facing directions, customizable height/body shape/skin/hair. Distinct species characteristics. Height/body visual-only is a working assumption; exact proportions and combat hitboxes open.
- Individual weapons, accessories and armor layers visible, toggle armor visibility. Reusable base sprite assets with visual modifications, randomized colors and effects. Potential painting feature deferred. Detailed NPC dialogue portraits, with consistent core NPC art and procedurally generated wandering NPC appearance. Modular random portraits are a proposed implementation.
- Original assets, not reproductions of referenced games. Source sprite sheets, animation naming and geometry conventions TBD.

### L.7 Animation and combat feedback (approved)

Separate idle, walk, sprint, dodge; weapon-specific basic/heavy animations; mouse-aimed attack direction independent of movement; crystal appearance, attack trails and impact effects; persistent status indicators; floating damage numbers, distinct critical hit numbers/sounds/effects; hit flashes/recoil; creature-specific death animation. Screen shake deferred. Orange warnings for strong/unblockable attacks. Damage number and intensity toggles supported.

### L.8 Monster and mutation visuals (all approved)

Reusable base sprite per creature species; procedural colors, sizes and physical variations; distinct Hunting Boss appearance; layered mutations with increasingly prominent stages in coherent pathways; rank-specific Overlord visuals; bodyguards marked by their ruler; companion identification marker; visible stolen player equipment when compatible; visible weapon/ring on compatible companions. Actual creature roster, mutation asset pool, rank marks and sizes are content decisions, not prescribed by earlier mockups.

### L.9 Environmental visuals

- Dynamic lighting and shadows from appropriate characters, terrain, torches, crystals, spells, lava and flames; regional weather effects (e.g. snow/wind/sand) and environmental animations (water, lava, vegetation, fire, crystals).
- No day/night cycle.
- Unexplored terrain dimly visible, enemies concealed outside player visibility. Sharp vision boundary; walls occlude. Regional baseline visibility consistent; upgrades may increase radius.
- Occupied regions change lighting/colors and decorations in addition to faction presence and dialogue; liberated regions revert during a grace period. Stonehaven buildings visibly develop with restoration/reputation.
- Earlier palette boards and example art are conceptual reference only.

### L.10 HUD and menus

| UI component | Confirmed requirement |
|---|---|
| Player resources | Upper-left HP, MP, stamina bars with current/max |
| Companion HUD | Portraits, health bars, current command indicators beneath player resources; individual commands via portraits or shortcuts |
| Boss bar | Top center, prominent name/title and health |
| Ordinary enemy health bars | Visible whenever the enemy is in sight |
| Progress | Three separate indicators for character XP, skill XP and perks |
| Minimap | Explored areas revealed; reveal upgrades, markers for discovered exits, camps, merchants, shrines, bosses, loot |
| Quest tracking | Up to three active quests beneath minimap, toggle on/off, high-opacity dark background (95% suggested, exact opacity adjustable during development) |
| Hotbar | Six slots at bottom, consumable/ability access with visible cooldown timers |
| Status UI | Active buffs/debuffs and durations |
| Inventory | Click-based; auto-sort/filter, lock, hover comparisons, stacking; see J |
| Pausing | All menus pause gameplay in single-player |
| Accessibility | Adjustable HUD/text sizes, colorblind-friendly indicators, lower effect intensity |

Exact layout/reveal upgrade behavior, shortcuts and ordinary health bar display duration open; earlier eight-slot diagrams were replaced by the six-slot decision.

### L.11 Music and sound (all approved)

Retro chiptune soundtrack. Unique region music and recognizable, calmer Stonehaven theme; evolves toward more hopeful as town rebuilds. Distinct Regional Boss, Hunting Boss, bodyguard and Overlord music. Dynamic transitions between exploration/combat/threat, altered regional music when occupied, recognizable Hunting Boss warning sounds. Distinct weapon/material attack/impact audio, crystal elemental sounds, individual monster sounds and regional ambience. Independent music, effects, ambience and dialogue volume. Dialogue text accompanied by short character-specific speech sounds; no full voice acting required. All tracks/sounds must be original or appropriately licensed. Specific compositions and motifs are not yet specified.

### L.12 Presentation and accessibility (all approved)

- Illustrated opening story panels; tutorial replay from menu; loading screens offer tips, collected lore and character statistics.
- Detailed death screen: cause, expedition stats, lost equipment and resulting boss hierarchy events. Hardcore memorial preserves deceased-character record without reloading.
- Short boss intros show title/name/appearance. Animated hierarchy sequences for promotions, challenges, submissions and territorial conquests. Repeated introductions/sequences skippable.
- Remappable controls; graphics settings for lighting, shadow, particle quality; adjustable dialogue speed and instant text; optional damage numbers; adjustable combat flashes/effect intensity.
- Exact presentation art, animation lengths, death/memorial fields and setting ranges are content/implementation work.

## M. Technical architecture and build history

The project uses Godot 4.8, GDScript, the Compatibility renderer, generated low-poly meshes, original audio and a camera-relative 2.5D presentation. Versioned character saves use local ConfigFile records with backups. The 0.25 save prefix is `scorge20-`. Missing slots import prior saves in descending version order. Existing snapshots keep their generator version. New ordinary floors use layout 7.

### M.1 Proposed architecture principles

- Build a modular single-player game; separate UI, presentation, input, game-state models, simulation, save management and procedural generation. Avoid unnecessary network/multiplayer complexity, but avoid tightly coupling everything to one player scene.
- Use data-driven definitions for classes, species, faction affinities, items, modifiers, perks, creature types, mutations, quests, services and region generation. Keep balance tables editable without rewriting core code.
- Persistent IDs for characters, equipment instances, creatures, NPCs, territories and event history. Separate creature and item identity from currently spawned scene instances. Preserve ownership continuity if a thief becomes a bodyguard, companion or Overlord.
- Persist compact significant encounter events rather than storing full battle replays, enough to preserve personal memory, adaptations, dialogue and library chronicle. Separate actual personal memories from inherited equipment history.
- Deterministic seeded floor generation with snapshot of mutable state for save/resume. New visits generate a new ordinary floor layout subject to G checkpoint rules. Separate permanent world state, life state and floor/session state.
- Versioned character-local saves with atomic writes/checkpoints, crash recovery and a terminal Hardcore death record. Test load/migration/regular death and deliberate combat quit transitions. Do not rely on simply reinitializing all persistent creatures on death.
- AI: state machines or equivalent for sightline detection, pursuit, attacks/telegraphs, retreat, reinforcements and companion commands; higher-level event-driven rank, loyalty and conquest simulation. Exact implementation to be selected.
- Distinguish player-level held-gear scaling from floor-based loot/ordinary enemies and persistent boss progression. Test high level entering low floor, then dying to a powerful rival and recovering.
- Hybrid sprite/3D rendering needs stable pixel sampling, depth sorting, predictable occlusion, consistent layering and camera orientation. Prototype continuous mouse-directed rotation before expanding art workload.
- Use local profiling and configurable rendering settings; endless progression requires bounded-chance formulas, manageable history storage and numeric stability. Performance targets and the minimum hardware baseline remain open.

### M.2 Repository layout

| Path | Purpose |
| --- | --- |
| Scorge/project.godot | Import this project to run the latest build |
| Scorge/START-HERE.md | Controls, setup, saves and field guide |
| Scorge/scripts and Scorge/scenes | Simulation, rendering, UI, game state and scene |
| Scorge/art and Scorge/audio | Runtime assets and Godot import settings |
| Scorge/tools | Audio generation source |
| Scorge/tests | Godot regression scripts and screenshot gallery |
| plan.md | Current design and decisions |

Each build has its own commit. Browse the build index in README.md to retrieve historical source trees. The unnumbered first Godot archive is labeled 0.1 for indexing.

### M.3 Proposed development sequence

| Milestone | Playable outcome / acceptance focus |
|---|---|
| 0. Technical decisions | Approve engine/language, Git workflow, asset pipeline, hardware target and save format. |
| 1. Camera and core controls | One original graybox arena, smooth continuous mouse rotation/aim, movement collision, dodge/sprint, basic/heavy attacks, sprite layering and visibility. |
| 2. First complete expedition loop | One generated Caverns-like floor, enemy AI, loot, inventory, exit, boss milestone, extraction to a simple Stonehaven and correct checkpoints. |
| 3. Life and permanent progression | Level/skill/perk separation, floor scaling, stash and death/Hardcore resets, save+quit and crash recovery. |
| 4. Persistent monsters | Basic individual Hunting Boss memory, flee, death promotion/cap challenge, stolen item persistence/recovery; then traits, adaptations and mutations. |
| 5. Companions | Domination and five-slot trade-off, health/commands, loyalty, farm, betrayal and separation/reunion. |
| 6. Five-region world | Distinct generators, arenas, native factions, bodyguards, Overlords, conquest and liberation with correct persistent state. |
| 7. Town and long-term play | Restoration, bank, merchant memory, crafting/blacksmith, quests/rescues, Library history and economy. |
| 8. Content and polish | Complete original sprites/3D environments/audio, accessibility, balancing, save regression tests and PC packaging. |

Playable systems span all milestones. Continue regression testing and content work before considering release.

## N. Explicit exclusions, deferred decisions and validation checklist

### N.1 Excluded from initial design

Weapon combining, equipment rarity tiers, durability, encumbrance, armor-set bonuses, ordinary death loot retrieval, ammunition tracking, friendly fire against companions, hunger/starvation, gear/ordinary or domination-ring crafting from scratch, resource harvesting/mining/woodcutting/fishing/plant farming, haggling, day/night cycle, region mastery, a required final region/final boss, faction reputation, account-wide gameplay progression, mandatory story ending, and a separate raid system. No Necromancer in initial class roster; multiplayer not part of initial scope. Unique-effect tiers and crystal quality are distinct from general gear rarity. Theft/reclaim is a deliberate narrow exception to ordinary death loot loss.

### N.2 Key deferred or unresolved decisions

- **Technical:** profiling targets, hardware requirements; test framework; distribution/publishing; future multiplayer/mod support.
- **Controls and balance:** exact keybindings, attack timings/animations, class-compatible gear and class switching implementation, dual wielding, parry, stealth, camera sensitivity/360° range, HP/MP/stamina growth and recovery, dodge frames, stagger, elemental interactions/same-effect stacking.
- **Items:** detailed weapon/armor/ring/consumable content; stat scaling; species/class loot bias; actual title and curse pools; existing-cursed-title removal interpretation; acquired trait triggers; unique tier/effect list; crystal qualities and risk curve; salvage and bulk crafting; material storage/stacking edge cases.
- **Companions:** domination odds and tactical-position inputs, weapon compatibility, mutation triggers, loyalty/betrayal/revival odds, full-slot reunions, equipment recovery mechanics, farm capacity ceiling and productivity/training curves. Breeding and turn-based mode deferred.
- **Nemesis/world:** challenge/ambush balance, bodyguard full-slot rules, per-region vs world initialization scope, history format, mutation pathways, conquest strength/ties, liberation duration, detailed faction/creature roster and generation algorithms, regional hazard details, puzzle choices.
- **Progression/economy:** skill XP conversion, nodes/costs, class switch and refund edge cases, perk pool/reset accounting, gold pricing curves, town costs/unlock order, starting material storage, farm capacity upgrades, merchant replacement and basic gear sales, Crafter NPC precise role, camp probabilities.
- **Narrative/presentation:** story quest chains, ending/sorcerer fate, actual generated events, quest reward table and reputation thresholds, title pool, potential mayor/reputation benefits, individual relationships, memorial details, exact art/music content, equipment painting, screen shake and controller support.
- **Persistence:** exact combat-quit HP computation/rounding (working 5% max HP deduction), Hardcore quit accumulation/probability and all-region ambush scope, reconnect/crash handling, death event ordering, event/history retention. 

### N.3 Regression/acceptance scenarios for later implementation

1. At character level 50, enter Desert floor 1 after deep Caverns progress: carried equipment stays strong; new Desert loot and ordinary enemies are low-floor strength.
2. Camp extraction on ordinary floor 29 resumes floor 29; boss defeated on floor 30 and extracted resumes floor 31. Region states are independent; regular death resets all five floor depths and life level/perks to base but does not delete persistent enemies, farm, skills or Stonehaven.
3. Full clear milestones award perks at cumulative 1, 3, 7, 15, 31, 51, 71...; partial exits don't count. Five distinct slots, upgrades unlimited; extraction/switch retains them, death clears them.
4. Domination attempt fails: consume ring. Successful capture occupies one shared slot; farm deposit frees it. Betrayal destroys ring and permanently bars reclamation. Owner death releases living companion, farm safe. Validate voluntary return/refusal.
5. Hunting Boss kills player at full population: resolve slot challenge; three roaming bosses maximum per region, two separate bodyguards per Overlord. Bodyguard rebellion transfers thief's equipment if killed; inheritor dialogue does not incorrectly claim original encounter memories.
6. Overlord encounter only replaces boss milestone; defeat/tame grants normal progression choices, reverts territories to defaults temporarily before new rulers. No simultaneous bodyguard/hunting boss ordinary-floor encounter.
7. Failed crystal replacement spends gold and attempted crystal, preserves installed crystal, increments history/risk. Successful removal destroys crystal. Ordinary reforge cannot roll Cursed or erase acquired traits. Ordinary strengthening guaranteed; crafting can fail and consume all inputs.
8. Bank unlocked: auto-deposit at hub, carried funds spent first; unbanked gold lost on death, stashed gear and farm retained. Each save independent.
9. Save/quit retains conditions and floor state, spawns player at entrance. Intentional combat quitting can be fatal; Hardcore counts only combat quits, eventually may trigger repeated Hunting Boss ambush. Crash recovery never applies deliberate quit penalty. Hardcore death cannot reload that world, memorial remains.
10. Camera, mouse aiming, menus, six-slot hotbar, dim unexplored terrain and sharp vision/wall obstruction remain usable and readable; high-opacity quest HUD and visual/audio accessibility settings work.

## O. Decision log / next action

- Rev 0.1: original personal-game concept and independent region/survival scaling.
- Rev 0.2 (2026-12-19): initial feature approval audit and project scope.
- Rev 0.3 (2026-12-19): consolidate A–L discussions. Major supersessions include separate species/class and NPC professions; Orc health growth; three class roster; floor-scaled drops vs player-scaled owned gear; Hunting Boss/Overlord hierarchy separate from Regional Boss; all regions accessible from initial map; death resets each region and character level while persistent enemy state survives; 20-clear perk step after rank five; town restoration and locked facilities; consumables-only crafting and quality-only crystal success mitigation; 64×64/eight-directional hybrid visuals, continuous camera rotation and retro chiptune soundtrack.

- Rev 0.13 (2026-12-20) records the current Godot build, previous prototypes, new expedition mechanics and presentation changes. Two active companions, vulnerable camps and Homeward Bones supersede the earlier limits.

**Next playtest**. Compare floors 1, 5 and 10 from a new character with an imported save. Check target-lock visibility, early stamina pressure, escape opportunities, party behavior and the legibility of overlapping attackers at maximum zoom.

- Rev 0.14 (2026-12-20) adds Blood Feuds, the field journal and scout encounters.

- Rev 0.15 (2026-12-20) rebuilds Stonehaven and adds shared merchant counters.

- Rev 0.25 gives dialogue speakers distinct pixel portraits.
- Rev 0.22 adds rare accessories, revised armor and detailed monsters.
- Rev 0.21 updates title art, launch timing, slot actions and dungeon placement.
- Rev 0.20 adopts Ashgate throughout the game and isolates imported saves for rollback.
- Rev 0.19 adds the courier, guided practice floor, one-time delivery and town architecture.
- Rev 0.18 adds resource cues, movement fixes, loadout comparisons and a paused floor map.
- Rev 0.17 adds weathered equipment, class silhouettes, rival regalia and regional lighting.
- Rev 0.16 refines 3D models across characters, creatures, gear and props.
- Rev 0.15.1 adds a skippable logo and musical introduction.
