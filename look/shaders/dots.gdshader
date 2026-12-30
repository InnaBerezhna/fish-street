shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// A flat, even tint with a clean edge: what a dog sees, rings, trails. No pattern of any kind (the file keeps its
// old name so nothing that points at it breaks). `fill` is how solid the tint is. `edge` draws a solid rim, using
// UV.x as the distance to the rim in metres when the mesh provides it (0 at the rim).
uniform vec3 colour : source_color = vec3(1.0, 0.353, 0.373);
uniform float fill = 0.5;
uniform float edge = 0.0;          // metres of solid colour along the rim (needs UV.x = distance to the rim)
instance uniform float amount = 1.0;   // 0 hides it, 1 shows it; in between it fades evenly

void fragment() {
	float a = fill;
	if (edge > 0.0) {
		a = max(a, step(UV.x, edge));
	}
	ALBEDO = colour;
	ALPHA = a * amount;
}
