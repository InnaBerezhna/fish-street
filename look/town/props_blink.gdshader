shader_type spatial;
render_mode unshaded;
// The button on every machine: a flat marigold that goes dark and comes back, slowly.
uniform vec3 colour : source_color = vec3(1.0, 0.76, 0.1);
uniform vec3 off : source_color = vec3(0.42, 0.3, 0.1);
uniform float rate = 0.5;                                  // blinks a second
uniform vec3 lit_tint : source_color = vec3(1.0);
uniform float freeze = 0.0;

void fragment() {
	vec3 col = mix(off, colour, smoothstep(-0.3, 0.3, sin(TIME * rate * 6.2832)));
	ALBEDO = mix(col, vec3(0.80, 0.81, 0.94), freeze * 0.8);
}
