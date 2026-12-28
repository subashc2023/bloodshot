# Paint a shader texture from a scene

On the Metal host, a custom shader can sample artwork drawn by Bloodshot. Use
`render_texture(scene, t_ns)` at setup for a fixed exposure. Use
`RenderTexture.animated(spec)` to repaint the artwork at the time of each shutter sample.
Set the shader's `texture` field to that map. Both use the same texture slot as the
file-backed `data_map`, so choose one source.

In the parent painter, check `stage.painting_texture(id)` before drawing the main scene.
In that branch paint the artwork at the supplied time and return. The texture gets its
own canvas dimensions and shares the film's rig, assets, frame ordinal and clock.
The Metal kernel reads the resulting mipmapped BGRA8 image at `texture(0)`.
Repeated stamps using the same shader share one painting per sample.

The map can use other fixed textures. Referencing an animated map from another
animated map, including itself, fails the capture. Dimensions must cover whole points
at the selected scale, with at most 16,384 pixels per side and 33,554,432 pixels in total.

[The GPU example in the tests](../src/host/tests/gpu_texture_tests.blood) paints two
independent maps in one frame, reads their smallest mip levels and checks the result
after a reverse seek.
