# SCORGE development log — 2026-12-19

## Work completed

- Read the authoritative 0.3 design file. Preserved it byte-for-byte as `plan.md` and copied it to `PLAN.md` so the requested filename exists. No user-authored design decisions were silently removed or changed.
- No tracked Git repository or game code existed in this workspace. Initialized a local repository; no remote was configured. Used modular vanilla JavaScript, HTML/CSS, Canvas 2D projection and browser localStorage as a provisional browser-specific implementation architecture. No backend or API key.
- Created original art through the built-in ImageGen tool. Copied the returned image to `assets/scorge-title.png`, referenced by title screen and Stonehaven header. Prompt: "Use case: stylized-concept. Asset type: original browser game title backdrop for SCORGE, a medieval dark fantasy extraction roguelite. Wide landscape illustration, refined 64-bit-style pixel-art with crisp pixel clusters and rich hand-lit silhouettes. A ruined fortified settlement and a solitary cloaked adventurer at the edge of a shattered underground world; huge fractured violet crystal, five distant broken portals suggested through hazy silhouettes, dusky charcoal slate and earthy stone, teal crystal light and warm amber lanterns. Strong visual hierarchy, evocative melancholy, image composition with dark left third for UI overlay, art primarily on the right. No text, logo, border, UI, watermark, or recognizable existing game characters. Original artwork."
- Consulted the requested OpenAI docs skill; its instructions say continue the task when no OpenAI API integration or product guidance is necessary. No OpenAI runtime integration was introduced.
- Searched for the requested playwright-interactive skill; it isn't installed in this environment. Playwright package is installed and a runnable smoke test was written. The Chromium launcher points to /opt/codex/browsers/chromium/chromium, which is missing. Browser launch failed; alternate cloud browser could not connect to localhost:5173. No full browser test claim.
- Native Canvas smoke test successfully drew dungeon geometry, lighting, pixel sprite, enemies, environment objects and minimap. Inspected screenshot then improved texture, lighting and sprite size.
- Added 12 regression tests, all passed: species/class, 40 generated connected floors, boss milestone, perks, effective gear scaling, regular death, hardcore death, cap, persistent theft/promotion/liberation, economy & capacity, forging failure, save serialization (some assertions grouped).
- Added a standalone HTML builder and validated generated JavaScript syntax. Created local README and source archive for transfer.

## Milestone coverage against PLAN.md

