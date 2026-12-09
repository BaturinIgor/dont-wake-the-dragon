# Don't Wake the Dragon! — Hoard Factory

iOS puzzle-factory game: lay conveyor belts so that ore reaches furnaces, anvils and the dragon's hoard
without waking the dragon. Concept: https://claude.ai/artifact/1Paadt2jJ2ssPNJiLeCXk7

| Folder | What |
|---|---|
| `HoardCore/` | Swift package: rules, simulation, solver, level pack (no UI, `swift test`) |
| `tools/levelgen/` | Python reference rules (`sim.py`), solver, level generator (`gen.py`), expected results for the Swift tests (`expect.py`) |
| `App/` | the iOS app (SwiftUI + SpriteKit), XcodeGen `project.yml` |
| `art/` | Gemini art: `raw/` originals, `sprites/` cut sprites, `tools/` cutters |

## Rules in one screen
* 600 levels; board 6×9, y grows down; the hoard (dragon) is at the top.
* Pieces: **belt** (has a direction, accepts items from any side but its front), **splitter** (takes from behind,
  sends items left/right in turn), **bridge** (two flows cross).
* Every tick each item moves one cell. Stations: source, furnace (ore → ingot, may need coal), anvil, jeweler,
  mixer (two inputs), hoard/chest (orders), portal (bin).
* Noise wakes the dragon: an item falls off (spill), burns in lava, jams for 6 ticks, or junk reaches the hoard.
  3 noise = lost. Levels 1–10 are forgiving.
* Stars: pieces ≤ par and no noise = 3★, ≤ par+2 = 2★, else 1★. `par` is the solver's minimum.

## Levels
`cd tools/levelgen && python3 gen.py 600 && python3 expect.py` regenerates `levels.json` and the test expectations.
Mechanics by level: 1 raw · 11 furnace · 31 anvil · 61 splitter · 91 coal · 121 bridge · 151 lava · 201 breath timer · 251 mixer · 301+ everything mixed.
Saw-tooth: every 5th level is hard, every 10th is a boss order.
