// The ink line: the same shape drawn again, inside out and a little bigger, in ink.
// The line is a fixed number of pixels wide at any distance (measured on a 720 pixel tall screen).
uniform vec3 ink : source_color = vec3(0.082, 0.102, 0.188);
uniform float px = 2.5;
uniform float lift = 0.0;  // metres this piece counts as nearer than it is (the same number as on its surface)
uniform float tall = 0.0;  // a character's height in metres: its line is then 2.4 percent of its height on screen, and never thinner than px
instance uniform float veil : instance_index(2) = 0.0;     // the same see-through dots as the surface it outlines
uniform int mode = 0;      // 0 smooth shapes (push along the normal), 1 unit boxes and wedges (push the corners), 2 unit cylinders and cones

vec4 hull_clip(vec3 v, vec3 n, mat4 modelview, mat3 normal_matrix, mat4 model, mat4 proj, vec2 viewport) {
	float want = px * viewport.y / 720.0;             // note: the engine flips y in its projection, so proj[1][1] is negative: always take abs()
	if (tall > 0.0) {
		float w = (proj * (modelview * vec4(0.0, 0.0, 0.0, 1.0))).w;
		want = max(want, 0.021 * tall * abs(proj[1][1]) * viewport.y * 0.5 / max(w, 0.01));
	}
	if (proj[3][3] != 0.0) {
		want = 0.0;                    // the sun's own view when it draws shadows: the line must not make shadows fatter
	}
	if (mode > 0) {
		vec4 c0 = proj * (modelview * vec4(v, 1.0));
		float metres = want * 2.0 * c0.w / (viewport.y * abs(proj[1][1]));          // this many metres are `want` pixels at this depth
		vec3 scl = vec3(length(model[0].xyz), length(model[1].xyz), length(model[2].xyz));
		vec3 out_dir = sign(v);                                                // a box or a wedge: every corner moves out along all three axes
		if (mode == 2) {                                                       // a cylinder or a cone: out from the axis, and up or down
			vec2 r = length(v.xz) > 0.001 ? normalize(v.xz) : normalize(n.xz + vec2(0.0001));
			out_dir = vec3(r.x, sign(v.y), r.y);
		}
		return proj * (modelview * vec4(v + out_dir * metres / scl, 1.0));
	}
	vec4 view = modelview * vec4(v, 1.0);
	vec4 clip = proj * view;
	vec2 s = (mat3(proj) * (normal_matrix * n)).xy;
	clip.xy += s / max(length(s), 0.0001) * want * 2.0 / viewport * clip.w;
	if (lift > 0.0) {
		vec4 near = proj * (view + vec4(0.0, 0.0, lift, 0.0));
		clip.z = near.z / near.w * clip.w;
	}
	return clip;
}

void fragment() {
	if (veil > 0.0 && length(fract(FRAGCOORD.xy / (6.0 * VIEWPORT_SIZE.y / 720.0)) - 0.5) > mix(0.75, 0.3, veil)) {
		discard;
	}
	ALBEDO = ink;
}