| Section | Initial implementation | Not complete |
|---|---|---|
| A | 3 save slots; character name, 3 species/classes, appearance colors/hair/body, regular/hardcore; species and class independent | Height/custom sprite layering, class-switching/progression and fuller presets |
| B | Real-time WASD/mouse aim, screen-relative movement, sprint, dodge, stamina/mana/HP regen, basic/heavy, ranged projectiles, crits, stagger, orange telegraphs, immunity, basic elemental statuses, armor reduction | Rich per-weapon animations and combos, shields, complete elements/status effects, sophisticated pathfinding/resistances, remapping |
| C | Generated weapons/armor/rings, 3 armor slots, 5 shared ring slots, titles, socket property, acquired traits, unique effects metadata, floor drop / life gear scaling, strengthening/reforge/dismantle, inventory | Cosmetic slots, visible modular gear, curse effects, trait/unique effect catalog and meaningful effects on all gear, comparisons/locking and full stack rules |
| D | Capture any nearby enemy with ring, HP/status-dependent chance, failure consumes ring, shared slot tradeoff, companion combat/commands, food, farm training/deposit/recruit, passive gold, return chance after loss | Loyal/independent tactics, betrayal and enemy persuasion, indirect loot recovery, rich creature gear/trait/mutation rules and farm simulation |
| E | Per-region persistent hunting boss IDs, cap/challenge, titles, encounter counters/dialogue, damage-class adaptation, flee chance and mutation rank, theft, Overlord/bodyguard promotion, territory and liberation, bodyguard spawning, unique/reclaim drops | Reinforcements, deeper personality/memory, autonomous rivalry/bodyguard challenges/conquest scheduling, full faction occupation and grace, mutation paths, hierarchy animation, tamed boss equipment ownership |
| F | Five distinct palettes/generators, connected random floor layouts, handcrafted boss arena layout, hazards, shrine/chest/camp, visibility and minimap, endless depth, exit/full-clear, exact perk threshold sequence, 3 choices and 5 slots | Strongly differentiated handcrafted arenas, secrets, environmental events/NPC rescue, precise occupation visual/audio, richer procedural algorithms and perk respec |
| G | Camp/boss extraction, independent depth, base level regular respawn, death loss, hardcore terminal memorial, save/quit resume entrance and combat HP penalty, local versioned save schema | Robust migration/crash distinctions and atomic journal, comprehensive hardcore ambush testing, full companion persistence and loss summary |
| H | Separate life/skill XP and perk progression, allocate HP/MP/stamina, permanent skill upgrades/refunds, scaling costs | Connected universal/class trees, class changes and alternate starters, milestone board, fully balanced curves |
| I | Stonehaven menu-based service hub, town hall resource/gold restores five facilities, bank, merchant, stash, farm, library, stylist/tavern, tutorial and camp services | Walkable settlement, NPC art/rescue narrative, merchant stock/memory/guards, fuller pricing and upgrade effects |
| J | Monster loot/materials, consumable crafting with failure and skill chance (no gear crafting), paid upgrades/reforge/forging, failed forge consumes crystal/gold retaining old, crystal quality, salvage, basic stack counting | Bulk crafting, item locking, real stack management, curses, full reforge/upgrade options, merchant buyback |
| K | Lore intro, quests/contracts, reputation and history, quest failure on death | Detailed narrative events, faction interactions, titles & cosmetics, story/lore collection |
| L | Original title art, projected tile environment, procedural 64×64 sprites, lighting, zoom, smooth mouse-directed rotation, HUD, 6 hotbar, enemy health, minimap, opaque quest tracker, pause, generated chiptune and SFX, basic options | Real 3D geometry, full rotation/facing asset pipeline, sprite animations / layering, weather, complete portraits & audio, accessibility/remapping, visual hierarchy animation and extended presentation |
| M | Modular browser source layout, local persistence, test suite and build packaging | Production engine, profiling, migration, asset pipeline, PC hardware testing, distribution |
| N | Deferred exclusions retained; no rarity tiers, no ammunition, no resource mining, no hunger, no gear crafting, no final region, no network | Full acceptance suite |

## Unresolved choices made for this build
- Browser Canvas projection is a pragmatic first-pass pseudo-3D renderer rather than the previously proposed Godot actual 3D hybrid. Direction tracks mouse horizontal location in a smooth angular range, not full 360° rotation. Needs user feel testing.
- Numbers, item names, class restrictions, skill/perk definitions, combat timings, capture probability, first-floor camp guarantee, boss encounter odds, facility costs and economy are provisional test-tuning values, not formally approved balance.
- Stonehaven is an interactive service/map screen, not a walkable settlement yet. Pixel sprites and music are sketches intended for replacement/refinement.
- Browser localStorage is origin/profile-specific and not cross-device; clearing browser storage loses local character saves. Standalone file origins vary by browser.
- The master plan is extensive; this is an initial implementation spanning systems in simplified form. It is not a complete game and is not release-ready.

## Next work
1. Run Playwright integration tests on an environment with Chromium. Test combat, discovery, extraction, death and Hardcore behavior using actual browser inputs.
2. Refine movement/camera responsiveness, enemy pathfinding and encounter balance. Verify visual layout on common resolutions.
3. Implement production sprite layers / true 3D or improved projection, then persistent hierarchy and companion events in depth.
4. Expand town, quests, skill trees, game services and save regression coverage before content production.

## Final validation addendum
- Local HTTP server smoke test passed: index and JS served with exact bytes.
- Added integrated offline-bundle runtime smoke test using a DOM shim and real native Canvas. Caught and fixed a bundler replacement bug affecting double-dollar selectors. The corrected embedded script executed title/save load, hub, region generation, movement, actual nearby melee hit, inventory pause, health potion use, save/quit and resume without throwing. This is **not** a real browser or CSS layout test.
- Packaged the editable source and offline edition. The screenshot in logs is a renderer-only image, not a browser screenshot.
