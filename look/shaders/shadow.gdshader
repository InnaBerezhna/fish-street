shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, shadows_disabled, cull_disabled;
// The drawn shadow under an animal or a prop: one clean ellipse that darkens the ground to its shade colour.
uniform vec3 shade : source_color = vec3(0.40, 0.42, 0.66);
instance uniform float amount : instance_index(0) = 1.0;      // 0 hides it, 1 shows it in full

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float fw = fwidth(d);
	ALBEDO = mix(vec3(1.0), shade, (1.0 - smoothstep(1.0 - fw * 1.5, 1.0, d)) * amount);
}
