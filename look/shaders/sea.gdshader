shader_type spatial;
render_mode unshaded;
// The sea: one flat colour with short pale and dark dashes that drift, as a pen would draw water.
uniform vec3 colour : source_color = vec3(0.094, 0.710, 0.643);
uniform vec3 pale : source_color = vec3(0.498, 0.878, 0.824);
uniform vec3 dark : source_color = vec3(0.059, 0.561, 0.518);
uniform float freeze = 0.0;
varying vec3 wpos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float dashes(vec2 p, float row_h, float len, float t) {
	float row = floor(p.y / row_h);
	float x = p.x + hash(vec2(row, 1.0)) * 40.0 + t * (0.25 + 0.5 * hash(vec2(row, 2.0)));
	float cell = floor(x / len);
	float fx = fract(x / len);
	float fy = fract(p.y / row_h);
	float on = step(0.55, hash(vec2(cell, row)));
	float w = 0.18 + 0.5 * hash(vec2(cell, row + 7.0));      // each dash has its own length
	float body = step(abs(fx - 0.5), w * 0.5) * step(abs(fy - 0.5), 0.11);
	return on * body;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz;
	vec3 c = colour;
	c = mix(c, dark, dashes(p + vec2(3.7, 0.4), 1.3, 3.1, TIME * 0.6));
	c = mix(c, pale, dashes(p, 1.1, 2.3, -TIME * 0.8));
	float lum = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(c, mix(vec3(0.26, 0.28, 0.50), vec3(0.80, 0.81, 0.94), lum), freeze);
	ALBEDO = c;
}
