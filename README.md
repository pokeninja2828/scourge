# Scorge

A single-player extraction RPG set across five fractured worlds. Rebuild Stonehaven, bind creatures and confront rivals who remember you.

**Current build 0.25** • Open [Scorge/project.godot](Scorge/project.godot) in Godot 4.8 Standard and press F5. See the [field guide](Scorge/START-HERE.md) and [master plan](plan.md).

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

## Source builds

Each link opens a complete source snapshot. Use Code → Download ZIP on the selected revision. The browser prototype starts the game history. The first unnumbered Godot archive is indexed as 0.1. Browser plan files that differ only by capitalization are separated for Windows compatibility.

- [Godot 0.25](Scorge/) • Current project
- [0.22](https://github.com/pokeninja2828/scourge/tree/8cf3c5116fd7d9218bc79cfb1426083ca8c615f0)
- [0.21](https://github.com/pokeninja2828/scourge/tree/92fdc78dda93daff4e322a47de99de2984b52a62)
- [0.20](https://github.com/pokeninja2828/scourge/tree/142a919946a91a7c84884de6a3623ff26c3097cf)
- [0.19](https://github.com/pokeninja2828/scourge/tree/fa3698425da864833e8ab5fdd6f55bc9c08ca80f) • [Rollback branch](https://github.com/pokeninja2828/scourge/tree/rollback/0.19)
- [0.18](https://github.com/pokeninja2828/scourge/tree/558cce4e2d124cb7a9c2296bf0450e06c932595a)
- [0.17](https://github.com/pokeninja2828/scourge/tree/0cc8841af0414702328d56a0ef919cafc2ab572e)
- [0.16](https://github.com/pokeninja2828/scourge/tree/fb3e587d469e8e70c2efacf9e5cdbd224dc20fca)
- [0.15.1](https://github.com/pokeninja2828/scourge/tree/8a6a54113d67d0476d59605b3f68961be146c902)
- [0.15](https://github.com/pokeninja2828/scourge/tree/5a6da22edc3fe3119b24beb82d24c107b230696f)
- [0.14](https://github.com/pokeninja2828/scourge/tree/617209564c714942908e839acd9ac79f95305a6e)
- [0.13.1](https://github.com/pokeninja2828/scourge/tree/3bb57d4c8cfdea263baafb87758f276d6dde4b22)
- [0.13](https://github.com/pokeninja2828/scourge/tree/4a07fc7b77c5f86a73d35823e022ea7ffd979fb2)
- [0.12.1](https://github.com/pokeninja2828/scourge/tree/ab3aef2310836121e720c03b53dd74f0afd2f961)
- [0.12](https://github.com/pokeninja2828/scourge/tree/473cd56e44f6f95b79238a7c6dba7071674a4d28)
- [0.11](https://github.com/pokeninja2828/scourge/tree/fd36c3478126267e28319ea1dcee0fbbf535363d)
- [0.10](https://github.com/pokeninja2828/scourge/tree/0c3bdc7007718104b71c53f26b46931b0f272a9b)
- [0.9](https://github.com/pokeninja2828/scourge/tree/52fed702d11ec57a76fca4cd343ae98a19b16a7c)
- [0.8](https://github.com/pokeninja2828/scourge/tree/8e9e8bd7c26c56ef6a56b269d8e60a76f30c95b4)
- [0.7](https://github.com/pokeninja2828/scourge/tree/b0742c4fdbda6eaddc7ac68e85a23302f9f661ae)
- [0.6](https://github.com/pokeninja2828/scourge/tree/1fc4a1196d621287e4ac9858c60dca48e5398c40)
- [0.5](https://github.com/pokeninja2828/scourge/tree/243353ae34baec5d34d8eede1d705719b131b3d0)
- [0.4](https://github.com/pokeninja2828/scourge/tree/2383db04a416c354058880ec507d5cde4b1509f4)
- [0.3](https://github.com/pokeninja2828/scourge/tree/be87944ebe09f311348c17220bd7ca67bca90bb7)
- [0.2](https://github.com/pokeninja2828/scourge/tree/6cf3200a32dec76453526f351b965d4bb51e9831)
- [0.1](https://github.com/pokeninja2828/scourge/tree/60e0d6056ded8c65dc715d601f176c7aa6c0fbc2)
- [browser](https://github.com/pokeninja2828/scourge/tree/667fa21715a2f2935a5f08896783f447b68e209b)
