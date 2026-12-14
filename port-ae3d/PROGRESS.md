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

## Next

Phase 2: the valley (height field from the original's `groundAt`, pads,
buildings, lanes as ribbons, cloud shadows).
