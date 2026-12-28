# Keycaps and stacks

Register a product shader once on the scene's shader table. A stamp renders a rectangular studio view with a ground plane. Sizes are in key pitches, paint and ground are linear RGB, and angles are radians. A printed stamp uses the red channel of a monochrome texture. White prints ink and black leaves the surface bare. A label grid fills the texture from the top left in row-major order.

```blood
let print = bloodshot.render_texture(letter_scene, 0)?
let id = shaders.add(bloodshot.gpu.product_shader(.Some(move print)))?
let solid = shaders.add(bloodshot.gpu.product_shader(.None))?
```

In the painter, call `KeycapSpec.stamp(id)` or `ChipStackSpec.stamp(solid)` and pass the result to `Stage.shader`. Use `ProductLens` for the field of view, azimuth, elevation, aperture, paint and ground. Keys have a perspective lens, a dish and a selected index whose lift can animate. Stacks use orthographic projection. A constant `focus_height` anchors their base. Each layer is 0.096 units tall and fractional counts reveal the top layer continuously.

For custom Metal sets, prepend `bloodshot.gpu.PRODUCT_MSL` to the shader body to reuse the same distance functions, lens and lighting. See the [shader source](../src/shading/stamps/product.blood). These are procedural GPU stamps with their own local depth and lighting. They occupy a Stage rectangle and do not exchange depth with Scene3D meshes.

See [render textures](render-textures.md) for labels that change during the shot.
