# SCORGE — Pre-alpha 0.1.0

Original single-player dark-fantasy extraction action RPG, based on Aydin's master design in [PLAN.md](PLAN.md).

## Play

**Fastest:** Open `dist/Scorge.html` in a desktop Chromium-based browser. This is a standalone edition with the artwork and game code embedded; it requires no internet or separate server. Browser file-origin storage behavior varies: use the local-server method below for reliable save origins.

**Development / recommended:** Install Node.js (current LTS), open this directory in a terminal, and run:

```sh
npm start
```

Then open http://localhost:5173 in your browser. No game runtime packages or external server are required. Keep the terminal running while playing. Each browser profile/origin has its own local saves; clearing browser site data deletes those saves. No accounts, telemetry, or networking.

## Controls

| Input | Action |
|---|---|
| WASD | Camera-relative movement |
| Mouse | Directional aim; horizontal camera tracking |
| Left-click | Basic attack |
| Hold/release left-click, or right-click | Heavy attack |
| Shift | Sprint |
| Space | Dodge |
| E | Interact with exit, camp, crystal, chest, shrine, or ground loot |
| 1–6 | Health, mana, stamina, smoke, domination ring, food |
| I / C / Q | Inventory / character / quests |
| Escape | Pause / close menu |
| Mouse wheel | Camera zoom |

Start a character, read the tutorial, choose a region, and fight or evade monsters. The floor-1 active camp provides a guaranteed early extraction opportunity for testing. Defeat all enemies and leave the floor to earn perk progress. Boss arena every tenth floor. Return to Stonehaven to protect and invest resources. Menus pause the action.

## Development

- `npm test` — model regression suite (no dependencies).
- `npm run build` — rebuild standalone `dist/Scorge.html` from source.
- `npm run test:browser` — run Playwright smoke test with a running local server; install Playwright and its Chromium first (`npm install --no-save playwright`, then `npx playwright install chromium`). Set `CHROMIUM` for an existing browser executable.
- `node tests/runtime-smoke.mjs` — offline bundle runtime test with DOM shims and native Canvas; not a browser test.
- `npm run test:render` — native Canvas renderer smoke test (requires `@napi-rs/canvas`; optional dev dependency).
- `.logs/IMPLEMENTATION.md` — scope, decisions, and unfinished design.
- `.logs/model-tests.txt` — actual test run.
- `.logs/dungeon-render.png` — renderer-only screenshot, not a browser screenshot.

`game/data.js` holds editable balance/catalog data. `model.js`: state, progression, economy, equipment, hierarchy. `world.js`: deterministic floor geometry. `render.js`: Canvas projected 2.5D, pixel sprites, fog, minimap. `main.js`: input, game simulation, UI, saves. `audio.js`: original synthesized chiptune sketches. `assets/`: original title artwork.

## Status

This is the initial playable-code milestone, **not all of PLAN.md implemented**. It is local/single-player and includes simplified content and balance. The renderer uses 2D Canvas projection (not true 3D geometry yet); the sprite art is procedural placeholder art. Browser integration test is provided but could not execute in the authoring environment because Chromium was missing. The model suite and native renderer smoke test passed. See implementation log for detailed missing and partial features.
