# What Godot 4.8 can render for the game's looks

**Main rule, set by the owner: gameplay goes first.** A look is only worth having if the cat, the dogs and every usable thing still read at a glance at 40 pixels.

Halftone dots in shade and shadows were ruled out by the owner on 30 December 2026. What this note says about halftone is kept for the record and is not to be built.

This is a research note from before the look code was written. Style 2, ink and marigold, was chosen on 30 December 2026, and the code that came out of this note is in `res://look`. What the note says about style 1 is kept for mood only.

This note has two parts. Part 0 is what was run in Godot 4.8 on 29 December 2026 and what it showed. It covers the two styles that were still in the running then. Everything from section 1 on is the earlier desk research, written for four first ideas called A to D. Its findings and toolbox still apply, its four style sections do not, and its snippets were **not compile-checked**. Numbers marked [inference] are starting values to tune by eye.

## 0. What the labs proved

All of this ran in a lab of test scenes that is not part of this repository. The style 2 results were carried into `res://look`, and some of the renders are in [look-two/first-engine-tests](../look-two/first-engine-tests/).

| Scene | Shows | Render |
|---|---|---|
| `painted.tscn` | Style 1 on the first street: painted swatches on boxes, cut-out props and animals, two-tone light | `1-painted-ruin-street.png` |
| `town.tscn --painted` | Style 1 on the terraced town: a painted house front, roof and wall on each box | `town-painted-lane.png`, `town-painted-quay.png` |
| `comic.tscn` | Style 2: flat colours, halftone, ink line, chibi animals from solids, slanted interface | `2-ink-and-marigold-street.png`, `2-ink-and-marigold-close.png` |
| the animation kit with `--skin solid` | The style 2 cat moving on the kit's springs | `feel-solid.png` |
| `town.tscn` | Style 2 on the terraced town, with house details as small boxes, and the camera rule | `town-quay.png`, `town-lane.png`, `town-stairs.png` |

What holds for both styles:

1. **Exact colours.** Linear tonemapping, ambient light switched off in the shader, one sun. The colour written in code is the colour on screen.
2. **Light is written by hand in `light()`.** Two tones with a narrow edge. Style 1 mixes a blue shade tint and a warm sun tint. Style 2 multiplies in one blue-violet shade and grows round dots across the edge.
3. **A cat is 40 pixels.** Anything that blurs or repaints the whole screen eats it. The Kuwahara paint filter did. Depth of field blurs `Label3D` numbers.
4. **Camera.** Field of view 40, looking down about 28 degrees. In a terraced town a cat in a lane stays in view as long as no roof in front is higher than the lane.
5. **Numbers** are `Label3D` with billboard on, `no_depth_test` on, font size 96, outline 28 to 34, `pixel_size` 0.015.

Style 1, painted ruin:

- A house is one box. The shader reads which way a face points: the face toward the sea gets a house front, the top gets a roof, the rest repeat a wall picture. Ground and walls repeat a swatch by world position.
- Swatch repeats are hidden by sampling twice and blending through noise. Mirrored repeats made rings.
- Cut-out sprites need a clean edge. The cutter now recolours each edge pixel from its most solid neighbour. A pale rim around figures read as a mistake and is off.
- A black cat disappears on dark asphalt. Keep the ground light.

Style 2, ink and marigold:

- The ink line is an inverted hull in `next_pass`. Boxes push their corners out by a fixed distance. Animals move each vertex along its normal in clip space, so the line is a constant 2.5 pixels at any distance.
- Halftone uses `FRAGCOORD` inside `light()`, on a grid turned 45 degrees with 7 pixel cells. The dot radius grows as the light falls until the dots merge.
- Tux's coat must be lighter than the ink (`#2b3152` against `#151a30`), or he becomes one blob. A teal emission where the surface turns away from the camera gives him an edge on dark ground.
- A chibi head turned 35 degrees toward the camera shows both eyes from the side view. Eyes must be large or they vanish at 40 pixels.
- The interface is plain Control nodes. `StyleBoxFlat.skew` slants a panel, a second panel offset by 7 pixels makes the hard block shadow, a `Label` with an outline in its own colour makes the built-in font heavy, `Polygon2D` draws claw cuts and hearts, and a `canvas_item` shader draws the dot corner.
- Sight cones are flat fan meshes filled with dots by alpha scissor.

