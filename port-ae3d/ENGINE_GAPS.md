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
