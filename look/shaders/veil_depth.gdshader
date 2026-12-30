shader_type spatial;
render_mode unshaded, depth_draw_always, shadows_disabled;
// The first pass of a see-through house (Look.set_all with "veil"): it draws nothing and only writes depth, so the
// tint after it covers the nearest surface once, evenly, and the ink line shows only round the outside.

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
