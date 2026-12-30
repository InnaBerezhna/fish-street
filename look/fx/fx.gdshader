shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// One flat shape of an effect: a puff, a shard, a star, a streak, a splat or a ring, with an ink line round it.
// Every shape of every effect is one square of a MultiMesh. The square's own colour is the fill (alpha 1 adds
// the ink line), and its custom data says: x the shape, y how far it has faded (it breaks into dots, it never
// goes see-through), z how it lies (0 faces the camera, 1 a streak along its x axis, 2 flat as placed),
// w a number that makes each shape a little different.
uniform vec3 ink : source_color = vec3(0.082, 0.102, 0.188);
uniform float ink_px = 2.5;        // width of the ink line, in pixels on a 720 pixel tall screen
uniform float dot_px = 6.0;
uniform float pull = 1.2;          // metres toward the camera, so a burst is not cut off by the ground it stands on

varying flat vec4 how;
varying flat vec4 tint;

void vertex() {
	how = INSTANCE_CUSTOM;
	tint = COLOR;
	vec3 c = MODEL_MATRIX[3].xyz;
	vec3 bx = MODEL_MATRIX[0].xyz;
	vec3 by = MODEL_MATRIX[1].xyz;
	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 w;
	if (how.z < 0.5) {                 // faces the camera; the square's own turn and size are kept
		w = c + INV_VIEW_MATRIX[0].xyz * (bx.x * VERTEX.x + by.x * VERTEX.y) + INV_VIEW_MATRIX[1].xyz * (bx.y * VERTEX.x + by.y * VERTEX.y);
		w += normalize(cam - c) * pull;
	} else if (how.z < 1.5) {          // a streak: long along its x axis, and as wide as it can look from here
		w = c + bx * VERTEX.x + normalize(cross(bx, cam - c)) * length(by) * VERTEX.y;
		w += normalize(cam - c) * pull;
	} else {
		w = c + bx * VERTEX.x + by * VERTEX.y;
	}
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(w, 1.0));
}

float shape(float s, vec2 p, float seed) {      // below zero inside the shape
	float r = length(p);
	float a = atan(p.y, p.x) / 6.2832;
	if (s < 0.5) {
		return r - 0.86;                                               // 0 a round puff
	} else if (s < 1.5) {
		float w = p.x < -0.4 ? (p.x + 1.0) / 0.6 : (1.0 - p.x) / 1.4;   // 1 a shard: blunt at the back, sharp at the front
		return abs(p.y) - 0.7 * w;
	} else if (s < 2.5) {                                              // 2 a star with nine uneven points
		float x = a * 9.0 + seed;
		float tip = 1.0 - abs(fract(x) - 0.5) * 2.0;
		float len = 0.72 + 0.26 * fract(sin(mod(floor(x), 9.0) * 12.9898 + seed * 78.233) * 43758.5453);
		return r - mix(0.4, len, tip);
	} else if (s < 3.5) {
		return abs(p.y) - (1.0 - p.x * p.x) * 0.9;                     // 3 a streak with two sharp ends
	} else if (s < 4.5) {
		return r - (0.6 + 0.16 * sin((a * 5.0 + seed) * 6.2832) + 0.1 * sin((a * 8.0 - seed * 3.0) * 6.2832));     // 4 a splat
	}
	return abs(r - 0.82) - 0.1;                                        // 5 a ring
}

void fragment() {
	float k = VIEWPORT_SIZE.y / 720.0;
	float d = shape(how.x, vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0), how.w);
	float px = d / max(fwidth(d), 0.00001);                            // how many pixels this point is from the rim
	vec2 g = mat2(vec2(0.707, -0.707), vec2(0.707, 0.707)) * FRAGCOORD.xy / (dot_px * k);
	if (px > 0.0 || (how.y > 0.0 && length(fract(g) - 0.5) > (1.0 - how.y) * 0.75)) {
		discard;
	}
	vec3 c = tint.rgb;
	c = mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));     // the colour arrives as written, not as light
	ALBEDO = (tint.a > 0.5 && px > -ink_px * k) ? ink : c;
}
