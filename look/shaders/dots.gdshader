shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// A flat shape filled with dots: what a dog sees, rings, trails, shadows. Opaque dots cut out by alpha scissor,
// so it needs no sorting. `fill` is how big the dots are (0 none, 1 solid). `edge` draws a solid rim, using UV.x
// as the distance to the rim in metres when the mesh provides it (0 at the rim).
uniform vec3 colour : source_color = vec3(1.0, 0.353, 0.373);
uniform float fill = 0.5;
uniform float dot_px = 6.0;
uniform float edge = 0.0;          // metres of solid colour along the rim (needs UV.x = distance to the rim)
uniform float fade = 0.0;          // 1 makes the dots smaller toward UV.y = 1 (the far end of a cone)
instance uniform float amount = 1.0;   // 0 hides it, 1 shows it; in between the dots shrink

void fragment() {
	float cell = dot_px * VIEWPORT_SIZE.y / 720.0;
	vec2 g = mat2(vec2(0.707, -0.707), vec2(0.707, 0.707)) * FRAGCOORD.xy / cell;
	float r = fill * 0.72 * amount * (1.0 - fade * UV.y * 0.75);
	float a = step(length(fract(g) - 0.5), r);
	if (edge > 0.0) {
		a = max(a, step(UV.x, edge) * step(0.01, amount));
	}
	ALBEDO = colour;
	ALPHA = a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
