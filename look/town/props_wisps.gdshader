shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Smell: three thin pale curls that rise, wander and shrink away. It is one flat card that always
// faces the camera, so it costs one draw and no script.
uniform vec3 colour : source_color = vec3(0.81, 0.91, 0.66);
uniform vec3 ink : source_color = vec3(0.082, 0.102, 0.188);
uniform vec3 lit_tint : source_color = vec3(1.0);
uniform float freeze = 0.0;
varying float phase;

void vertex() {
	phase = MODEL_MATRIX[3].x * 1.3 + MODEL_MATRIX[3].z * 2.1;        // no two smells move in step
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	vec2 uv = vec2(UV.x * 0.75, 1.0 - UV.y);                           // the card is three quarters as wide as it is tall
	float best = 9.0;                                                  // how far inside a curl this pixel is (below 0 is inside)
	for (int c = 0; c < 3; c++) {
		float fc = float(c);
		float life = fract(TIME * 0.16 + fc * 0.37 + phase);           // 0 where the curl starts, 1 where it is gone
		float u = (uv.y - 0.05 - life * 0.45) / 0.48;                  // 0 at the curl's foot, 1 at its tip
		if (u > 0.0 && u < 1.0) {
			float wave = uv.y * 17.0 - TIME * 2.0 + fc * 2.1;
			float x = 0.375 + (fc - 1.0) * 0.19 + 0.05 * sin(wave);
			float slope = 0.85 * cos(wave);
			float r = 0.042 * sin(u * 3.14159) * sin(min(life * 1.4 + 0.15, 1.0) * 3.14159) + 0.006;
			if (r > 0.018)                                             // thinner than this is all ink rim: a black hair
				best = min(best, abs(uv.x - x) / sqrt(1.0 + slope * slope) - r);
		}
	}
	float fw = fwidth(best);
	vec3 col = mix(colour * lit_tint, ink, smoothstep(-1.6 * fw, -0.8 * fw, best));      // a thin ink rim round each curl
	ALBEDO = mix(col, vec3(0.80, 0.81, 0.94), freeze);
	ALPHA = step(best, 0.0);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
