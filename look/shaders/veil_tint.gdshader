shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
// The second pass of a see-through house: one pale flat colour, about a third solid when `veil` is 1.
uniform vec3 tint : source_color = vec3(1.0, 0.953, 0.851);
instance uniform float veil : instance_index(2) = 0.0;

void fragment() {
	ALBEDO = tint;
	ALPHA = mix(1.0, 0.33, clamp(veil, 0.0, 1.0));
}
