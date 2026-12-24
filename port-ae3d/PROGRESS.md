# Amberwick Farm on ae3d: progress

The port of the three.js game in `../src` (brief: `../PROMPT.md`) to ae3d,
pinned as the submodule `ext/ae3d` at 50256be3.

Build and look:

    ae build src/main.ae -o build/amberwick
    AE3D_ROOT=ext/ae3d ./build/amberwick
    ./shoot.sh <name> [ENV=value ...]     # shots/<name>-vk.png and -gl.png

Debug start: `AMBERWICK_ALL=1` (everything unlocked, lots of money),
`AMBERWICK_HOUR`, `AMBERWICK_POS=x,y,z`, `AMBERWICK_LOOK=x,y,z`,
`AMBERWICK_WEATHER`.

## Phase 1: skeleton (done)

- aether.toml as in ae3d's "ae3d as a dependency".
- A window, the golden sky palette at 17:30, a sun, distance haze, a ground
  plane, the engine's fly camera.
- Shots: shots/p1-skeleton-{vk,gl}.png, identical between renderers.
- Doesn't: the ground reads brown under the golden grade (phase 2 replaces it).

## Phase 2: the valley (done)

- `farm.land`: the original's `groundAt` (hills past 165 m, far hills, the
  lavender ridge, the mill hill, the pond's bowl, the stream's channel, the
  jetty footing, eight flat pads with graded banks) as one height field
  collider, 801 x 801 points 2.5 m apart, drawn from the same heights.
- Ground colours painted into a 2048 x 2048 picture (`ae3d.picture`) from the
  original's GROUND palette: grass patches, dry drifts, the yard's dirt, field
  soil, hill greens, wet mud at the pond and stream. A texture, not vertex
  colours, because vertex colours are Vulkan-only in ae3d (rendering.md #1126).
- `farm.vox`: the original's Vox, as a trailing-block builder
  (`vox.model(e, "Barn") { box(...) cyl_x(...) }`): every box an instance of
  one cube (or cylinder) with its own transform and colour, one draw a model.
- `farm.yard`: farmhouse (with its inside), red barn (battens, open doors,
  hayloft), tool shed, trailer, shop stall, well, coop and run, doghouse,
  yard lamp, hay bales, laundry line posts, the yard fence and every field's
  fence with its gate gap, the cow pasture's fence.
- `farm.lanes`: the six lanes as two-track ribbons, the footpath to the home
  field, the pressed tracks from the east gate to the trailer and the barn.
- A palette of my own (`day_palette` in main.ae) with keys at 6.5, 12, 16,
  19 and 22.5; 15.5 by default, exposure +0.6; height fog; cloud shadows.
- Shots: shots/p2-spawn, p2-yard, p2-lane, p2-over (-vk and -gl); the two
  renderers agree.
- Not yet: trees, hedges, stone walls, wildflower strips, short grass near
  the player, the pond's water and reeds, the windmill and windpump, the far
  village, the FOR SALE signs and gates, the laundry cloths, chimney smoke.
  These go in with the phases that bring them to life (7 to 9) or in a
  set-dressing pass before phase 10.

## Phase 3: the wheat (done)

- `farm.crophooks`: the crops' lit hooks (after the original's crop shader by
  way of ae3d's examples/lib/wheat): the clump bent from its foot by the
  world's wind (`HookVertex.wind`), a gust's crest rolling across the field
  with a warm sheen on the heads, and away from the world's pushers; coloured
  by ripeness (green shoots to deep gold), dark at the foot, a tone of each
  clump's own, a stubble when cut, and a golden ear (1 in 400) gold and
  glowing. Instance data: x ripeness (2 = golden), y growth, z cut.
- `src/cropspirv_gen.ae` writes `farm.cropspirv`, the Vulkan SPIR-V. Run it
  after changing the hooks.
- `farm.crops`: the home field, 7,200 clumps on the original's rows (0.55 m
  along, 0.75 m between, jittered); the near clump seven stalks with ears,
  awns and two leaves; cheaper shapes past 28 m and 70 m (instance LODs).
  The ground under a field is dry straw (the original's floor sheet).
- The player's pusher parts the wheat; it stands again over 1.5 s.
- Frame rate (1280x720, field in view): Vulkan 120 fps (vsync cap; shadows
  3.5 ms, scene 3.2 ms); OpenGL 57 fps (CPU 20 ms, see ENGINE_GAPS.md 3).
- ENGINE_GAPS.md 1: the engine's `pushed_lean_at` took the field from 112 to
  16 fps; the sum is inline in the hook.
- Shots: shots/p3-field, p3-wide, p3-inside (-vk and -gl).
- Debug switches: AMBERWICK_SKIP=crops,yard,lanes; AMBERWICK_CROP_HOOKS=0,
  AMBERWICK_CROP_LODS=0, AMBERWICK_CROP_SHADOWS=0, AMBERWICK_SHEEN.
- Not yet: the other five crops (phase 5 with buying fields).

## Phase 4: the core loop (done, pending a hands-on feel pass)

- `farm.player`: a character controller on the height field, stopped by the
  yard's walls and fences (`vox` solids: walls, footprints, fence rails);
  mouse look (a click locks it, Escape lets go; the arrow keys turn too),
  W/A/S/D where the eyes look, Shift runs (8 m/s), Space jumps (~1 m); its
  pusher parts the wheat.
- `farm.scythe`: the scythe on `ae3d.viewmodel`, lower right, swaying,
  bobbing and dipping; a swing is wind-up, stroke, back (0.42 s), the cut at
  44% with a small dip.
- `farm.harvest`: the swing asks the field's model (`overlap.model` with
  `overlap.cone`) and cuts the ripe standing clumps whose feet are in the
  arc (2.3 m, +-0.9 rad: about 14 plants a swing); their instance data set
  to stubble, ranges only. Bits fly along the arc (GPU particles, 200,000
  slots, landing and lying, fading). Loose grain lies as instanced specks
  (6,000) until gathered; gathering (right button) takes those within
  3.2 m of the aim and the feet at 60 a second, streaming into the sack (a
  second emitter pulled by an attractor). Cut clumps are stubble 12 s,
  then green shoots that ripen to gold over 210 s (golden ears again 1 in
  400).
