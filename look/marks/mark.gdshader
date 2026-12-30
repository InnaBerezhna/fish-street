shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
// A flat mark on the ground: one clean colour, see-through where the mesh says so, with no dots and no pattern.
// It is not lit, so it keeps its colour at dusk and in the fight freeze. Each corner of the mesh carries a colour
// and an alpha (white and solid unless the board was told otherwise), which the tint multiplies.
uniform vec4 tint : source_color = vec4(1.0);
instance uniform float amount = 1.0;    // 0 hides the mark, 1 shows it

void fragment() {
	vec3 c = COLOR.rgb;
	ALBEDO = tint.rgb * mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));   // the colours are written as seen on screen
	ALPHA = tint.a * COLOR.a * amount;
}
