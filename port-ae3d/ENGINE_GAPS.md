# Engine gaps found while porting

Each with what showed it, the smallest program that does, and what the
port does instead. ae3d is pinned at 50256be3.

## 1. `pushed_lean_at` in a lit hook costs ~50 ms a frame (Vulkan on MoltenVK)

A lit vertex hook that calls `ae3d.shaders.lit.pushed_lean_at(v.origin,
v.time, push.clock, push.count, push.at, push.motion)`, as
`examples/lib/wheat` does, hands it the captured `WorldPushers`' two
`vec4[32]` arrays as parameters. On an Apple M6 (MoltenVK) the home field's
7,200 clumps went from 112 fps to 16 fps with the call in: shadow maps
2.9 -> 42 ms, the scene 5.8 -> 21 ms, with one pusher live (the loop breaks
at `count`, so it is not the loop's length). The same sum written inline in
the hook, reading `push.at[i]` and `push.motion[i]` from the captured struct,
runs at 111 fps. The likely cause is the arrays copied by value into the
helper for every vertex, twice a vertex in the lit pass and once in each
shadow cascade.

To see it: `examples/wheat_field.ae` with `ACROSS = 85` (7,225 clumps),
`AE3D_PERF=1`, against the same with the `pushed_lean_at` term removed.

The port: `farm.crophooks` has the loop inline (marked there). The engine's
own grass and pushable foliage call `pushed_lean` the same way and may pay
the same.

## 2. Vertex colours are Vulkan-only

`core.mesh_set_color` (rendering.md, "Vertex colour (#1126, Vulkan)") is
drawn by Vulkan; OpenGL draws the mesh white. The port paints the ground's
colours into a texture (`ae3d.picture.register_rgba`) and gives every
voxel box an instance colour instead, both of which OpenGL draws.

## 3. OpenGL: a hooked field costs 20 ms of CPU a frame

With the home field hooked, OpenGL runs at 57 fps (cpu_ms 19.7, shadows
12.7 ms on the GPU) where Vulkan is at its 120 fps cap. Not chased yet; the
hooks' uniforms are set by name for each draw (lit-hooks.md, "How the engine
draws them"), which is the first suspect.

## 4. OpenGL: six hooked fields run at 25 fps

With all six fields (28,400 clumps, each field one instanced model with the
crop hooks and four instance LODs), Vulkan holds 106-120 fps and OpenGL 25
fps (gpu_shadow 25 ms, gpu_scene 30 ms, cpu 46 ms). Hooks off: 39 fps.
A shadow mesh of the cheap shape, a bounded shadow distance and nearer LOD
distances barely move it, so it is the hooked vertex shader itself on
OpenGL-on-Metal (its pusher loop over a `vec4[32]` uniform array is the
suspect), plus 6 ms a frame of particle work on the CPU that Vulkan does on
the GPU. Workaround: none yet; Vulkan is the default.

To see it: `AE3D_API=opengl AE3D_PERF=1 ./build/amberwick` against
`AMBERWICK_CROP_HOOKS=0`.

## 5. A view-model's foreground lens hides distant creatures (not the lens: #8)

What looked like the lens hiding the cows and horses was #8: the farm added
its flocks' models to the world before `ae3d.creatures` made them instanced,
and the view-model's lens only changed which frames showed it. With the
models added after, the cows draw from inside the pasture with the scythe's
own lens on both renderers (shots/cows-pasture-lens-*.png), so the scythe has
its lens back (`AMBERWICK_LENS=0` takes it away).

## 6. The engine's own input bindings are not exported

`engine.default_input()` (the camera's actions: forward, strafe, rise,
sprint, look, look_x, look_y) is not exported, so a test that checks the
game's bindings against the engine's cannot ask for them directly. Two of the
port's bugs came from binding a name the engine already had.

- **Workaround:** tests/test_controls.ae makes an engine without running it
  (`engine.engine_input(engine.engine_new())`), which builds the same input
  and opens no window.
- **In ae3d:** export `default_input`, or a list of the names it reserves.

## 7. aephysics defines articulation_dof_count twice

`aephysics/articulation/module.ae` (the pin's, and aephysics' main as of
2026-12-15) defines `articulation_dof_count` at line 2086 (sums `link.dofs`)
and again at line 4340 (through `link_dofs`, which counts a free root as 6).
Aether up to v0.987 kept the first and never ran the second; v0.989 refuses
the file (E0400: a name declared twice is an error), so nothing that imports
ae3d builds on it.

- **Workaround:** aether.sh copies aephysics from the pin to
  `build/deps/aephysics` on every build, leaving out the second definition,
  and aether.toml's `[patch]` points aephysics there. Behaviour is what it
  was on v0.987. The port uses no articulations. The pin is untouched.
- **In aephysics:** keep one. The second looks like the intended one (the
  comment above `link_dofs` says a floating root's 6 come first), but
  callers at lines 1519, 1977, 2194 and 2225 have been running the first.
- **Resolved (2026-12-21):** the aephysics ae3d 940dca81 pins (73bc59bf)
  defines it once; the copy and its `[patch]` are gone, and aephysics is
  read from `ext/ae3d/deps/aephysics` as it stands.

## 8. OpenGL does not see instancing turned on after a model is added

A model added to a running engine (`engine.engine_add_model`) and only then
made instanced (`core.model_enable_instancing`, which `creatures.herd` and
`creatures.flock` do to the model they are given) is drawn wrong by the
OpenGL renderer: the hens not at all, the four horses as one dark triangle
across the sky from the yard, the cows not from inside their pasture. Vulkan
draws them right. Turning ranged instance uploads off changes nothing.
ae3d's own examples/creatures.ae adds its flocks' models after making the
flocks, which is why it draws on both.

- **Workaround:** farm.life's `shape()` no longer adds its model; `life()`
  adds every flock's models once all the flocks are made, and the eggs once
  they are instanced. `AMBERWICK_HIDE=hens,horses,...` hides kinds of animal,
  which is how the triangle was traced to the horses.
- **In ae3d:** the GL backend could notice a model's instancing turned on
  after it was added (as Vulkan does), or `model_enable_instancing` on an
  added model could say so; docs/creatures.md could say the order matters.


## 9. A creature's head cannot be turned to look at something

ae3d.creatures moves a part only by its motion (NOD, STRIDE, SWAY, WAG,
FLAP): there is no per-creature turn a game can give a part, so a cow cannot
turn her head toward the farmer through the flock.

- **Workaround:** farm.life's `cows_look` writes each cow's head instance
  after the flock has drawn it: the same pivot on the body, turned toward
  the farmer and lifted from the flock's own grazing nod
  (`creatures.part_angle`), with `core.model_set_instance_transform`.
- **In ae3d:** a look target per flock or per creature (`look_at(x, y, z,
  most, rate)` for a NOD part), as Unity's and Godot's look-at constraints.

## 10. The weather's drops fall through roofs

ae3d.weather's particles fill a box that rides with the eye and fall
through everything in it; nothing tells them where a roof is, so it rains
inside a building with the player standing in it.

- **Workaround:** `farm.shelter`: the farm lays its roofs (a gable or a flat
  roof, in a trailing block) and, in a behaviour's pose phase (after the
  weather's update, before the draw), sends any drop under one three
  metres under its floor, re-uploading the positions. The weather's own
  wrap brings it back over the top. About 100,000 drops against a bounding
  box first, then four roofs.
- **In ae3d:** shelters on the weather (`weather_shelter(w, min, max)` boxes,
  or the drops stopping at what the sky's depth map says is overhead, as
  rain occlusion maps do in Unreal and Frostbite).
