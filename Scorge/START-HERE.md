# Scorge • Godot starter

1. Extract the entire ZIP to a writable folder, such as Documents/Godot.
2. Open the standard Godot 4.8 editor. In Project Manager, choose Import and select the extracted Scorge/project.godot file.
3. Open the project and wait for the illustration to finish importing. Press F5 (Run Project). On some laptops use Fn + F5 or click the play triangle in the top right.
4. Pick Caverns. The white dot on the map marks you, and the white line points in the direction W will take you. Reach the green crystal and press E to extract. Gold stairs advance a floor. The crystal unlocks after the guardian falls on every tenth floor.

## Controls

- WASD moves relative to the camera. Hold Shift to sprint.
- Aim at the ground near a monster's feet. Click to swing, or hold for a third of a second and release for a heavy strike.
- Space dodges toward the cursor. Press 1 to heal.
- Move the pointer near either side of the window to turn continuously. Scroll to zoom.
- E interacts. Esc pauses or resumes. F8 in the editor stops play.

## Preview rules

This is a separate native GDScript starter with a single warrior. The browser edition and browser saves remain separate. A successful extraction saves banked gold, the five regional floor numbers and the current sword bonus. Clearing every enemy before descending grants +2 sword damage. A completed boss extraction also advances the depth. Death resets floor numbers and sword bonuses but keeps banked gold. Closing the game mid-expedition returns to the previous hub save. No in-floor saves yet.

This preview uses one central crystal per floor, a bank available from the start, and a simple full-clear bonus for early testing. The full skill, inventory, companion, town, boss hierarchy, character creation, perk and quest systems still need porting. Regions share a guardian battle pattern. Graphics and controls need playtesting on Windows.

Open scenes/Stonehaven.tscn to inspect the main scene. The game builds the menu and dungeon during play, so press F5 to see them. Scripts live in scripts/. No external addons, C# or Blender setup required.

## Visual update 0.2

This edition uses the same Stonehaven save location as the starter. Close the previous game before launching. Extract to a separate folder to keep the earlier project files. The game title remains Scorge.

The six sprites in art/wardens.png use one pose per character with left/right mirroring. Bosses have an enlarged regional silhouette with gold markers. Detailed walk cycles, eight-direction poses, equipment layers and individual boss artwork remain future work. Static scenery uses batched 3D meshes with separate surfaces for stone and glowing details. The minimap now reads the live game state.
