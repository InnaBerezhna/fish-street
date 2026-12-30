// Shared by the two shaders that draw the body of the town (town_top and town_wall): the palette values that
// follow the dusk tint and the fight freeze, the ink line helper, and the same two flat tones as toon_core.
// Look.register() keeps lit_tint, shade and freeze up to date.

uniform vec3 ink : source_color = vec3(0.082, 0.102, 0.188);
uniform vec3 cream : source_color = vec3(1.0, 0.953, 0.851);     // the top edge that says "a cat can stand here"
uniform vec3 shade : source_color = vec3(0.40, 0.42, 0.66);
uniform vec3 lit_tint : source_color = vec3(1.0);
uniform float freeze = 0.0;
uniform vec3 freeze_dark : source_color = vec3(0.26, 0.28, 0.50);
uniform vec3 freeze_light : source_color = vec3(0.80, 0.81, 0.94);
uniform float line = 1.25;                                       // half the ink line, in pixels on a 720 pixel tall screen
uniform float cap = 0.16;                                        // metres of cream along a standable edge

varying vec3 wpos;
varying vec3 vcol;
varying flat vec4 c0;
varying flat vec4 c1;
varying float cream_on;                                          // 1 on a cream edge: it stays pale in shade and at dusk

vec3 to_linear(vec3 c) {                                         // vertex colours arrive as written, not as light
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

float line_px(float dist, float fw, float width) {               // 1 on a line `width` pixels wide, 0 off it
	return 1.0 - smoothstep(width - 0.5, width + 0.5, dist / max(fw, 0.000001));
}

float hash1(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

vec3 finish(vec3 col, float mark) {
	if (freeze > 0.0) {
		float lum = dot(col, vec3(0.3, 0.55, 0.15));
		col = mix(col, mix(freeze_dark, freeze_light, smoothstep(0.05, 0.75, lum)), freeze);
	}
	return mix(col, ink, clamp(mark, 0.0, 1.0));
}

void light() {
	// Two flat tones with one clean edge, exactly as in toon_core.
	float facing = dot(NORMAL, LIGHT);
	float fn = clamp(fwidth(facing), 0.0005, 0.2);
	float fa = clamp(fwidth(ATTENUATION), 0.002, 0.5);
	float lit = smoothstep(0.2 - fn, 0.2 + fn, facing) * smoothstep(0.5 - fa, 0.5 + fa, ATTENUATION);
	DIFFUSE_LIGHT += mix(mix(shade, vec3(0.76, 0.78, 0.92), cream_on), lit_tint, lit);
}
