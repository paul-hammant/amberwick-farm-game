# Amberwick Farm, ported to Aether and ae3d

Amberwick Farm was built entirely by the **Qwen 4 (35B-A3B)** model for the [Code Bear](https://www.youtube.com/@thecodebear) channel: a Qwen orchestrator and a team of Qwen agents, over 21 rounds, from one prompt ([`PROMPT.md`](PROMPT.md)), with no stronger model helping. Code Bear's account of how is kept in full on the [`upstream` branch](https://github.com/paul-hammant/amberwick-farm-game/blob/upstream/README.md).

This fork ports that three.js game to [ae3d](https://github.com/aether-lang-dev/ae3d), a 3D engine written in [Aether](https://github.com/aether-lang-dev/aether). The port is a native program in [`port-ae3d/`](port-ae3d/). The original browser game is still here, untouched, in `src/`.

![The farm at golden hour, Vulkan](port-ae3d/shots/f-golden-vk.png)

Branches: `aether-port` is the port; `upstream` is the original repo as Code Bear published it.

## The two versions, side by side

Measured on one machine (Apple M6, 32 GB, macOS 27.4) on 2026-12-16.

| | Original (three.js) | Port (Aether + ae3d) |
|---|---|---|
| Language | JavaScript modules | Aether, compiled through C to a native binary |
| Runs in | a browser, over WebGL | its own window, on Vulkan (MoltenVK on macOS) or OpenGL 4.1 |
| Hand-written game code | 52,326 lines in 75 files, plus 1,249 of CSS | about 13,400 lines in 43 files |
| Generated code | none | 29,828 lines: the crop shader's SPIR-V as a table |
| Tests | none | 24 suites, 507 cases, 3,371 lines |
| Engine underneath | three.js r187, 84,000 lines vendored (2.2 MB) | ae3d, 350,000 lines of Aether, plus aephysics, 64,000 |
| Build | none: serve the folder | `./build.sh`, 38 s from clean |
| What ships | 89 files, 4.8 MB (game plus three.js) | one 11.8 MB binary, plus ae3d's `resources/` folder at run time |
| Memory | about 350 MB on top of a running browser | 485 MB resident on Vulkan, 565 MB on OpenGL |
| Frame rate | 30 fps in the app's embedded browser pane | Vulkan 109 to 120 fps; OpenGL about 25 |
| Asset files | none | none |
| Saves | the browser's local storage | a text file, `amberwick.save` |

How to read those numbers:

- **Lines.** The port is about a quarter of the original's hand-written size. Most of the gap is the engine: ae3d supplies weather, a day and night sky, creatures, menus, a synth and physics, where the original built each of those itself on top of three.js.
- **Memory is not like for like.** The browser figure is the tab's own process (258 MB) plus the growth in the browser's GPU process (95 MB); the JavaScript heap inside it was 52 MB. The browser itself is not counted. The port's figure is the whole program, and its peak footprint including graphics memory was 1.27 GB.
- **Frame rate is not like for like either.** The original was measured in an embedded browser pane at 1024 x 768, which may cap the rate; I did not measure it in Chrome or Safari. The port was measured at 1280 x 720.
- **OpenGL is slow in the port.** Six fields of shader-driven crops cost about 20 ms of CPU a frame on ae3d's OpenGL path ([`ENGINE_GAPS.md`](port-ae3d/ENGINE_GAPS.md) #3 and #4). Vulkan is the default.

## What is different in the port

- **Written from the brief, not translated.** [`PROMPT.md`](PROMPT.md) was the design target, and the JavaScript was used only for its numbers: prices, sizes, timings, positions. Every section of the prompt is in the game.
- **The engine's own feature for each job.** Rain and storms are `ae3d.weather`, the sky is `ae3d.skypalette`, the animals are `ae3d.creatures`, sound is `ae3d.synth`. The buildings are voxel models made with a small builder (`farm.vox`).
- **Builder style.** Modules read like descriptions: `vox.model(e, "Barn") { box(...) }`, `shelter.shelter(e, sky) { roof(...) }`, after Aether's [closures and builder DSL](https://github.com/aether-lang-dev/aether/blob/main/docs/closures-and-builder-dsl.md).
- **Aether only.** No C, no other language, no external library beyond the engine (and RexxAE, itself Aether, for the optional scripting), and no asset files: every mesh, texture and sound is made in code.
- **Two renderers.** Every step was checked by screenshot on both Vulkan and OpenGL; the pairs are in [`port-ae3d/shots/`](port-ae3d/shots/).
- **Tests.** The rules (prices, the sack, skills, orders, saves) are tested alone; the harvest, fishing, crows, weather, coop, dog and machines are tested headless against the engine. Each suite was shown to fail by breaking the code it covers. Suites run 45% of the farm's lines; with the scripted demo runs, 97%.
- **Not in the port:** it does not run in a browser. The barn's chimney smoke is left out (the barn has no chimney).
- **Still to do:** a hands-on pass over the feel of the swing, the driving and the fishing, and timing the game's pacing by hand.

### The builder style

The port was written to Aether's [closures and builder DSL](https://github.com/aether-lang-dev/aether/blob/main/docs/closures-and-builder-dsl.md) ideal: where code describes a thing, the call site should read like a description of it, with bare setters in a trailing block and no constructor noise or threaded parameters. How well it got there:

- **Best example: the demos.** [`farm/demos`](port-ae3d/src/farm/demos/module.ae#L57) holds all fifteen scripted demos as one table: `demo(7, "climbs into the tractor and drives it through the hens") { own_everything() tractor_at(...) stand(...) use_between(0.5, 0.7) drive_ahead(1.0) }`. The table is the demos and their documentation at once, and `AMBERWICK_DEMO=n` prints the chosen one's words.
- **Also met:**
  - [`farm/boot`](port-ae3d/src/farm/boot/module.ae): the farm built a stage a frame behind the loading screen, as a list of `stage("...") { }` blocks, and the day's sky as `key(16.0) { sun(...) fog(...) look(...) }` blocks.
  - [`farm/uses`](port-ae3d/src/farm/uses/module.ae): the trailer, stall, bed, jetty and bell, each an `action(...) { action_reach(5.5) action_hold(0.6) }`.
  - [`farm/yard`](port-ae3d/src/farm/yard/module.ae): the farmhouse, barn and shed as `vox.model(e, "Barn") { box(...) }`, and the roofs that keep the rain out as `shelter(e, sky) { roof(...) flat(...) }`.
  - [`farm/game`](port-ae3d/src/farm/game/module.ae): what the HUD offers this frame, said where it is decided: `game.offer(f) { keycap("E") action("Pick the pumpkin") worth("+$9") }`.
- **Not used, on purpose:** the rules (prices, the sack, skills, orders) and the frame's logic are plain functions over plain values, so the suites can drive them with no engine.
- **Short of the ideal:** the voxel buildings are long runs of `box(...)` calls with bare numbers, where named parts would read better; and twice a builder's verb was hidden by a function of the same name in the calling module (yard's `gable` over shelter's, a test's `sun` over the palette's), so two verbs were renamed.

What the port needed from the engine and the language and did not get is written up in [`ENGINE_GAPS.md`](port-ae3d/ENGINE_GAPS.md) (ten items, each worked around) and [`AETHER_GAPS.md`](port-ae3d/AETHER_GAPS.md) (two, both fixed in Aether v0.989.0). The phase-by-phase record is [`PROGRESS.md`](port-ae3d/PROGRESS.md).

## Build and run the port

You need Aether v0.989.0 or later on your `PATH` (last verified on v0.1010.0, ae3d 940dca81, RexxAE c444e0d), and on macOS:

```bash
brew install glfw molten-vk vulkan-loader
```

Then:

```bash
git clone --recursive https://github.com/paul-hammant/amberwick-farm-game.git
cd amberwick-farm-game/port-ae3d
./build.sh
AE3D_ROOT=ext/ae3d ./build/amberwick
```

ae3d is a submodule pinned at 50256be3; RexxAE is a second submodule, needed only for `farm-script`. Built and run on macOS only so far.

| | |
|---|---|
| `AE3D_API=opengl` | use OpenGL instead of Vulkan |
| `./run_tests.sh` | build and run every suite |
| `./run_script_tests.sh` | the Rexx programs in `tests/rexx`, each against a hidden game |
| `./shoot.sh name ENV=...` | a screenshot on both renderers |
| `./coverage.sh all` | line coverage by suites and demo runs |
| `AMBERWICK_ALL=1` | start with everything unlocked |
| `AMBERWICK_HOUR=17.5` | start at an hour |
| `AMBERWICK_WEATHER=rain` | or `storm`, `rainbow` |
| `AMBERWICK_POS=x,y,z`, `AMBERWICK_LOOK=x,y,z` | start somewhere, looking somewhere |
| `AMBERWICK_DEMO=n` | play scripted demo n |

## Steer it with Rexx

The farm can be driven from outside, a command at a time, by a Rexx program. The game polls a command directory (`AMBERWICK_COMMANDS`) and knows nothing of Rexx; a separate runner, `farm-script`, embeds [RexxAE](https://github.com/aether-lang-dev/RexxAE) (a Rexx engine written in Aether, the submodule `ext/rexxae`) and speaks to that queue. The farmer walks, swings, gathers, sells and buys as he does under the keyboard, so what is asked is seen done.

```bash
./build-script.sh
./script.sh --show scripts/first-sale.rexx
```

```rexx
ADDRESS FARM
"goto home run"
"swing 3"
"gather 5"
"goto trailer run"
"sell"
LET f = FARM()
IF f.money >= 2800 THEN DO
  "goto stall run"
  "buy tractor"
  IF RESULT = "no funds" THEN SAY DETAIL
END
```

Every command sets `RESULT` to its outcome in a word or two, `DETAIL` to a sentence, `COUNT` to a number, and `RC` to 0 when it was done.

| Command | Outcomes |
|---|---|
| `goto <place> [run]`, `goto <x> <z>` | `arrived`, `blocked`, `unknown place`. He finds his way round fences and through gates and doors (`ae3d.nav`). |
| `face <place>`, `turn <degrees>`, `walk <metres>` | `facing`, `arrived`, `blocked` |
| `swing [n]` | `cut` (COUNT plants), `cut nothing` |
| `gather [seconds]` | `gathered` (COUNT grain), `sack full`, `nothing to gather` |
| `sell` | `sold` (COUNT dollars), `not at the trailer`, `sack empty` |
| `buy <item>` | `bought`, `no funds`, `locked`, `owned`, `not at the stall`, `not at the sign`, `unknown item` |
| `use` | E held on what he faces: `used`, `nothing in reach` |
| `wait <seconds>`, `say <words>`, `view third`, `view first`, `quit` | |
| `hour <h>`, `weather <kind>`, `money <dollars>` | the debug start's levers |

Places: `trailer`, `stall`, `bed`, `jetty`, `bell`, `barn`, `house`, `shed`, `yard`, `tractor`, `combine`, `dog`, a field by its id (`home`, `barley`, `sunflower`, `corn`, `pumpkin`, `lavender`) and a field's sign (`barley-sign`).

Questions are functions and answer with objects:

| Function | Answers |
|---|---|
| `FARM()` | money, sack, capacity, sackValue, full, day, hour, clock, weather, x, z, on, field, level, cut, earned, offer, owns, fields |
| `NEAR()`, `MID()`, `FAR()`, `LOOK(band)` | what stands within 15 m, from 15 to 60 m, and beyond, nearest first: each with name, kind, metres, side (`ahead`, `left`, `right`, `behind`), degrees, x, z and a note (`for sale $1,200`, `72% standing`) |
| `SHOP()` | each row's id, name, price, and whether it can be bought |
| `FIELD(id)` | owned, price, the share standing, its corners |

To steer a running window by hand, one line at a time:

```bash
./script.sh --live
```

```bash
./build/farm-script build/commands -e 'ADDRESS FARM; "goto stall"; SAY RESULT'
```

Not steered yet: driving the machines, fishing, the animals and the menus. `use` will climb into a machine, but nothing drives it.

## Licence

The original repo has no licence file, so the game's design and JavaScript remain Code Bear's. The vendored three.js is MIT (`vendor/LICENSE`); ae3d carries its own licence in the submodule.

