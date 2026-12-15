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

## 5. A view-model's foreground lens hides distant creatures

With `viewmodel.lens(62.0, 0.02)` (ae3d.viewmodel, which calls
`core.camera_set_foreground_lens`), the flocks of `ae3d.creatures` more than
some 15-20 m away are not drawn, on Vulkan and OpenGL alike: the cows in their
pasture and the horses in their paddock vanish from a first-person view while
the fences round them draw. Near ones (the hens round the player) still show.
Without the lens call they all draw, and the held scythe draws at the
camera's own field of view. Logged positions confirm the creatures are where
they should be; only their drawing goes.

To see it: `examples/creatures.ae` with a `viewmodel.viewmodel(e) { lens(62.0,
0.02) hold(some_model) }` added and the camera 25 m from the sheep.

Workaround: no `lens()` (the port's scythe uses the camera's lens;
`AMBERWICK_LENS=1` puts it back to show the fault).

Still open after the workaround (three tries: no lens, frustum culling off,
hiding the view-model): from inside the cows' pasture, at (-6, 64) looking
at the herd 18 m off at (-15, 80), the cows are not drawn while the scythe is
held; hiding the view-model (`AMBERWICK_NO_SCYTHE=1`) shows them, and so does
the fly camera at the same spot. From outside the pasture (at (-15, 52)),
scythe held, they draw. `AMBERWICK_FRUSTUM=0` turns the engine's frustum
culling off and does not bring them back, so it is not the sphere cull.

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

