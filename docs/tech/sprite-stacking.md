# Sprite stacking in Godot 4.8: technique note

**Main rule, set by the owner: gameplay goes first.** A stacked object is still a box to stand on, hide in or knock over. Give it a collider that matches what the player sees.

**What was run.** Before this repository existed, a test built Tux from stacked layers, one voxel thick, and animated him with the same springs as the other skins. The stacks in `res://look` continue from it. It showed two things. Flat slices show gaps with the game's camera, which looks down by only 27.6 degrees, so each slice needs the thickness of one voxel. And a stacked cat turns around properly when he changes direction, which a flat picture cannot. His face is crude at this size, so stacks suit props and blocky looks better than they suit a face.

Godot names in the rest of this note were checked on 2026-12-29 against the "stable" docs, which were the 4.8 branch that day. The code below this point has not been run.

## The reference video

- The title is "Sprite Stacking Car Rush Gameplay | Created by Mesh2Stack", the channel is Edmond Yip, it is 77 seconds long, and it was published on 2026-12-08. [source: https://www.youtube.com/watch?v=oPTjVv-buI0]
- It is a gameplay demo, not a tutorial. Its description presents a night-time drift game that shows off Mesh2Stack, a Blender add-on that bakes 3D models into sprite stacks with normal-map lighting. An "Explode" toggle separates the layers. [source: https://www.youtube.com/watch?v=oPTjVv-buI0]
- Not confirmed: I read the page text only and did not watch the footage. I found no captions and no mention of Godot. The method below comes from other sources.

## Recommendation

1. Use a real 3D scene, with one `MultiMeshInstance3D` per object and one horizontal quad per slice, drawn with alpha scissor. [inference]
2. Generate every slice sheet in code, with filled slices and shading baked by height. [inference]
3. Drive a per-slice transform from damped springs. [inference]

One caution: two guides say stacks suit cars, boats and props better than characters that bend or move their limbs. [source: https://rpgstudio.ai/tutorials/sprite-stacking-explained/] [source: https://pixor.art/learn/sprite-stacking/] Prove one cat early. If walking legs look poor, make the head, body and tail separate small stacks. [inference]

## 1. The standard 2D method

- An object is cut into horizontal slices, each seen from straight above. Draw the ground slice first, then each next slice one pixel higher. To turn the object, rotate every slice by the same angle around its own centre. [source: https://www.spritecook.ai/blog/sprite-stacking-pixel-art]
- Only the slices rotate. The upward step stays vertical on screen, otherwise the object falls apart. [source: https://pixor.art/learn/sprite-stacking/]
- The usual sheet is one row of equal slices, ground slice on the left, with the object centred in each. [source: https://gridwright.store/blog/sprite-stacking-pixel-art-guide]
- Use one slice per pixel of height. Small props usually need 10 to 40. [source: https://rpgstudio.ai/tutorials/sprite-stacking-explained/]
- One guide's "chunky" size is 15 to 20 slices of about 25 x 48 pixels, and its "detailed" size is 26 to 44 slices. [source: https://aiuxplayground.com/skills/sprite-stacking]
- Starting sizes for this game: cat 24 slices of 24 x 32, crate 12 to 16 slices, fish 6 to 8, lamp 40 or more. [inference]

**Camera tilt.** For camera elevation `e` above the horizon, flatten each slice vertically by `sin(e)` and space slices by `cos(e)`. [source: https://aiuxplayground.com/skills/sprite-stacking] Many 2D examples instead use a flatten of 0.75 with 1 pixel spacing. [source: https://www.spritecook.ai/blog/sprite-stacking-pixel-art] A flatten of 0.75 means about 49 degrees, where true spacing would be 0.66, so that popular setting draws objects about 1.5 times too tall. [inference] In a real 3D scene the camera does this for you, so spacing is simply one voxel. [inference]

## 2. Ways to do it in 3D

| Method | Good | Bad |
|---|---|---|
| One `Sprite3D` per slice (`axis` = Y, `hframes`, `frame`) | Easiest to inspect | One node per slice, so 24 per cat |
| `MultiMesh` of flat quads | One draw primitive per object, each slice movable | Needs a small shader to choose the slice |
| Box with a ray-marching shader | One box, no gaps | Up to 128 steps per pixel, and bending is hard |
| Real voxel mesh | Correct side lighting, opaque, no gaps | Needs meshing code and a vertex shader to bend |

The table is [inference], except for these sourced facts:

- A MultiMesh is a single draw primitive, but its instances cannot be culled individually. [source: https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html] One MultiMesh per object avoids that problem. [inference]
- Automatic instancing exists only in Forward+, and only for opaque or alpha-tested materials. [source: https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html]
- A ready Godot ray-march shader exists. It uses a box mesh, a side-by-side sheet and at most 128 steps, and it writes `DEPTH`. [source: https://godotshaders.com/shader/3d-space-sprite-stacking/]

**Transparency.** Use alpha scissor.

- Alpha-blended objects are sorted by node position, so overlapping ones may draw in the wrong order. Alpha scissor is faster and avoids this. [source: https://docs.godotengine.org/en/stable/tutorials/3d/3d_rendering_limitations.html]
- `TRANSPARENCY_ALPHA` disables shadow casting, while `TRANSPARENCY_ALPHA_SCISSOR` supports it. [source: https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html]
- On `Sprite3D` the matching setting is `alpha_cut = ALPHA_CUT_DISCARD`. [source: https://docs.godotengine.org/en/stable/classes/class_spritebase3d.html]
- MSAA does not smooth alpha-scissor edges unless alpha antialiasing is enabled. [source: https://docs.godotengine.org/en/stable/tutorials/3d/3d_rendering_limitations.html]

**Lighting.** Every flat quad has an upward normal, so the sun lights the "sides" like tops. Bake side shading into the slices, or move to a voxel mesh if real side lighting matters. [inference]

**Shadows.** Flat slices cast usable shadows from a high sun and striped ones from a low sun. Keep the sun above roughly 40 degrees, or turn off casting and use a blob. [inference]

**Outlines.** Outline the finished stack once, never each slice, because per-slice outlines draw lines through the body. [source: https://www.spritecook.ai/blog/sprite-stacking-pixel-art] In 3D, that means a screen-space pass or a slightly larger dark copy behind the object. [inference]

## 3. Known problems and fixes

- **Gaps at low angles.** Flat planes have no thickness, so gaps appear as the view nears parallel. The suggested fixes are to tilt the planes toward the camera or to fill the space between them. [source: https://itch.io/post/10809933]
- **How low is too low.** Looking down at elevation `e`, neighbouring slices shift by `spacing / tan(e)`. Parts narrower than that show daylight. At 35 degrees this is about 1.4 voxels, and at 20 degrees about 2.7. So fill slices solid, keep parts at least 2 voxels wide, and keep the camera above about 30 degrees. [inference]
- **Doubling.** A GameMaker tutorial draws each slice several times when spacing grows. I saw this only in a search summary because the page refused access. [source: https://medium.com/@dev_dwarf/advanced-guide-to-sprite-stacking-using-gamemaker-studio-2-5b133ae5ca64] Here, two quads per slice at half spacing should cover stretch up to about 1.4. [inference]
- **Blinking thin parts.** Posts and ropes one pixel wide blink as the stack turns, so draw them at least 2 pixels wide. [source: https://aiuxplayground.com/skills/sprite-stacking]
- **Rotation jitter.** Nearest-neighbour rotation moves pixels in jumps. Show the art at a larger pixel scale. [source: https://www.spritecook.ai/blog/sprite-stacking-pixel-art] Rendering 3D quads at full window resolution avoids most of it, because texels tilt smoothly. [inference]
- **Low-resolution 3D.** With a small viewport and an orthogonal camera, slice edges round differently. A published shader fixes this for a camera fixed at -30 degrees. [source: https://godotshaders.com/shader/pixel-perfect-sprite-stacking-edges-in-3d/]
- **Snapping.** Keep motion continuous and snap once at the final draw. Do not snap each part separately. [source: https://aiuxplayground.com/skills/sprite-stacking]
- **Sorting in 2D.** Sort whole stacks by their ground point, never slice by slice. [source: https://www.spritecook.ai/blog/sprite-stacking-pixel-art] Use `y_sort_enabled` on the parent. A child that has it off sorts as one unit. [source: https://docs.godotengine.org/en/stable/classes/class_canvasitem.html] In 3D with alpha scissor, the depth buffer handles this. [inference]
- **Filtering and mipmaps.** Use nearest filtering. One Godot user's edge artifacts on `Sprite3D` disappeared when mipmaps were off. [source: https://forum.godotengine.org/t/seams-between-interlocking-sprite3ds/55571] Code-made images avoid mipmaps by passing `false` to `create_empty`. [source: https://docs.godotengine.org/en/stable/classes/class_image.html]
- **Speed.** A paid Godot kit reports 2,000 stacks of 17 slices at 5.1 ms with MultiMesh, against 45.9 ms with one `Sprite2D` per slice, on a GTX 1060. This is the seller's own figure. [source: https://sspin11.itch.io/sprite-stacking-kit-godot]

## 4. Shading that sells the look

- Darken lower slices and shrink the cross-section slightly as it rises. [source: https://lghaske.itch.io/sprite-stacking-for-godot-4]
- For side faces, a darkening of about 0.25 is a good start. [source: https://www.spritecook.ai/blog/sprite-stacking-pixel-art]
- Use 3 or 4 tones per colour, with cool shadows and warm highlights, and no gradients or soft edges. [source: https://aiuxplayground.com/skills/sprite-stacking]
- Colour the edge pixels of slices to add details such as windows. [source: https://itch.io/devlog/685630/using-sprite-stacking-for-pseudo-3d-in-wee-boats.amp]
- For a ground shadow, use the footprint offset by 2 to 3 pixels, or project the slices along the sun direction for tall props. [source: https://aiuxplayground.com/skills/sprite-stacking]
- Fake ambient occlusion: darken a slice pixel when the slice above covers it and it is near the edge, such as under a chin or awning. [inference]
- Fake rim light: lighten edge pixels of the top two slices on the sun side. Baked light turns with the object, so keep it subtle, or compute it in the shader. [inference]

## 5. Making slices

- **Voxel editors:** MagicaVoxel and Goxel are free. In MagicaVoxel the console command `o slice` saves the floors as one PNG. [source: https://rpgstudio.ai/tutorials/sprite-stacking-explained/]
- **Four flat views:** a voxel exists where the top, side, front and back views all agree. Hidden holes fill in and need fixing by hand. [source: https://www.spritecook.ai/blog/sprite-stacking-pixel-art]
- **In code, our route:** describe the object as solid shapes with a height range, then fill each slice. `Image.create` is deprecated in 4.8, so use `Image.create_empty`. [source: https://docs.godotengine.org/en/stable/classes/class_image.html]

A cat as data, facing down the sheet (+y). This snippet is **not compile-checked**. [inference]

```gdscript
class_name CatSheet
const W := 24
const H := 32
const N := 24
const FUR := Color("e8964a")
const CREAM := Color("ffe6c4")
# z_from, z_to, centre x, centre y, radius x, radius y, colour, dome
const PARTS := [
	[0, 7, 8.0, 10.0, 2.0, 2.0, CREAM, false],
	[0, 7, 16.0, 10.0, 2.0, 2.0, CREAM, false],
	[0, 7, 8.0, 20.0, 2.0, 2.0, CREAM, false],
	[0, 7, 16.0, 20.0, 2.0, 2.0, CREAM, false],
	[4, 15, 12.0, 15.0, 6.5, 10.0, FUR, true],
	[8, 20, 12.0, 5.0, 1.5, 1.5, FUR, false],
	[10, 22, 12.0, 23.0, 7.0, 6.0, FUR, true],
	[19, 24, 8.0, 23.0, 2.0, 1.5, FUR, false],
	[19, 24, 16.0, 23.0, 2.0, 1.5, FUR, false],
]

static func build() -> ImageTexture:
	var img := Image.create_empty(W * N, H, false, Image.FORMAT_RGBA8)
	for p in PARTS:
		for z in range(p[0], p[1]):
			var t: float = (z + 0.5 - p[0]) / float(p[1] - p[0]) * 2.0 - 1.0
			var r := sqrt(1.0 - t * t) if p[7] else 1.0
			var shade := 0.3 * (1.0 - z / float(N - 1))
			var col: Color = (p[6] as Color).darkened(shade)
			for y in H:
				for x in W:
					var dx: float = (x + 0.5 - p[2]) / (p[4] * r)
					var dy: float = (y + 0.5 - p[3]) / (p[5] * r)
					if dx * dx + dy * dy <= 1.0:
						img.set_pixel(z * W + x, y, col)
	return ImageTexture.create_from_image(img)
```

Later parts overwrite earlier ones, so list eyes and nose last. [inference]

## 6. Squash, stretch, lean, wobble and tail

**Found in sources**

- Sway: shift each slice sideways by a sine wave multiplied by `(z / (count - 1))` squared, so the base stays pinned and the top moves most. [source: https://aiuxplayground.com/skills/sprite-stacking]
- Pitch and roll: shift slices along the body axis in proportion to their height from the centre. [source: https://aiuxplayground.com/skills/sprite-stacking]
- Per-slice lift with a gentle spring settle for entrances, and a damped spring-mass response for the heave, pitch and roll of floating objects. [source: https://aiuxplayground.com/skills/sprite-stacking]

**My own inference, untested**

- Squash and stretch: multiply slice spacing by `s` and slice width by `1 / sqrt(s)`, which keeps volume constant.
- Lean and wobble: give every slice its own damped spring, softer toward the top, pushed opposite to the body's acceleration. The top arrives late and overshoots.
- Twist: each slice turns toward the heading at its own rate, slower at the top, so the head trails a turn.
- Tail: an upright tail inside the stack inherits the top slices' lag. A long tail needs its own chain of 5 to 7 small stacks, each following the one before it.
- Material feel comes from stiffness. Use stiff, well-damped springs for crates and washing machines, and soft, lightly damped ones for cats, awnings and fish.

## 7. Snippets

All of these are **not compile-checked**.

**A. 2D stack from a sheet.** The flatten-and-lift transform follows the SpriteCook example. [source: https://www.spritecook.ai/blog/sprite-stacking-pixel-art]

```gdscript
# Not compile-checked.
extends Node2D
@export var sheet: Texture2D
@export var slices := 24
@export var flatten := 0.75
@export var spacing := 1.0
@export var turn := 0.0

func _ready() -> void:
	assert(sheet.get_width() % slices == 0)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for i in slices:
		var s := Sprite2D.new()
		s.texture = sheet
		s.hframes = slices
		s.frame = i
		add_child(s)

func _process(_delta: float) -> void:
	var spin := Transform2D(turn, Vector2.ZERO)
	for i in slices:
		var lift := Transform2D(Vector2(1, 0), Vector2(0, flatten), Vector2(0, -i * spacing))
		(get_child(i) as Sprite2D).transform = lift * spin
```

**B. Shader for the 3D stack.** [inference]

```glsl
// Not compile-checked.
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D sheet : source_color, filter_nearest, repeat_disable;
uniform float slices = 24.0;
varying float slice_index;

void vertex() {
	slice_index = INSTANCE_CUSTOM.x;
}

void fragment() {
	float f = floor(slice_index + 0.5);
	vec4 c = texture(sheet, vec2((UV.x + f) / slices, UV.y));
	ALBEDO = c.rgb;
	ROUGHNESS = 1.0;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
```

**C. Build the 3D stack.** Format flags must be set before `instance_count`. [source: https://docs.godotengine.org/en/stable/classes/class_multimesh.html] The rest is [inference].

```gdscript
# Not compile-checked. Save as stack_3d.gd.
class_name Stack3D
extends MultiMeshInstance3D
@export var slices := 24
@export var copies := 2  # quads per slice, fills gaps
@export var voxel := 0.03
var off: PackedVector3Array
var vel: PackedVector3Array
var yaw: PackedFloat32Array

func build(sheet: Texture2D, shader: Shader) -> void:
	assert(sheet.get_width() % slices == 0)
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("sheet", sheet)
	mat.set_shader_parameter("slices", float(slices))
	var quad := PlaneMesh.new()
	quad.size = Vector2(sheet.get_width() / float(slices), sheet.get_height()) * voxel
	quad.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = slices * copies
	for j in mm.instance_count:
		var i := floori(j / float(copies))
		mm.set_instance_custom_data(j, Color(i, 0, 0, 0))
		mm.set_instance_transform(j, Transform3D(Basis(), Vector3.UP * voxel * j / copies))
	multimesh = mm
	extra_cull_margin = 0.5  # springs move slices outside the box
	off.resize(slices)
	vel.resize(slices)
	yaw.resize(slices)
```

**D. Lean, wobble, twist and squash.** Add this to the script in C and call `step` from `_physics_process`. [inference]

```gdscript
# Not compile-checked.
var s := 1.0
var s_vel := 0.0

func hit(impact_speed: float) -> void:
	s_vel -= impact_speed

func step(dt: float, accel: Vector3, heading: float) -> void:
	s_vel += ((1.0 - s) * 220.0 - s_vel * 12.0) * dt
	s = clampf(s + s_vel * dt, 0.6, 1.4)
	var wide := 1.0 / sqrt(s)
	for i in slices:
		var h := i / float(slices - 1)
		var pull := -off[i] * lerpf(260.0, 90.0, h)
		var drag := -vel[i] * lerpf(16.0, 7.0, h)
		vel[i] += (pull + drag - accel * h * h) * dt
		off[i] += vel[i] * dt
		yaw[i] = lerp_angle(yaw[i], heading, 1.0 - exp(-lerpf(30.0, 10.0, h) * dt))
	for j in multimesh.instance_count:
		var f := j / float(copies)
		var i := floori(f)
		var n := mini(i + 1, slices - 1)
		var b := Basis(Vector3.UP, yaw[i]).scaled(Vector3(wide, 1.0, wide))
		var pos := off[i].lerp(off[n], f - i) + Vector3.UP * voxel * f * s
		multimesh.set_instance_transform(j, Transform3D(b, pos))
```

Notes on D, all [inference]:

- Keep the stack node and its parents unrotated and unscaled, because `off` is in world axes and `yaw` does the turning.
- The generated cat should face +Z, so use `heading = atan2(velocity.x, velocity.z)`. Check this visually first, because it depends on the `PlaneMesh` UV direction.
- A steady 10 m/s² moves the top about 0.11 m on a 0.72 m cat. Clamp `accel` for sudden stops.
- These springs are stable at 60 physics ticks per second.

## Check first when building

1. Turn one crate through 360 degrees at the real camera angle, and look for daylight and stripes.
2. Confirm that the cat's face points along its movement.
3. Compare real shadows with a blob shadow under the actual sun.
4. Drop the cat with `hit(4.0)` and tune by eye.
