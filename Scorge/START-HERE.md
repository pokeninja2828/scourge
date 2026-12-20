# Scorge 0.4 • Expedition preview

## Play on PC

1. Extract the whole archive into a new folder. Keep your earlier project if you want to compare builds.
2. Open Godot 4.8 Standard. Choose Import, then the new Scorge/project.godot.
3. Wait for the art import to finish. Press F5, Fn + F5 or the play triangle in the top right. The menu and levels are built at runtime.
4. Pick a character slot. On the same computer 0.4 automatically copies available 0.3 worlds into unused slots. If your previous Stonehaven save is available, slot one offers a copy of its warrior, bank, depths and sword bonus. Slots two and three are available for fresh starts.
5. Try Regular mode first. Use WASD to walk through Stonehaven. Approach a shopkeeper and press E, or press Esc for the town menu. Take a contract with Q. Use M or the central portal to choose the Caverns. The field guide is available in town and on the character screen.

## New in 0.4

- Stonehaven is now a walkable settlement. Dim buildings need repairs at Town Hall. Check the farm after depositing a creature. Up to three residents appear outside.
- Look for the small violet gate near the entrance on ordinary floors. Press E to see its optional bargain. Every remaining enemy gains 35% health and three attack ranks. Clear the floor for a quality 3 crystal. A hunter escaping breaks the deal. Camp extraction preserves it. You can decline or ignore the gate.
- Strike supply piles for gold and consumables. Archers and casters keep their distance, flying enemies close quickly, and boars rush. Dodge the warning rings. Companions keep their new creature art when bound.
- The first landing on floor one gives you a moment to get oriented. Moving or attacking starts the fight.

## First expedition

Move relative to the camera using WASD. Hold Shift to sprint. Aim near an enemy's feet. Click for basic attacks or hold for a third of a second and release for a heavy attack. The warrior cleaves, a ranger's charged arrows pierce and a mage's charged bolt explodes. Space dodges toward the cursor. Dodge out of orange rings before the attack lands. Move the pointer to either horizontal edge to turn continuously and scroll to zoom.

| Key | Action |
| --- | --- |
| 1 / 2 / 3 | Restore health, mana or stamina |
| 4 | Stun nearby foes with smoke |
| 5 | Attempt to bind a nearby creature |
| 6 | Eat food |
| I / C | Pack and crafting / stats, skills and perks |
| P / Q | Party orders, feeding and equipment / quests |
| E | Interact with a nearby landmark, stairs or crystal |
| Esc | Close a menu or pause for sound options and Save and quit |

The white line on the minimap shows the direction W takes you. Red dots warn of nearby enemies. Blue dots indicate discovered shrines, abandoned camps or survivors. Clear the floor and descend to rescue a survivor. Walk over dropped equipment or crystals. Gold and materials from kills go directly to you.

The **mint diamond** in the central room marks an active camp. Stand inside the ward and press E for camp services or extraction. Each region has a guaranteed first-floor camp for this preview. Subsequent ordinary floors have increasing odds after each miss. Extraction preserves the current floor. Return to that region at its entrance or start another one.

The **gold stairs** in the far corner advance the floor. You can skip most fights, but clearing all foes builds your perk meter on descent. Choose one of three blessings after 1, 2, 4, 8 and 16 additional full clears, then every 20. Five blessings can be ranked repeatedly. Every tenth floor has a guardian or an Overlord. Defeat or bind it and use either exit to advance.

## Keep what matters

- Restore the bank first at Town Hall for 20 gold, 2 wood and 1 ore. Bring materials in your pack. Until then, carried gold remains at risk. Town storage protects spare gear and materials. Each character has an independent stash and world.
- Swap classes at the training yard in Town Hall with a matching weapon or 10 gold. Permanent skills can be purchased in town and at active camps. Spend life-level points on health, mana or stamina.
- Use the Forge tab to improve equipment, reroll titles and install crystals. Failure costs gold and the new crystal. Existing sockets survive. The history and chance appear under Inspect.
- Weaken a creature before pressing 5. Smoke and frost improve the odds. A failed attempt destroys the ring. Companions and stat rings share five slots. Use Party to assign orders and gear. Farm residents are protected and work as floors are completed.
- Watch the Chronicle for rival promotions. A hunter that kills you can take your weapon. Defeating its holder can recover it. Get close to pick it up before leaving.
- Regular death resets levels, perks, carried belongings, active quests and floor progress. Skills, stored equipment, town upgrades, farm residents, rivals and banked gold survive. Hardcore death closes the character permanently. You can archive its memorial to free the slot.

## Saves and testing

Use Esc, then Save and quit before stopping Godot. F8 is a hard stop. Floor starts and many menu actions create checkpoints. A normal resume returns you to the entrance and preserves floor state. Quitting in combat deducts 5% of maximum HP and can kill you. Repeated combat quits in Hardcore can attract hunters. A crash can lose progress since the last checkpoint.

Saves live in the Scorge-Godot-Preview user folder. On Windows look under %APPDATA%/Scorge-Godot-Preview. Keep a backup before experimenting. The new files are haven-world-0.cfg to haven-world-2.cfg with rotating backups. The old stonehaven.cfg is read only for import. Browser progress is separate.

## Current scope

This is a playable development build. It uses generated directional class sprites with mirrored profiles, movement bob, attack effects and orbiting equipment lights. Full eight-direction animation, species-specific body customization and visible armor layers are future work. Shops and services open menus. NPCs reuse class artwork. The town camera follows movement with a fixed facing. Rescues, rival memories, conquest, companion loyalty, item balance and class skills are early versions. Some planned systems, including advanced mutations, NPC caravans, elaborate dialogue and remappable controls, remain unfinished. The initial music is synthesized in Godot.

The included tests use temporary names. Run in an isolated Godot user directory after import. Use godot --headless --path Scorge -s res://tests/check.gd and repeat with controls.gd. gallery.gd requires a graphical display. These checks exercise systems and render staged scenes. Full Windows hardware, audio balance and long-run difficulty testing remain open.