- Selling: an `ae3d.usable` action at the trailer ("E Sell grain +$312"),
  the money counting up, coin ticks, the pour.
- `farm.sound` (`ae3d.synth`): wind bed, swoosh, crunch (lower for more
  plants), rising gather pops, FM coin ticks and chimes, the pour.
- `farm.gamehud` (`ae3d.hudvg`): money panel and sack bar (flashing when
  full), prompt pill, big-swing count, toasts, centre dot.
- `farm.rules` + tests/test_rules.ae (30 checks): prices, sack capacity,
  selling, XP and levels, regrowth, money text. `./run_tests.sh` runs them.
- Controls fixed after the first hands-on try: A/D did nothing (the engine's
  own `strafe` action binds D/A the other way, and binding into the same name
  cancelled them; the farmer's actions are now `foot_*`), the arrow keys turned
  the wrong way, right-click gathering needed the mouse locked. A pill now says
  "RMB Hold to gather the grain" whenever loose grain lies nearby. Shot:
  shots/p4-hint.
- Demos: `AMBERWICK_DEMO=1` cuts and gathers on its own, `=2` sells a full
  sack at the trailer. Shots: shots/p4-demo, p4-swing, p4-sell, p4-regrow.
- To check by hand: the feel of the swing, the mouse look, the sounds
  (heard by no one yet: the Mac's volume was down).

## Phase 5: progression (done)

- `farm.rules` now holds the original's tables as data (data.js): 25 shop
  items with their prerequisites, 13 skills (three branches of three and
  four combos), 14 journal goals, 12 milestones, the six fields and their
  crops' prices and regrowth times. What a skill or an upgrade does is a
  function of the ledger: blade reach, arc, swing time (Rhythm stacks,
  Momentum), gather radius, Magnetic Grain, Swift Harvest, Golden Touch,
  prices, sack capacity (bigger sack, cart, Deep Pockets), fertilizer.
  tests/test_progress.ae (53 checks), proved by breaking the cart's capacity
  and the prerequisite check and watching four checks fail.
- Six fields, each its own crop and its own clump (farm.crops): wheat,
  barley (paler, whiskers), sunflowers (tall stem, big leaves, dark disc,
  yellow petals), corn (tall, long leaves, tassel, a cob), pumpkins (ribbed
  orange fruit on vine leaves) and lavender (grey-green bushes, violet
  spikes). One compiled shader serves them all: the hooks gained a leaf and
  an accent colour and read which part of the plant a vertex is from its u
  (stalk, leaf, accent, head), which both renderers carry. Four shapes a
  crop by distance, the last a crossed card.
- Fields not owned stand ripe behind a FOR SALE sign (farm.fieldsigns: the
  words are world text on the board). Hold E at the sign to buy; the sign
  comes down with a sparkle. A swing into a field not owned names its price.
  Pumpkins are picked with E, not cut.
- The shop at the stall, the skill tree (Tab) and the journal (J) are the
  engine's menus with rows the game draws (farm.screens).
- HUD: level and XP bar, a pulsing skill-point badge, the next-goal chip
  ("Bigger Sack - $180 more", gold when it can be bought), the field you
  stand in with how much of it stands ripe, milestone banners, journal
  rewards as toasts.
- Shadows reach 160 m from the camera (they had been fitted to the whole
  valley).
- Shots: shots/p5-fields (all six from above), p5-sunflower, p5-corn,
  p5-pumpkin, p5-lavender, p5-barley, p5-sign, p5-bought, p5-shop, p5-skills.
- Demos: `AMBERWICK_DEMO=3` opens the shop, `=4` the skill tree, `=5` the
  journal, `=6` buys the field whose sign is in front ($1,500 to spend).
- Frame rate, all six fields: Vulkan 106-120 fps; OpenGL 25 fps in the yard
  and 38 from above (ENGINE_GAPS.md 4).

## Set dressing (done)

- `farm.nature`, after src/world/nature.js: 190 trees over the valley
  (round oaks of five leaf chunks with a root flare, white birches with dark
  rings, tall poplars) kept off the fields, yard, lanes, pond, stream,
  pasture and the mill; the poplar row along lane A; hedges along five field
  edges; the dry stone wall round the pumpkins; hedgerows patchworking the
  hills on a 95 m grid out to 780 m; 260 cheap trees on the skyline;
  wildflower drifts (red, blue, white, yellow heads on stems) along every
  field edge, hidden past 90 m.
- `farm.scenery`, after mills.js, props.js, water.js: the windmill on the
  north-east hill (brick tower, cap, tail vane, four slatted sails turning
  into the wind, faster in a gust); the windpump whose 18-slat fan spins and
  whose rod pumps; the far village at (-330, 400), 34 houses and a church
  with a spire; the Big Harvest bell's frame on the north-west ridge; the
  pond (ae3d.water with ripples and wakes, 76 m), the plank jetty on posts,
  reeds round the shore, lily pads.
- `farm.vox` gained `keep()`: a model whose parts are kept and placed afresh
  about a moving pivot by `vox.place` (an instance's transform is its whole
  transform, so moving the model moves nothing).
- The valley's wind now blows toward the north-east, from the yard to the
  mill, so the sails face the farm (a mill heads into the wind).
- Shots: shots/d-valley, d-windmill, d-pond, d-village.
- Vulkan 120 fps in the yard; OpenGL 25 (unchanged, ENGINE_GAPS.md 4).

## Phase 6: machines (done)

- `farm.machines`: the tractor and the combine are cars of `ae3d.vehicle`
  in the engine's loop (`ae3d.car`): a dynamic chassis on the physics
  heightfield, four sprung wheels (the GT's corners moved to where a
  tractor's small front and big rear wheels are), an engine and gears, a
  governor holding a farm pace (7 m/s, 9.8 with the Tractor Engine; the
  combine 5.2), S from rest is reverse, Space brakes. The fixed step is
  240 Hz. The voxel bodies are kept parts placed on the chassis every frame.
- The tractor: red, a glazed cab with a roof light, an exhaust stack, a
  front cutter (3 m, 5 m with the Wide Cutter) and a towed trailer whose
  heap rises as it fills (6,000; 12,000). Without the Grain Hopper half of
  what it cuts falls loose; with it, everything is kept and the trailer
  empties itself when parked by the farm trailer.
- The combine: green, a 6 m yellow header (9 m) with a turning reel, a high
  glazed cab, a tank whose heap shows (18,000; 30,000), straw rows laid
  behind (a ribbon following its chute), and an unloading arm that swings
  out over the trailer and pours.
- Both cut with an `overlap.box` across their front, bend the crop with a
  pusher, are heard (a synth diesel, pitch and throat with the load).
- E at a machine climbs in; E climbs down beside the cab; E by the farm
  trailer with a load unloads and sells it. V: chase camera (smoothed, slid
  in front of anything solid between it and the machine), cab view, high
  camera. HUD: the trailer's or tank's load bar.
- Demos: `AMBERWICK_DEMO=7` climbs into the machine in front and drives
  ahead; `=8` loads the combine's tank and unloads it at the trailer; `=15`
  drives the tractor a little way and climbs down (climbing down crashed
  the game until 2026-12-16: the cab's frame went on with no machine).
  `AMBERWICK_TRACTOR`, `_COMBINE`, `_COMBINE_YAW` place them;
  `AMBERWICK_DRIVE_LOG=1` prints the drive.
- Shots: shots/m-tractor (mowing the home field), m-parked, m-unload,
  m-driving15, m-climbed-down.
- To check by hand: the driving feel; the engine's sound.

## Phase 7: life (done)

- `farm.life`: every kind a flock of `ae3d.creatures`, steered by its
  behaviours and animated by its parts (heads that nod to graze, legs that
  stride in pairs, wings, wagging and swaying tails), voxel-block bodies.
  - Ten hens peck about the yard and scatter from the farmer (his pusher);
    every 30-60 s one lays an egg that twinkles; walk over it to take it
    (eggs sell at the trailer, $25).
  - Five cows, Daisy, Clover, Mabel, Rosie and Bella, graze the pasture;
    hold E to milk one, once a day ($90).
  - Biscuit the dog trots to the farmer's heel, stops when he stops, wags
    slower and slower as he stands; E pets him (a bark, a hard wag).
  - 24 sheep on the west slope, seven ducks paddling the pond, four horses in
    a new paddock north-east of the barley, a cat asleep on a bale.
  - Crows: every few minutes a flock flies in, comes down in an owned field
    and eats patches of it (stubbled, no grain), five more circling over
    them; the farmer within 10 m or a machine within 16 m sends them off;
    the Scarecrow (bought; stands in the home field) turns them away first.
  - Butterflies over the home field's edge, rabbits at the field edges that
    bolt from the camera, a flock of birds crossing high, a fish jumping in
    the pond now and then with rings (ae3d.wakes).
  - Beehives (bought): three skeps by the sunflowers, bees about them and
    the flowers, honey to six jars (a jar a 90 s, slower in rain); E takes it.
- Sounds: clucks near the coop, moos near the pasture, caws when the crows
  are down, a bark, all synthesised.
- The goods ride in the sack and sell at the trailer with the grain.
- Debug: `AMBERWICK_CROWS=1` (a flock overhead, coming down at once),
  `AMBERWICK_LIFE_LOG=1`, `AMBERWICK_SKIP=life`.
- The scythe is drawn at the camera's own lens: the view-model's foreground
  lens hid distant creatures (ENGINE_GAPS.md 5, with an open case).
- Shots: shots/l-yard (hens, dog), l-cows, l-horses, l-pond (ducks), l-crows.

## Phase 8: weather and time (done)

- `farm.daytime`: the clock runs (six to eight in fifteen minutes, the night
  in two, the original's CLOCK), a day counter past midnight, the sky's look
  from the palette by the hour (it wraps through the night key to dawn).
  T jumps to the next of morning, noon, golden hour, sunset and night.
  `AMBERWICK_HOUR` holds the hour.
- Night: the farmhouse's windows glow, the yard lamp and the coop's lamp
  are lit (point lights), a lantern at the farmer's hip (and in the cab),
  fireflies over the home field, a shooting star every 12-37 s across a
  clear night sky.
- Sleep: E at the farmhouse bed after six in the evening fades to black,
  grows every field back, wakes at 06:30 the next day with a morning report
  of what yesterday made (banners now carry their own heading).
- Showers every four to seven minutes (`ae3d.weather`): rain eased in and
  out, one in three a storm with lightning and a thunder roll after each
  flash; the rain's hiss, muffled indoors. (Until 2026-12-16 the weather
  was set afresh every frame, which scattered the drops anew, so they never
  fell, and cut each flash to one frame, so the thunder never came; it is
  set now only when the rain has changed, and the hour's sun dimmed under
  the cloud in between. And the hour's palette was laid after the weather
  each frame, so its tint, its haze and its full sun painted over the
  storm: the sky stayed blue and the farm bright. The day now lays the
  palette first and the weather's sky, kept from when it was last set,
  over it.) Crops and honey grow by the rain
  (2.5 times, and slower). A shower ending by day leaves a seven-band
  rainbow east-north-east, opposite the low sun, for a minute or two.
- HUD: the day and the hour beside the level.
- Debug: `AMBERWICK_WEATHER=rain`, `storm`, `rainbow`; `AMBERWICK_DEMO=9`
  goes to bed (stand in front of it).
- Shots: shots/w-night, w-fireflies, w-rain (a storm), w-rainbow, w-morning,
  w-storm-falling, w-shower (a plain shower, a lighter grey), w-shed-dry and
  w-barn-dry (a storm seen from under the roofs).
- No rain under a roof (`farm.shelter`, 2026-12-16): the engine's drops fell
  through every roof, so it rained in the shed, the house and the barn.
  farm.yard lays its four roofs (the house, the barn, the shed, the stall's
  awning) in a trailing block; in the engine's pose phase, after the weather
  has stepped, a drop under one goes under the floor until the weather's
  wrap brings it back over the top (ENGINE_GAPS.md #10).

## Phase 9: the rest (done)

- The miller's orders (`farm.rules`): each morning from 07:00 the miller
  asks for grain, seeds, pumpkins or eggs (whatever the farm can make), sized
  by level (210 grain, 53 seeds, 35 pumpkins or 13 eggs at level 1), due by
  18:00 + level/4 (never after 22:00); filled at the trailer in time it pays a
  25-60% bonus on top of the sale (+25% with Miller's Friend); late, it goes.
  A chip on the HUD keeps count.
- Saves (`farm.savegame` + `ae3d.persist`): the slot `amberwick.save` holds
  the scene and, as its game fields, the farm: the ledger, the clumps cut and
  how long ago, the machines where they were with their loads, the farmer
  where he stood, the hour, the cows milked, the honey. Saved every 30 s, on
  "Save now", and on quitting; Continue (the title, or
  `AMBERWICK_CONTINUE=1`) reads it back. tests/test_orders_saves.ae: 39
  checks, a save round-tripped through its text.
- Fishing (`farm.fishing`): with the rod, E at the jetty's end; click to cast,
  wait for the bobber to go under, click fast, then stop the sliding marker in
  the green zone. Perch, trout, carp and the rare golden koi (a tiny zone, a
  fast marker); "too early" and "it got away". Bites come sooner in rain.
- The Big Harvest bell (`farm.finale`): E at it, held a second, cuts every
  ripe owned field at once with a great fall of bits over each.
- The Harvest Crown: the crown comes down onto the barn's roof, fireworks go
  up over the barn for 40 s, a screen of the farm's numbers ("Keep
  playing"), and the village lets off fireworks every evening after.
- The minimap (`farm.minimap`): round, north up, the fields in their crops'
  colours (faded for sale), the yard, the pasture, the paddock, the pond, the
  buildings, the eggs, the crows when down, the dog, the machines and the
  farmer's arrow.
- The title (New Game, Continue, How to play, Quit), the pause menu (Esc when
  the mouse is free: Resume, Settings, How to play, Save now, Save and quit),
  the settings (volume, music, mouse sensitivity, quality High/Low, frame
  rate), how to play.
- Photo mode (P: no HUD, no tool), the music loop (M), the tutorial's five
  steps (out to the wheat, a cut, the sack, a sale, the tractor; each gives
  way after 90 s).
- Demos: 10 the title, 11 the pause menu, 12 fishes (and, since
  2026-12-16, reels in with the marker in the green: a perch at 5 s), 13
  rings the bell, 14 buys the crown. `AMBERWICK_USE_LOG=1` prints what the eye is on.
- Shots: shots/r-title, r-pause, r-fishing, r-catch, r-continue, r-bell, r-crown.

## Phase 10: polish (done, with what is left listed below)

- The third-person view (V on foot) with the voxel farmer: straw hat, check
  shirt, overalls, the sack on his hip; legs striding, the scythe arm
  swinging with the swing, bending to gather; seated in the tractor's and
  the combine's cabs in their chase and high views. Five camera views: first
  person, third person, chase, cab, high.
- Footsteps at the walker's pace, birdsong by day, crickets by night; hens
  home to the coop after dark, butterflies resting; softer fireflies.
- The combine's straw rows laid run by run at its chute (a ribbon following a
  marker had drawn a stray triangle across the sky).
- The day's hours lined up with the engine's sun (up six to six): the
  sunset look at 17:36, full night from 19:12, bed from half past five.
- Final shots, both renderers, the same view at four hours: shots/f-golden
  (16:30), f-noon, f-sunset (17:36), f-night (22:00); and the third-person
  farmer (shots/t-third), the tractor with the farmer in the cab
  (m-tractor), the combine (m-combine).
- Frame rate with everything in: Vulkan 109-120 fps; OpenGL about 25
  (ENGINE_GAPS.md 4).

### PROMPT.md, section by section

Done means in the game and seen on both renderers; partial says what is
missing.

1. The feeling: done (late-summer valley, barn, lit farmhouse, the dog,
   the farm growing as money comes).
2. The core loop: done (cut with swoosh, crunch, dip and count; gather with
   the rising pop; sell with the pour and the coins; grow; repeat; golden
   ears at 1 in 400, worth 10x, with a chime).
3. The farm and the world: done (one open world, rolling hills and hedged
   patchwork to a hazy horizon; farmhouse to walk into with bed, table,
   stove and lamp; barn, shed, trailer, stall, well, coop, doghouse, bales,
   fences, yard lamp; six fields joined by two-track lanes, bought at FOR
   SALE signs; the pond with reeds, lily pads, jumping fish and the jetty;
   the windmill and the windpump turning in the gusts; the far village;
   birches, oaks, poplar rows, hedges, dry stone walls, wildflower drifts).
   Since done (farm.meadow, farm.dressing): short grass near the farmer
   (ae3d.grass, kept off the fields, yard, pond and wheel tracks, fading out
   by 26 m, off on Low); a gate in all 13 fence gaps (the yard's and the
   pasture's swing open within 9 m, a field's when it is bought); five cloths
   on the laundry line (moved west of the house: the original's ran through
   the tool shed); the farmhouse chimney's smoke drifting downwind; the barn's
   weather vane. The original's barn smoke (no chimney there) is left out.
4. Crops: done (28,400 clumps over six fields, instanced, wind and gust
   sheen in the vertex hook, bending from the farmer and the machines,
   clean cuts, green-to-gold regrowth, four cheaper shapes by distance, each
   crop its own shape and colour, GPU particles for the bits).
5. Tools and machines: done (the scythe and its upgrades and the Golden
   Scythe's numbers; bigger sack and cart; the tractor with its cutter,
   trailer, hopper, wide cutter, bigger trailer and engine; the combine with
   reel, header, tank, straw rows and unloading arm; the Big Harvest bell).
   Since done: the swoosh behind the blade (the original's warm additive
   streak, held in the hand so it turns with the blade), gold and brighter
   with the Golden Scythe; animals step out of a working machine's way (the
   tractor 4.2 m while it cuts, the combine 4.5 m while it moves, not on
   Low): pushed out at once, the dog set just outside, then fleeing the
   machine's pusher through ae3d.creatures. `AMBERWICK_DODGE_LOG=1` prints
   the nearest hen and the dog. Animals are not cut.
6. Cameras and controls: done (five views, V switches; mouse look with and
   without the lock; every key in the brief; prompt pills with the key, the
   action and the price; the camera choice is saved).
7. Life: done (ten hens that scatter and lay eggs; five named cows milked
   once a day; Biscuit the dog who follows, stops, wags and is petted;
   sheep, ducks, horses, a cat; crows that raid the fields, chased by the
   farmer or a machine, turned away by the scarecrow; butterflies, rabbits,
   bird flocks, jumping fish, fireflies; beehives filling with honey).
   Since done: at dusk the hens make for the coop's door and go in, held at
   their roosts overnight (any still out after 40 s are put in); the pop-hole
   door slides down once all are in and up in the morning, when they come out
   one at a time. The original never had this (its door is a dark box and the
   hens roost in the run); PROMPT.md asks for it. `AMBERWICK_COOP_LOG=1`
   prints how many are in. The dog's habits, in the original's order:
   petted; waiting at the farmhouse door while the farmer is inside (put out
   on the step if he followed him in); lying asleep by his doghouse at night;
   running beside the machine (clear of its dodge reach while it cuts);
   chasing the hen nearest the farmer every 20-45 s, then 28-70 s, with a
   bark, the hens scattering from 5 m when he reaches her; napping; sitting;
   following; put a step behind the farmer if he falls 14 m back. The hens
   keep 2 m clear of his pusher always. Biscuit keeps the port's name (the
   original's is Bramble). `AMBERWICK_DOG_LOG=1` prints what he is doing.
   The cows lift their heads and turn them to look at the farmer within
   12 m (held to 1.25 rad, the short way round: the original turned some the
   wrong way); he bumps into a cow and slides round her (a kinematic capsule
   on her, which his character controller is stopped by) rather than walking
   through. Dust and pollen motes (farm.motes): about 110 warm specks added
   to the frame within 10 m of the farmer, by good daylight only, not in
   rain or on Low, brighter with the sun low.
8. Weather, time and sky: done (the running day and night, T for the time,
   lit windows, the lamps and the lantern, fireflies, shooting stars, sleep
   with the morning report, showers and storms with thunder, growth and bites
   in rain, the rain muffled indoors, the rainbow, cloud shadows).
9. Beyond cutting: done (fishing with its four fish, too early and got away;
   the miller's orders; the journal's 14 goals; 12 milestones; the next-goal
   chip).
10. Progression and economy: done (prices by crop and good; the skill tree
    with combos; the full shop; the Harvest Crown with the win screen,
    fireworks, the crown on the barn and the village's evening fireworks;
    `AMBERWICK_ALL` for the debug start). Pacing follows the original's
    prices; it has not been timed by hand.
11. Look: done at golden hour (low sun, long soft shadows, warm haze, voxel
    style with colour variation per box). Contact darkening where props and
    animals meet the ground: the engine's own screen-space occlusion (radius
    0.6 m, strength 1.3; a bale's foot goes from 126 to 87 of 255), where the
    original hand-laid dark pads under each prop. A longer radius greyed the
    cows' flat sides with grain, so it is short. Off on Low (the engine's
    preset); `AMBERWICK_SSAO=0` leaves it out.
12. Sound: done (all synthesised: wind, birdsong, crickets, footsteps,
    swoosh, crunch, gather pops, pour, coins, chimes, the diesel, clucks,
    moos, a bark, caws, rain, thunder, a calm music loop on M; since: the
    sheep's baa and the ducks' quack with the original's glides and gaps,
    heard within 70 m; the combine's reel with its speed; the fireworks'
    whistle, boom and crackle, the village's fainter). Nobody has heard any
    of it through a speaker yet (the Mac's volume was down); test_sounds
    renders the new ones offline and measures them, and leaves them in
    build/sounds/*.wav to listen to.
13. UI: done (title with New Game and Continue, how to play, pause, settings
    with volume, music, sensitivity, quality and frame rate; money, sack bar,
    field and %, next-goal chip, skill points, machine bar, time; round
    minimap; photo mode; tutorial hints; saves every 30 s and on quitting,
    Continue); a loading screen, since: the farm is built a part a frame (the
    land and yard, the lanes and trees, the scenery, the grass and dressing,
    each field, the farmer and the day, the machines and animals) behind the
    original's screen (a dusk sky, the wheat sheaf, the title, a bar that
    follows the real build and its percent, the original's flavour lines,
    farm.loading). Quality Low, since: the engine's own LOW preset (no bloom,
    occlusion, fog volumes or MSAA, a 0.75 render), shadows 80 m out, the
    crops' cheaper shapes at 0.65 of the distance (the original's 18/42 m
    against 28/70), and no short grass, cloud shadows, chimney smoke, motes or
    machine dodging, half the cut bits. `AMBERWICK_LOW=1` starts on Low.
14. Technical rules (as they apply to the port): Aether and ae3d only, no
    asset files, a debug start through the environment (`farm.debug`), and
    std.spec suites at every level from the rules alone to the engine's seams
    (see Tests below), each shown to fail when what it holds breaks. Built
    with Aether v0.989.0.

## Fixes from play (2026-12-15)

- After New Game every menu closed itself a frame after it opened (the shop
  flickered while E was held, so nothing could be bought). The engine clears
  a menu's clicked flags only while it is open; the title was closed on the
  frame New Game was clicked, so New Game stayed clicked and closed every
  menu opened after it. The screens now act on a menu's clicks only while it
  is the one on top. Reproduced through the agent channel before and after.
- Right-click stepped the time of day: the engine binds its own "look" to the
  right button, and the T key's action had the same name. Renamed "daylook".
- AMBERWICK_MONEY=n starts a new farm with n dollars.

- On OpenGL the hens were not drawn, nor the cows from inside their pasture,
  and the horses showed as one dark triangle across the sky from the yard:
  the farm added each flock's models to the world before ae3d.creatures made
  them instanced, which the OpenGL renderer does not pick up
  (ENGINE_GAPS.md #8). They are added after now, and the scythe has its own
  lens back (#5 was this). `AMBERWICK_HIDE=hens,...` hides kinds of animal.

## Tests (2026-12-15)

Every suite in tests/ is a `std.spec` suite; `./run_tests.sh` builds and runs
them all and stops, non-zero, at the first that fails to build or fails a case
(it used to pipe through `tail`, which lost the status). Helpers std.spec
lacked were in tests/lib/farmtest until Aether v0.989.0 added `spec.assert_near`
and optional messages (AETHER_GAPS.md #1, #2); the suites use those now.

| Suite | Level | What it holds |
|---|---|---|
| test_rules (30) | the rules alone | prices, the sack, selling, XP, regrowth, money text |
| test_progress (53) | the rules alone | shop, skills, fields, goals, milestones, next goal |
| test_orders_saves (41) | rules + save text | the miller's orders, a save round-tripped, the camera choice in it and an older save without it |
| test_controls (32) | farm over ae3d.input, headless | no farm action shares an engine action's name; keys and buttons read back as bound |
| test_screens (6) | farm.screens over ae3d.menu, headless | title, New Game, then the shop stays open and buys |
| test_signs (9) | farm.fieldsigns over ae3d.usable, headless | which sign is in focus from where, the 0.6 s hold, a bought field's sign gone |
| test_dressing (8) | farm.dressing, headless | which gates open: the yard's within 9 m, a field's when bought |
| test_scythe (17) | farm.scythe over ae3d.viewmodel, headless | the swoosh: hidden at rest, shown through the stroke, faded after; brightest at the blade; gold and brighter with the Golden Scythe |
| test_dodge (17) | farm.machines + farm.life over ae3d.creatures, no engine | each machine's reach from what it is doing; who is pushed out how far; how far each kind flees; nothing fled once it stops |
| test_coop (18) | farm.life + farm.dressing over ae3d.creatures, headless | in at the door at dusk, the late ones put in, the door shut only once all are in, nothing laid from inside, out one at a time once the door is up; the door sliding |
| test_dog (23) | farm.life over ae3d.creatures, headless | the order of his habits; the chase (not at night, not with the farmer still, not a hen in the coop, the bark, how long, the scatter, the next one, a ride ends it); out of the house, settling at his bed and staying, catching up |
| test_cows (9) | farm.life over ae3d.creatures, no engine | which way a head turns (held, the short way round); a cow looking while he is near, not when far, looking away when he goes |
| test_motes (8) | farm.motes, alone | when the motes show (daylight, rain, Low) and how bright |
| test_quality (6) | farm.harvest, farm.dressing, farm.motes, headless | Low's half of the bits, no chimney smoke, no motes |
| test_sounds (16) | farm.sound over ae3d.synth, rendered offline; farm.life's call gaps | loudness with distance; each new voice sounds, ends when it should, fainter far off; the reel stops with the combine; the village's fireworks fainter; the calls' least gaps |
| test_loading (5) | farm.loading, alone | the flavour line by how far the build has got |
| test_demos (17) | farm.demos, alone | the chosen demo's block fills the plan and no other's; each demo's start; demo 12 reels in only in the green; the player's input where the demo says nothing |
| test_harvest (36) | farm.harvest on real fields (farm.crops) over ae3d.overlap, headless | a swing cuts the ripe wheat in its arc and no more, the grain lies, gathering takes it (no more than asked, no more than fits), a field not bought is not cut but named, stubble then shoot then gold, golden ears into golden grain, the bell cuts every owned field and no other, a machine keeps or drops, a pumpkin picked only once its field is bought and never cut |
| test_fishing (35) | farm.fishing, headless | the cast (how far, which way, on the water), rain's sooner bites, too early, the bite's 0.8 s, the green's width, the marker there and back, landed into the sack and said, missed, the 8 s reel, perch over trout over carp, the koi about one in thirty and counted, the rod put away |
| test_crows (29) | farm.life's crows on real fields, headless | only to an owned field with a crop (not one for sale, not pumpkins), into its middle half, down within 8 m, eating at once and every 0.6 s, three clumps a bite, only under them, to regrowing stubble and no grain; off at the farmer within 10 m, a machine within 16 m, of their own accord after 90 s; the Scarecrow at 60 m; gone at 250 m or 30 s, back in 150-270 s |
| test_showers (32) | farm.daytime over ae3d.weather, headless | when a shower comes and how long, eased in and out, a plain shower at 0.75, the sun dimmed, the drops falling, a rainbow after one by day (not while it rains, not at night, gone after 100 s), the storm over 0.6, flashes of three frames, thunder after each within 0.6-2 s, AMBERWICK_WEATHER; under the game's palette the storm's grey sky, dark short haze, full cloud and dimmed sun win over the hour's, and the hour's sky comes back after |
| test_shelter (20) | farm.shelter over ae3d.weather, headless | which points are under the farm's roofs (inside each, out of the shed's open side, over and under the ridge, under the eaves' overhang and past it, under the ground); three seconds of a storm round an eye in the shed: drops come in under the roofs every frame and none is left there, while it pours just outside |
| test_climb_down (14) | farm.machines + farm.demos, headless with physics | where he steps down (the machine's left, on the ground, turned or not, off the combine), facing the machine's way, the machine parked; demo 15 climbs down once, at 4 s |
| test_uses (26) | farm.uses over ae3d.usable, headless | the trailer, stall, bed, jetty and bell: reach from where, tap or hold (bed 0.6 s, bell 1 s, once per press), the bell and rod only once bought and the rod not while fishing, which use it was, the bed's hours |

Each new suite was shown to fail: the controls with "look" and "strafe" bound
again, the screens against the code before the menu fix, the signs with no
hold, a longer reach and a sign left standing; the uses with eight faults
(the bed's and bell's holds, the stall's and trailer's reach, the bell and the
rod's switches, which, the bed's hour); the rule suites with the bigger
sack's capacity changed; the gates with a longer reach, a field gate always
open and the field index off by one; the swoosh with the gold ignored, left
showing when the scythe is put away, and never fading. The dodge with the
cows shoved like hens, the dog left inside, the tractor's driver ignored and
the flee never switched off. The harvest with nine faults (cutting fields
not bought, no grain lying, gathering past its limit or into a full sack,
no stubble time, the bell cutting every field, the cutter dropping what it
should keep, picking from a field not bought, golden ears not counted). The coop with no late cut-off, the door shut at
dusk, the hens out before the door is up, laying from inside, and the door
never moving. The dog chasing at night, chasing hens in the
coop, sleeping before waiting at the door, never scattering the hens and
never catching up; and it found a real fault (held at the door when he
went from waiting to sleeping).

The four suites of 2026-12-16 with 33 faults, all caught (four only after
their cases were tightened: the green's width, the bite's 0.8 s, the koi's
share, the rainbow while it still rains). Writing them found two real
faults: the weather set every frame (no thunder, rain that never fell) and
climbing down crashing the game.

The fixed places to use moved out of main.ae into farm.uses for this; the
machines' prompts stay with the machines in main.ae.

## The frame, by module (2026-12-15)

main.ae was 1,460 lines; it is now the engine's setup, the frame's order
and the menus' and HUD's frames (about 215 lines). The frame, as update()
reads:

| Step | Module | What |
|---|---|---|
| loading | farm.boot | the farm built a stage a frame, a table of `stage("...") callback { }` blocks; farm.loading draws how far |
| sky | farm.world | the clock, the sky's palette, the weather |
| menus | main.ae | what was chosen in the screens, M/P/Escape, the save every 30 s |
| world | farm.world | fireworks heard, the yard's gates and coop door, motes, regrowth, rain and country sounds, evening for the hens, the scenery |
| the farmer | farm.driving / farm.onfoot | in a cab (driving, unloading, the cameras) or on foot (swing, gather, pick, use with E, third person, the field chip) |
| animals | farm.livestock | the animals' frame as the farm runs it (farm.life does the animals) |
| rod | farm.onfoot | casting and striking at the jetty |
| news | farm.news | sales and coins, buying, the bell, the day, the miller, the tutorial, goals |
| HUD | main.ae | the offer, the clock, the panels, the minimap |

farm.game holds the Farm record they share, the settings, where the farmer
is, and the HUD's offer, said as a block where it is decided
(`game.offer(f) { keycap("E") action("Pick the pumpkin") worth("+$9") }`).
farm.demos is AMBERWICK_DEMO's table, each demo a block of what it takes
over and when; farm.saves writes and reads the slot. The split was checked
frame by frame: fifteen demo and start frames are identical to the pixel to
the ones before it, and a save made after demo 2's sale continues with its
$337.

## Coverage (2026-12-15, rerun 2026-12-16)

`./coverage.sh` builds every suite and the game with `ae build --coverage`,
runs the suites, plays the game through every demo and a few starts (night,
a storm, crows, Low, third person, flying, a save and a continue), and
prints each module's share of lines run by the suites, by the demo runs and
by either (build/cov/). The demo runs only play; the suites assert. Over
the 9,402 lines either build compiles:

| | suites | demo runs | either |
|---|---|---|---|
| all farm code | 45.4% (37.2% on 12-15, 28.5% before) | 93.1% | 96.6% |
| farm.harvest | 94.4% (2.0% before test_harvest) | 91.0% | 99.8% |
| farm.fishing | 80.1% | 80.1% | 100% |
| farm.daytime | 75.4% | 82.0% | 95.1% |
| farm.life | 38.6% | 86.5% | 96.0% |

Fully or nearly held by suites: controls, scythe, uses, crop hooks,
dressing, savegame, demos, harvest, rules (90%), fishing. The frame's own
modules (onfoot, driving, news, world, boot, saves, the HUD) only play in
the demo runs. A fish caught and lost, the crows landing and eating, the
storm's flashes and thunder and climbing down are now run, and asserted,
by test_fishing, test_crows, test_showers and test_climb_down (and played
by demos 12 and 15). What neither runs is small: the top is onfoot.frame
(26 lines), then the goal row's drawing, the player's step and the menus.

Each demo now says where it starts (farm.demos), so AMBERWICK_DEMO=n plays
on its own. Demo 1 stands in the home wheat (it swung at the empty yard,
so nothing ever cut a field) and demo 13 faces the bell (it faced away and
never rang).

## Steered by Rexx (2026-12-16)

- `farm.remote`: with AMBERWICK_COMMANDS=<dir> the game takes a request a
  frame from `<dir>/request` and answers in `<dir>/reply`. Commands (goto,
  face, turn, walk, swing, gather, use, sell, buy, wait, say, view, hour,
  weather, money, quit) and questions (farm, look near|mid|far, shop, field,
  ground). The frame asks it as it asks farm.demos (`remote.swing`,
  `.gather`, `.using`), and the player is walked through `steer` fields.
- The way there is ae3d.nav's: the ground is felt once for what is solid
  (twelve rays a cell, at the knee and the chest, against the static
  colliders), and `flow_path` finds the walk through gates and doors. The
  jetty is walked along its planks, off the grid.
- `src/farm_script.ae` (build-script.sh, to build/farm-script): RexxAE, the
  submodule ext/rexxae, run against that queue. ADDRESS commands set RESULT
  (the outcome's name: "no funds", "not at the stall"), DETAIL and COUNT;
  FARM(), NEAR(), MID(), FAR(), LOOK(), SHOP(), FIELD() answer with objects.
  The game does not link RexxAE.
- script.sh: a hidden game and a program; --show in a window; --live a
  window left running to steer a line at a time.
- Tests: tests/test_remote.ae (16: the bands, the sides, the shop's
  refusals' names, the places) and tests/rexx (run_script_tests.sh: shop,
  harvest, look, each a program against a hidden game, failing by its EXIT
  code). Six faults put in were all caught (near at 25 m, left and right
  swapped, no "locked", no "owned", buying anywhere, the gathering not
  counted).
- Shots: shots/rexx-steered-vk and -gl (scripts/shot.rexx: walked into the
  home wheat, cut, gathered, seen from behind); the two renderers agree.
- Doesn't: drive a machine, fish, tend the animals or work the menus. The
  window steered live was not looked at (no screenshot of a window from
  here); the hidden runs were.

## Next

Every section of PROMPT.md is in. Left: a hands-on pass over the feel (the
swing, the driving, the fishing, bumping into the cows), listening to the
sound through a speaker (build/sounds/*.wav has the newest voices), and
timing the pacing by hand. On the engine's side, ENGINE_GAPS.md #7-#9 (the
pin's aephysics, OpenGL and late instancing, a creature's head) are worked
around here.

## Re-pin (2026-12-21)
Last verified on Aether 0.1023.0 (2026-12-24, tracking-only, no source change;
`run_tests.sh` passes, both builds succeed, the Rexx programs not run).
Before that, on Aether 0.1020.0 (2026-12-23, tracking-only, no source change;
`run_tests.sh` passes, both builds succeed, the Rexx programs not run).
Before that, on Aether 0.1010.0, ae3d 940dca81 (with its aephysics 73bc59bf),
RexxAE c444e0d: `run_tests.sh` 523 cases passing across all suites, `build.sh`
and `build-script.sh` build. Aether now refuses `as *T` for a type not imported
into the module; `driving`, `saves`, `livestock` and `onfoot` gained their
`import farm.scythe (Scythe)`, `farm.daytime (Daytime)`, `farm.scenery (Scenery)`.
The Rexx programs (`run_script_tests.sh`) were not run: they start the game,
which creates a window even when hidden.