Not checked yet: either look in motion, either look at dusk, and frame time with a whole town on screen.

## 1. Five findings that shape every style

1. **The palette can be exact.** The Linear tonemapper does not modify colour, but clips bright values [source: https://docs.godotengine.org/en/4.8/classes/class_environment.html]. With Linear, one white sun at energy 1, no ambient light and the toon shader in S1, a lit face should land on the hex value chosen for it [inference].
2. **Unshaded materials receive no shadows** [source: https://docs.godotengine.org/en/4.8/classes/class_basematerial3d.html]. Paper layers need shadows, so "matte" must mean S1 with a flat band, not `SHADING_MODE_UNSHADED` [inference].
3. **A full-screen 3D quad that repaints the screen erases particles and labels.** The 3D screen texture is copied after opaque geometry and before transparent geometry [source: https://docs.godotengine.org/en/4.8/tutorials/shaders/screen-reading_shaders.html]. Do colour work in a CanvasLayer, and use a 3D quad only to add ink lines with alpha [inference].
4. **Stencil outlines cost more than they look.** Any material that writes stencil is drawn in the transparent pass [source: https://docs.godotengine.org/en/4.8/tutorials/3d/standard_material_3d.html]. Such objects would be missing from the screen texture and could sort wrongly [inference]. Stencil support is still marked experimental [source: https://docs.godotengine.org/en/4.8/tutorials/shaders/shader_reference/spatial_shader.html].
5. **Trail3D is new in 4.8.** It draws a ribbon behind a moving node, with width curve, colour gradient and camera-facing mode [source: https://docs.godotengine.org/en/4.8/tutorials/3d/using_trail_3d.html].

## 2. Shared toolbox

### Toon shading

- The built-in route is `diffuse_mode = DIFFUSE_TOON` (a hard cut, softened by roughness) and `specular_mode = SPECULAR_TOON` (a blob sized by roughness) [source: https://docs.godotengine.org/en/4.8/classes/class_basematerial3d.html]. The manual advises disabling sky contribution or ambient light for a better effect [source: https://docs.godotengine.org/en/4.8/tutorials/3d/standard_material_3d.html].
- The custom route is S1. Choose it, because it controls the shade colour [inference]. `light()` runs for every light in every pixel, and `LIGHT_COLOR` already contains a factor of PI [source: https://docs.godotengine.org/en/4.8/tutorials/shaders/shader_reference/spatial_shader.html].
- For flat facets in generated meshes, call `SurfaceTool.set_smooth_group(-1)` before adding vertices, then `generate_normals()` [source: https://docs.godotengine.org/en/4.8/classes/class_surfacetool.html]. Or keep smooth normals for the hull and turn on `facet_normals` in S1 [inference].

### Outlines, in order of preference

| Method | Verdict |
|---|---|
| Inverted hull in `next_pass` | Simplest and most robust for boxes, cylinders and blobs [inference]. |
| Screen-space ink quad (S6) | Best for sprite stacks, where a hull would outline every slice [inference]. |
| Stencil outline | Avoid as the default. See finding 4. |
| CompositorEffect | Avoid. It is experimental and runs on the rendering thread [source: https://docs.godotengine.org/en/4.8/classes/class_compositoreffect.html]. |

- The no-shader hull is a second black, unshaded material with `cull_mode = CULL_FRONT`, `grow = true` and `grow_amount`. Gaps appear at hard corners unless normals are smooth [source: https://docs.godotengine.org/en/4.8/classes/class_basematerial3d.html]. S2 closes the gaps on boxes by pushing corners outward instead of following normals [inference].
- The stencil properties are `stencil_mode` (`STENCIL_MODE_OUTLINE`, `STENCIL_MODE_XRAY`, `STENCIL_MODE_CUSTOM`), `stencil_color` and `stencil_outline_thickness` [source: https://docs.godotengine.org/en/latest/classes/class_basematerial3d.html]. The outline preset needs smooth normals too [source: https://docs.godotengine.org/en/4.8/tutorials/3d/standard_material_3d.html]. It takes over `next_pass`, and manual changes there are lost [source: https://docs.godotengine.org/en/4.8/classes/class_basematerial3d.html].

### Full-screen effects

| Route | Reads | Limits |
|---|---|---|
| CanvasLayer with a full-rect ColorRect, `canvas_item` shader | Finished frame, including particles | No depth or normals [source: https://docs.godotengine.org/en/4.8/tutorials/shaders/custom_postprocessing.html]. |
| MeshInstance3D quad, `spatial` shader | Screen, depth, and normals in Forward+ | Transparent objects are absent from the screen and normal textures [source: https://docs.godotengine.org/en/4.8/tutorials/3d/3d_rendering_limitations.html]. |
| Compositor with CompositorEffect | Raw buffers at five stages | Needs compute shader code; Forward+ and Mobile only [source: https://docs.godotengine.org/en/4.8/tutorials/rendering/compositor.html]. |

- For the 3D quad, use a 2 by 2 QuadMesh with Flip Faces, write `POSITION = vec4(VERTEX.xy, 1.0, 1.0)`, parent it to the camera and set a large `extra_cull_margin` [source: https://docs.godotengine.org/en/4.8/tutorials/shaders/advanced_postprocessing.html].
- Give each canvas effect its own CanvasLayer, with the interface on the highest one so it is not graded [inference].

### Environment and camera

- Tonemap constants are `TONE_MAPPER_LINEAR`, `TONE_MAPPER_REINHARDT`, `TONE_MAPPER_FILMIC`, `TONE_MAPPER_ACES` and `TONE_MAPPER_AGX`. ACES and AgX desaturate bright values [source: https://docs.godotengine.org/en/4.8/classes/class_environment.html]. Use Linear for all four looks and keep light energy at or below 1 [inference].
- Glow starts above `glow_hdr_threshold` (default 1.0), and `glow_bloom` above 0 makes darker areas glow too [source: https://docs.godotengine.org/en/4.8/classes/class_environment.html]. Keep bloom at 0 and give glowing things emission above 1, so that only chosen objects glow [inference].
- `fog_mode = FOG_MODE_DEPTH` gives artistic control through start, end and curve. Volumetric fog is Forward+ only [source: https://docs.godotengine.org/en/4.8/classes/class_environment.html]. Depth fog is enough for one street [inference].
- `adjustment_color_correction` accepts a GradientTexture1D or a Texture3D [source: https://docs.godotengine.org/en/4.8/classes/class_environment.html]. The manual says a black-to-white gradient changes nothing [source: https://docs.godotengine.org/en/4.8/tutorials/3d/environment_and_post_processing.html]. So it acts per channel, not on luminance, and cat vision needs a shader [inference].
- SSAO dirties flat colour. Leave it off in B and C, and light in A and D [inference].
- `CameraAttributesPractical` has near and far blur with distance and transition, plus `dof_blur_amount`. Depth of field fails on viewports with a transparent background [source: https://docs.godotengine.org/en/4.8/classes/class_cameraattributespractical.html]. The manual names near plus far blur as the way to get tilt-shift [source: https://docs.godotengine.org/en/4.8/tutorials/3d/environment_and_post_processing.html].
- A field of view of 20 to 25 degrees from far away reads as a tabletop model [inference].

### Crisp pixels

- **Recommended:** set `Viewport.scaling_3d_mode = SCALING_3D_MODE_NEAREST` with `scaling_3d_scale` at 1/2, 1/3 or 1/4. The class reference recommends such integer divisors to avoid uneven pixels [source: https://docs.godotengine.org/en/4.8/classes/class_viewport.html]. The interface should stay sharp [inference].
- **Whole-game pixels:** base size 640 by 360, stretch mode `viewport`, scale mode `integer` [source: https://docs.godotengine.org/en/4.8/tutorials/rendering/multiple_resolutions.html].
- **Separate view:** SubViewportContainer with `stretch = true` and `stretch_shrink = 3` [source: https://docs.godotengine.org/en/4.8/classes/class_subviewportcontainer.html]. Set its `texture_filter` to nearest [inference].
- Turn off MSAA, FXAA, SMAA and TAA, use nearest texture filters, and move the camera in whole-pixel steps or not at all. Otherwise edges crawl [inference]. S5 is only a preview, because thin lines flicker [inference].

### Small effects

- **Dust and stars:** one-shot GPUParticles3D, 6 to 16 particles, drawing small meshes or nearest-filtered quads generated as Images [inference].
- **Speed lines:** thin stretched meshes with `transform_align = TRANSFORM_ALIGN_Y_TO_VELOCITY` [source: https://docs.godotengine.org/en/4.8/classes/class_gpuparticles3d.html].
- **Numbers:** Label3D with `billboard`, `outline_size` and `outline_modulate` [source: https://docs.godotengine.org/en/4.8/classes/class_label3d.html]. Turn on `no_depth_test` so walls cannot hide them [inference].
- **Hit-stop:** lower `Engine.time_scale`, then restore it from `create_timer(0.06, true, false, true)`. The last argument ignores time scale [source: https://docs.godotengine.org/en/4.8/classes/class_scenetree.html]. Shader `TIME` slows as well [source: https://docs.godotengine.org/en/4.8/tutorials/shaders/shader_reference/spatial_shader.html].
- **Flash frame:** declare an `instance uniform` and call `set_instance_shader_parameter()` [source: https://docs.godotengine.org/en/4.8/classes/class_geometryinstance3d.html].

### Confirmed 4.8 changes that matter

- Trail3D exists [source: https://docs.godotengine.org/en/4.8/classes/class_trail3d.html].
- Screen-space contact shadows were added for directional lights [source: https://godotengine.org/article/dev-snapshot-godot-4-8-beta-1/]. They need the project setting `rendering/lights_and_shadows/contact_shadow/enabled`; the light then has `shadow_contact_shadows_allow` and `shadow_contact_shadows_blur` [source: https://docs.godotengine.org/en/4.8/classes/class_light3d.html]. They may help thin paper layers [inference].
- Multi-bounce ambient occlusion is on in new projects and changes how SSAO looks [source: https://docs.godotengine.org/en/4.8/tutorials/migrating/upgrading_to_godot_4.8.html].
- Directional shadow culling was fixed for orthogonal cameras [source: https://godotengine.org/article/dev-snapshot-godot-4-8-beta-1/].

## 3. Style A: Sunny stack

**Recipe**

- **Town:** BoxMesh, CylinderMesh and SurfaceTool meshes with S1. One DirectionalLight3D with a hard shadow. Two bands only.
- **Characters and stacked props:** one MultiMeshInstance3D per body part, each instance a flat slice. MultiMesh draws many instances in one go [source: https://docs.godotengine.org/en/4.8/tutorials/performance/using_multimesh.html]. Slice pixels come from an Image, with nearest filtering and alpha scissor. Alpha scissor lets the opaque parts cast shadows and avoids sorting problems [source: https://docs.godotengine.org/en/4.8/tutorials/3d/3d_rendering_limitations.html].
- **Chunky voxels:** a MultiMesh of BoxMesh with `use_colors`, which must be set before `instance_count` [source: https://docs.godotengine.org/en/4.8/classes/class_multimesh.html].
- **Sea:** a plane with two or three cyan bands from stepped noise in world space [inference].
- **Environment:** colour background, Linear, no glow, depth fog very light.
- **Camera:** perspective, 22 degrees, pitched about 35 degrees down [inference].
- **Pixels:** nearest 3D scaling at 1/3.
- **Miniature feel:** rely on the narrow lens and hard sun first. Add near and far blur only if needed, with `dof_blur_amount` near 0.05 and the street in focus [inference].

**Cheap:** toon bands, MultiMesh, nearest scaling. **Risky:** strong depth of field, because blur fights crisp pixels. Slices also separate when the camera drops low, so lock the pitch [inference].

**Brief the concept artist**

1. Flat colours only, with one lit and one shaded tone per surface.
2. At most 24 colours in the whole image.
3. One sun from the upper left, with hard-edged shadows.
4. Buildings and props are made from boxes, cylinders, wedges and spheres.
5. Animals are horizontal slices or visible cubes, about 16 to 32 units tall.
6. No outlines, photographic textures or airbrush gradients.
7. The camera looks down at 35 degrees through a long lens. Blur may touch only the extreme top and bottom.
8. All pixels are the same size.

## 4. Style B: Paper theatre

**Recipe**

- **Layers:** real cards at real depths, 0.1 to 0.5 units apart. Generate each outline once in code as a polygon with slightly jittered points, then triangulate it [inference].
- **Material:** S1 with `facing_weight = 0`, `threshold = 0.5` and `softness = 0.4`. The surface is then flat, and only the cast shadow changes its tone [inference].
- **Grain:** sample a seamless noise texture inside the material, using card UVs, so grain travels with the paper [inference]. S3 is the screen-wide version. It suits only a fixed camera [inference].
- **Noise:** NoiseTexture2D with FastNoiseLite and `seamless = true`. It is generated on a thread, so await `changed` before reading its image [source: https://docs.godotengine.org/en/4.8/classes/class_noisetexture2d.html].
- **Shadows:** use real ones. Set `light_angular_distance` between 1 and 3 [inference]. Values above 0 soften shadows with distance, cost noticeably more, and work for directional lights only in Forward+ [source: https://docs.godotengine.org/en/4.8/classes/class_light3d.html]. Lower `directional_shadow_max_distance` to just cover the street, which concentrates shadow detail [source: https://docs.godotengine.org/en/4.8/classes/class_directionallight3d.html].
- **Fallback shadow:** an offset dark copy of the card with soft alpha. It falls wrongly over uneven layers [inference].
- **Haze:** paler paper for each farther layer keeps colours exact. Cream depth fog is the alternative [inference].
- **Wobble:** swap between two or three pre-generated outlines at about 6 frames per second, on characters only [inference].

**Cheap:** jittered polygons, paler distant layers, grain. **Risky:** many translucent sheets, because transparent objects sort by node position and can overlap wrongly [source: https://docs.godotengine.org/en/4.8/tutorials/3d/3d_rendering_limitations.html]. Keep cards opaque.

**Brief the concept artist**

1. Every shape is a cut-out with one flat colour.
2. Six to eight depth layers, each clearly separable.
3. Each layer casts one thin soft shadow, always in the same direction.
4. One uniform fine grain everywhere.
5. At most 16 colours, paler with distance.
6. Curves are simple enough to describe with about 30 points.
7. No torn fibres, folds, watercolour bleeding or see-through paper.
8. Characters are jointed cut-outs with separate head, body, legs and tail.

## 5. Style C: Cat's eyes

**Recipe**

- **World colour:** paint the two hues in the material, not in post. Give S1 grey `base` values, a lemon `lit_tint` and an ultramarine `shade_tint`. Smell and sound then keep their own colours with no masking [inference].
- **Lens:** S4 on a CanvasLayer with `grade = 0`, providing edge blur and the slit. Animate `open` for the pupil. Raise `grade` only for a transition from human vision to cat vision [inference].
- **Scent:** Trail3D with `mesh_alignment = MESH_ALIGNMENT_BILLBOARD`, a lifetime of 2 to 4 seconds and a tapering `width_curve`. Move the node along a waving path from the source [inference]. Its built-in colours clamp at 1, so glowing ribbons need a custom material with a brightness multiplier [source: https://docs.godotengine.org/en/4.8/tutorials/3d/using_trail_3d.html].
- **Many small wisps:** GPUParticles3D with `trail_enabled`, a RibbonTrailMesh draw pass and "Use Particle Trails" on its material [source: https://docs.godotengine.org/en/4.8/tutorials/3d/particles/trails.html]. TubeTrailMesh makes tubes instead. Skip Line2D, which ignores scene depth [inference].
- **Sound:** a flat PlaneMesh just above the ground, with an unshaded shader that draws one ring at `abs(length(UV - 0.5) - radius)`. Tween radius and alpha [inference]. A TorusMesh thickens as it scales [inference].
- **Living contour lines:** pass undeformed model height as a varying, then draw an emissive line wherever `fract(height * lines)` is near zero, using `fwidth()` for even edges. The lines then bend with the springs [inference].
- **Glow:** threshold 1.0, bloom 0, low intensity, applied only to scent and contours.
- **Camera:** 55 to 65 degrees [inference].

**Cheap:** two-tint material, slit, rings. **Risky:** grading the finished frame. White rings would turn lemon, and any warm prop could be mistaken for scent [inference]. A narrow slit hides play space, so close it only for moments [inference].

**Brief the concept artist**

1. Lit surfaces use only lemon to yellow-green. Shade, sea and sky use only ultramarine to violet.
2. Red-orange appears only as scent ribbons.
3. Pure white appears only as sound rings.
4. Each surface has two tones, with no local colours such as brown crates or green plants.
5. Only scent, sound and living contour lines may glow.
6. Contours are evenly stacked horizontal lines.
7. Ribbons are smooth bands with tapered ends, not realistic smoke.
8. The dark slit surround is one simple pointed vertical shape and hides nothing important.

## 6. Style D: Block party

**Recipe**

- **Street:** GridMap with `cell_size = Vector3.ONE` and a MeshLibrary built in code through `create_item()`, `set_item_mesh()` and `set_item_shapes()`. Put materials on the mesh itself, because node materials are ignored when a library is generated from a scene [source: https://docs.godotengine.org/en/4.8/tutorials/3d/using_gridmaps.html].
- **Bevels:** build one chamfered cube with SurfaceTool and reuse it everywhere [inference].
- **Plastic:** StandardMaterial3D, saturated albedo, `roughness` about 0.25, `clearcoat_enabled`, low `clearcoat_roughness` and slight rim [inference]. Clearcoat adds a second specular blob [source: https://docs.godotengine.org/en/4.8/classes/class_basematerial3d.html]. Gloss needs something to reflect, so add a simple ProceduralSkyMaterial [inference].
- **Outlines:** S2 as the mesh material's `next_pass`. Set `box_corners` on plain boxes only. Chamfered cubes need smooth normals for the hull but flat ones for the plastic [inference]. Simplest is a separate smooth-normal hull mesh as a second node [inference]. Test two touching blocks early, because seams may show ink lines [inference].
- **Hits:** star mesh, one white flash frame, 0.06 seconds of hit-stop, ring of dust and a Label3D word [inference].

**Building by hand**

- CSG nodes are mainly for prototyping and have no built-in UV mapping. Large CSG trees slow down [source: https://docs.godotengine.org/en/4.8/tutorials/3d/csg_tools.html].
- Godot reads glTF, OBJ, `.blend`, DAE and FBX [source: https://docs.godotengine.org/en/4.8/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html]. `.vox` is not listed, so it needs an add-on [inference]. Add-ons exist, and some produce a MeshLibrary [source: https://store.godotengine.org/asset/bakacandy/magicavoxel-importer-with-extensions/].
- MagicaVoxel can export OBJ with its palette texture, without an add-on [source: https://playqub.it/blog/magicavoxel-to-godot/]. Blockbench recommends glTF for Godot [source: https://www.blockbench.net/wiki/guides/export-formats/].

**Cheap:** GridMap, hull outlines, hit effects. **Risky:** screen-space reflections, glass, and outline seams [inference].

**Brief the concept artist**

1. Everything sits on a one-unit grid. Small props may use quarter units.
2. Shapes are boxes with one narrow bevel, plus a few cylinders.
3. At most 12 saturated colours, one per block.
4. One black outline of constant thickness around objects, not around every face.
5. Gloss is one crisp highlight and a slight pale edge. No mirror reflections.
6. No surface textures. Details are smaller blocks.
7. Impact effects are flat stars, rings and short words.
8. One sun direction and one shadow tone.

## 7. Snippets (all not compile-checked)

**S1. Toon ramp and flat matte** (A, B, C; use exactly one DirectionalLight3D, because each one adds the shade tint again)

```glsl
// not compile-checked
shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
uniform vec3 base : source_color = vec3(1.0);
uniform vec3 lit_tint : source_color = vec3(1.0, 0.97, 0.88);
uniform vec3 shade_tint : source_color = vec3(0.45, 0.5, 0.75);
uniform float threshold : hint_range(0.0, 1.0) = 0.15;
uniform float softness : hint_range(0.001, 0.5) = 0.02;
uniform float facing_weight : hint_range(0.0, 1.0) = 1.0; // 0 = only cast shadows
uniform bool facet_normals = false;

void fragment() {
    ALBEDO = base * COLOR.rgb; // vertex or MultiMesh colour, white if unset
    if (facet_normals) {
        vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
        NORMAL = dot(n, VIEW) < 0.0 ? -n : n;
    }
}

void light() {
    float facing = mix(1.0, max(dot(NORMAL, LIGHT), 0.0), facing_weight);
    float band = smoothstep(threshold - softness, threshold + softness, facing * ATTENUATION);
    vec3 energy = LIGHT_COLOR / PI;
    if (LIGHT_IS_DIRECTIONAL) {
        DIFFUSE_LIGHT += energy * mix(shade_tint, lit_tint, band);
    } else {
        DIFFUSE_LIGHT += energy * lit_tint * band; // street lamp
    }
}
```

**S2. Inverted-hull outline** (put in `next_pass`; size meshes by their own dimensions, since node scale also scales the line)

```glsl
// not compile-checked
shader_type spatial;
render_mode unshaded, cull_front;
uniform vec3 ink : source_color = vec3(0.05, 0.04, 0.08);
uniform float width = 0.03;
uniform bool box_corners = false; // true for a BoxMesh centred on its origin

void vertex() {
    VERTEX += (box_corners ? sign(VERTEX) : normalize(NORMAL)) * width;
}

void fragment() {
    ALBEDO = ink;
}
```

**S3. Paper grain overlay** (full-rect ColorRect; assign a seamless NoiseTexture2D)

```glsl
// not compile-checked
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D grain_tex : repeat_enable, filter_linear;
uniform float grain_px = 512.0;
uniform float strength : hint_range(0.0, 0.5) = 0.08;

void fragment() {
    vec3 c = textureLod(screen_tex, SCREEN_UV, 0.0).rgb;
    float g = texture(grain_tex, FRAGCOORD.xy / grain_px).r - 0.5;
    COLOR = vec4(c * (1.0 + g * strength * 2.0), 1.0);
}
```

**S4. Two-hue grade, edge blur and slit** (`grade` 0 leaves colours alone; red-orange passes through)

```glsl
// not compile-checked
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform vec3 shade : source_color = vec3(0.12, 0.1, 0.45);
uniform vec3 lit : source_color = vec3(0.93, 0.95, 0.4);
uniform float grade : hint_range(0.0, 1.0) = 0.0;
uniform float edge_blur : hint_range(0.0, 0.1) = 0.02;
uniform float open : hint_range(0.0, 1.0) = 1.0;

void fragment() {
    vec2 p = SCREEN_UV * 2.0 - 1.0;
    vec2 pull = p * edge_blur * dot(p, p) * 0.5;
    vec3 c = vec3(0.0);
    for (int i = 0; i < 6; i++) {
        c += textureLod(screen_tex, SCREEN_UV - pull * float(i) / 6.0, 0.0).rgb;
    }
    c /= 6.0;
    float lum = dot(c, vec3(0.299, 0.587, 0.114));
    float smell = smoothstep(0.15, 0.35, c.r - max(c.g, c.b));
    c = mix(c, mix(shade, lit, smoothstep(0.2, 0.8, lum)), grade * (1.0 - smell));

    float x = abs(p.x) * SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
    float half_width = mix(0.0, 5.5, open * open) * sqrt(max(1.0 - 0.8 * p.y * p.y, 0.0));
    float inside = 1.0 - smoothstep(half_width * 0.8, half_width + 0.001, x);
    COLOR = vec4(c * inside, 1.0);
}
```

**S5. Pixelate preview**

```glsl
// not compile-checked
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float block_px : hint_range(1.0, 16.0, 1.0) = 3.0;

void fragment() {
    vec2 cell = SCREEN_PIXEL_SIZE * block_px;
    vec2 uv = (floor(SCREEN_UV / cell) + 0.5) * cell;
    COLOR = vec4(textureLod(screen_tex, uv, 0.0).rgb, 1.0);
}
```

**S6. Screen-space ink lines** (3D quad set up as in section 2; set the material's `render_priority` to -128 so effects draw over it)

```glsl
// not compile-checked
shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D normal_tex : hint_normal_roughness_texture, repeat_disable, filter_nearest;
uniform vec3 ink : source_color = vec3(0.05, 0.04, 0.08);
uniform float depth_step = 0.02; // fraction of distance
uniform float normal_step = 0.4;

float view_dist(vec2 uv, mat4 inv_proj) {
    vec4 v = inv_proj * vec4(uv * 2.0 - 1.0, textureLod(depth_tex, uv, 0.0).r, 1.0);
    return -v.z / v.w;
}

void vertex() {
    POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
    vec2 px = 1.0 / VIEWPORT_SIZE;
    vec2 a = SCREEN_UV + vec2(px.x, 0.0);
    vec2 b = SCREEN_UV + vec2(0.0, px.y);
    float d = view_dist(SCREEN_UV, INV_PROJECTION_MATRIX);
    float dd = max(abs(view_dist(a, INV_PROJECTION_MATRIX) - d), abs(view_dist(b, INV_PROJECTION_MATRIX) - d));
    vec3 n = textureLod(normal_tex, SCREEN_UV, 0.0).xyz;
    float dn = max(distance(textureLod(normal_tex, a, 0.0).xyz, n), distance(textureLod(normal_tex, b, 0.0).xyz, n));
    ALBEDO = ink;
    ALPHA = max(step(depth_step * d, dd), step(normal_step, dn));
}
```

## 8. Not confirmed

- The 4.8 release page was only partly readable.
- The beta article says contact shadows also add an option on the Environment resource. No such property turned up in the 4.8 Environment page text, so its name is unknown.
- The stencil property names were read on the `latest` class page, because the 4.8 page was cut off before that section.
- The release that introduced nearest 3D scaling is unknown.
- `MeshLibrary.create_item()`, `Label3D.no_depth_test` and `fwidth()` are named from memory, because the page text dropped or did not show them.
- Frame rates on the target Mac were not measured.
