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

## Next

Phase 3: the home field's wheat (lit hooks, per-instance data, wind, pushers).
